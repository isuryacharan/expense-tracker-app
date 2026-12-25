import 'dart:math';
import 'dart:typed_data';

import '../parsing/categorise.dart';
import 'name_features.dart';

typedef Example = ({NameFeatures features, Category category});

/// [sure] is null when the owner should be asked. [guesses] are the most likely, best first.
typedef Suggestion = ({Category? sure, List<Category> guesses});

/// How the suggestions would have done on the owner's own choices, each one held back from
/// learning while it was tested.
typedef SuggestionAccuracy = ({int choices, int suggested, int right});

/// Suggests a category from a merchant's name. The trained weights never change. Learning adds a
/// correction on top, which grows with how alike a name is to the ones the owner sorted.
class CategoryModel {
  CategoryModel(this._weights, List<String> categoryNames)
    : _categories = [for (final name in categoryNames) Category.values.asNameMap()[name]] {
    assert(_categories.where((category) => category == null).length == 1);
    assert(_weights.length == _categories.length * _width);
  }

  static const meaningLength = 384;
  static const _width = meaningLength + NameFeatures.bucketCount + 1;

  /// Suggestions with this confidence were right 9 times out of 10 on names the model hadn't seen.
  static const _sure = 0.6;

  final Float32List _weights;

  /// Null is for names of people, which don't say what a payment was for.
  final List<Category?> _categories;

  _Lesson _lesson = const _Lesson([], []);

  Suggestion suggest(NameFeatures features) {
    final chances = _lesson.chances(features, _trainedScores(features));
    final order = List.generate(chances.length, (i) => i)
      ..sort((a, b) => chances[b].compareTo(chances[a]));
    return (
      sure: chances[order.first] >= _sure ? _categories[order.first] : null,
      guesses: [for (final i in order) ?_categories[i]].take(3).toList(),
    );
  }

  /// Starts again from the trained weights, so the order of choices doesn't matter. Slow with many
  /// examples, so run it in an isolate.
  void learn(List<Example> examples) {
    final (data, _) = _prepare(examples);
    _lesson = _Lesson.learn(data);
  }

  SuggestionAccuracy measure(List<Example> examples) {
    const parts = 5;
    final (data, people) = _prepare(examples);
    var suggested = 0;
    var right = 0;
    for (var part = 0; part < parts; part++) {
      final lesson = _Lesson.learn([
        for (final (i, item) in data.indexed)
          if (i % parts != part) item,
      ]);
      for (var i = part; i < data.length; i += parts) {
        final chances = lesson.chances(data[i].features, data[i].scores);
        final best = _indexOfLargest(chances);
        if (chances[best] < _sure || _categories[best] == null) continue;
        suggested++;
        if (best == data[i].category) right++;
      }
    }
    return (choices: data.length + people, suggested: suggested, right: right);
  }

  /// Leaves out names of people, and counts them. Learning that one person is the landlord would
  /// make other people look like landlords.
  (List<_LessonItem>, int people) _prepare(List<Example> examples) {
    final items = <_LessonItem>[];
    for (final (:features, :category) in examples) {
      final scores = _trainedScores(features);
      if (_categories[_indexOfLargest(scores)] == null) continue;
      items.add((features: features, scores: scores, category: _categories.indexOf(category)));
    }
    return (items, examples.length - items.length);
  }

  Float64List _trainedScores(NameFeatures features) {
    final scores = Float64List(_categories.length);
    for (var c = 0; c < scores.length; c++) {
      final row = c * _width;
      var score = _weights[row + _width - 1].toDouble();
      for (var i = 0; i < meaningLength; i++) {
        score += _weights[row + i] * features.meaning[i];
      }
      var letters = 0.0;
      for (final bucket in features.buckets) {
        letters += _weights[row + meaningLength + bucket];
      }
      scores[c] = score + letters * features.bucketValue;
    }
    return scores;
  }
}

/// [scores] come from the trained weights, and [category] is an index into them.
typedef _LessonItem = ({NameFeatures features, Float64List scores, int category});

/// What the examples add to the trained scores: logistic regression that is pulled towards the
/// trained weights, solved per example instead of per weight because there are far fewer.
class _Lesson {
  const _Lesson(this._items, this._changes);

  /// How strongly choices count against the trained weights.
  static const _strength = 5.0;
  static const _maxSteps = 300;

  factory _Lesson.learn(List<_LessonItem> items) {
    if (items.isEmpty) return const _Lesson([], []);
    final count = items.length;
    final categories = items.first.scores.length;
    final similarity = List.generate(count, (_) => Float64List(count));
    for (var i = 0; i < count; i++) {
      for (var j = 0; j <= i; j++) {
        similarity[i][j] = similarity[j][i] = items[i].features.similarity(items[j].features);
      }
    }

    // Accelerated gradient descent. The largest row sum limits how steep the problem can be.
    const pull = 1 / _strength;
    final steepest = similarity
        .map((row) => row.fold(0.0, (sum, value) => sum + value.abs()))
        .reduce(max);
    final limit = pull + steepest / 2;
    final momentum = (1 - sqrt(pull / limit)) / (1 + sqrt(pull / limit));
    var changes = List.generate(count, (_) => Float64List(categories));
    var ahead = List.generate(count, (_) => Float64List(categories));
    for (var step = 0; step < _maxSteps; step++) {
      final next = List.generate(count, (_) => Float64List(categories));
      var largest = 0.0;
      for (var i = 0; i < count; i++) {
        final chances = _chances(items[i].scores, similarity[i], ahead);
        for (var c = 0; c < categories; c++) {
          final error = chances[c] - (c == items[i].category ? 1 : 0) + pull * ahead[i][c];
          largest = max(largest, error.abs());
          next[i][c] = ahead[i][c] - error / limit;
        }
      }
      ahead = [
        for (var i = 0; i < count; i++)
          Float64List.fromList([
            for (var c = 0; c < categories; c++)
              next[i][c] + momentum * (next[i][c] - changes[i][c]),
          ]),
      ];
      changes = next;
      if (largest < 0.001) break;
    }
    return _Lesson([for (final item in items) item.features], changes);
  }

  final List<NameFeatures> _items;
  final List<Float64List> _changes;

  Float64List chances(NameFeatures features, Float64List trainedScores) =>
      _chances(trainedScores, [for (final item in _items) item.similarity(features)], _changes);

  static Float64List _chances(
    Float64List trainedScores,
    List<double> similarity,
    List<Float64List> changes,
  ) {
    final scores = Float64List.fromList(trainedScores);
    for (var i = 0; i < changes.length; i++) {
      final change = changes[i];
      for (var c = 0; c < scores.length; c++) {
        scores[c] += similarity[i] * change[c];
      }
    }
    final largest = scores.reduce(max);
    var total = 0.0;
    for (var c = 0; c < scores.length; c++) {
      total += scores[c] = exp(scores[c] - largest);
    }
    for (var c = 0; c < scores.length; c++) {
      scores[c] /= total;
    }
    return scores;
  }
}

int _indexOfLargest(List<double> values) {
  var best = 0;
  for (var i = 1; i < values.length; i++) {
    if (values[i] > values[best]) best = i;
  }
  return best;
}
