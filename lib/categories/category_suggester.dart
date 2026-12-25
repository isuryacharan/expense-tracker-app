import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show mapEquals;
import 'package:flutter/services.dart';
import 'package:flutter_onnxruntime/flutter_onnxruntime.dart';

import '../parsing/categorise.dart';
import 'category_model.dart';
import 'name_features.dart';

/// Suggests categories for merchants that the owner's choices and the rules don't cover.
abstract class CategorySuggester {
  /// Learns from [choices], then answers for each of [names]. Both are merchant names, and a name
  /// without usable words gets no answer. Call it once at a time.
  Future<({Map<String, Suggestion> suggestions, SuggestionAccuracy accuracy})> suggest(
    Map<String, Category> choices,
    Iterable<String> names,
  );
}

typedef _Result = ({
  CategoryModel model,
  SuggestionAccuracy? accuracy,
  Map<String, Suggestion> suggestions,
});

/// Runs entirely on the phone. See tool/category_model for how the model was trained.
class OnDeviceSuggester implements CategorySuggester {
  OnDeviceSuggester._(this._session, this._words, this._model);

  static const _folder = 'assets/category_model';

  final OrtSession _session;
  final WordPieces _words;
  CategoryModel _model;
  final _features = <String, NameFeatures?>{};
  Map<String, Category>? _learned;
  SuggestionAccuracy _accuracy = (choices: 0, suggested: 0, right: 0);

  /// Throws if the model can't run on this phone, or gives different answers from the computer it
  /// was trained on.
  static Future<OnDeviceSuggester> load() async {
    final weights = await rootBundle.load('$_folder/weights.bin');
    final categories = await rootBundle.loadString('$_folder/categories.txt');
    final vocabulary = await rootBundle.loadString('$_folder/vocab.txt');
    final expected = (jsonDecode(await rootBundle.loadString('$_folder/check.json')) as List)
        .cast<num>();
    final suggester = OnDeviceSuggester._(
      await OnnxRuntime().createSessionFromAsset(
        '$_folder/minilm.onnx',
        options: OrtSessionOptions(intraOpNumThreads: 2),
      ),
      await _parseVocabulary(vocabulary),
      CategoryModel(
        weights.buffer.asFloat32List(weights.offsetInBytes, weights.lengthInBytes ~/ 4),
        const LineSplitter().convert(categories),
      ),
    );
    final actual = await suggester._meaning('udupi restaurant');
    var match = 0.0;
    for (var i = 0; i < actual.length; i++) {
      match += actual[i] * expected[i];
    }
    if (match < 0.97) throw StateError('The language model gives wrong answers here: $match');
    return suggester;
  }

  @override
  Future<({Map<String, Suggestion> suggestions, SuggestionAccuracy accuracy})> suggest(
    Map<String, Category> choices,
    Iterable<String> names,
  ) async {
    List<Example>? examples;
    if (!mapEquals(_learned, choices)) {
      examples = [];
      for (final MapEntry(key: name, value: category) in choices.entries) {
        final features = await _featuresOf(name);
        if (features != null) examples.add((features: features, category: category));
      }
    }
    final questions = <String, NameFeatures>{};
    for (final name in names) {
      final features = await _featuresOf(name);
      if (features != null) questions[name] = features;
    }
    if (examples == null && questions.isEmpty) {
      return (suggestions: const <String, Suggestion>{}, accuracy: _accuracy);
    }
    final result = await _run(_model, examples, questions);
    if (examples != null) {
      _model = result.model;
      _accuracy = result.accuracy!;
      _learned = Map.of(choices);
    }
    return (suggestions: result.suggestions, accuracy: _accuracy);
  }

  static Future<WordPieces> _parseVocabulary(String vocabulary) =>
      Isolate.run(() => WordPieces(vocabulary));

  /// Learning and answering for every merchant would freeze the screen. Learns only when there are
  /// new [examples].
  static Future<_Result> _run(
    CategoryModel model,
    List<Example>? examples,
    Map<String, NameFeatures> questions,
  ) => Isolate.run(() {
    if (examples != null) model.learn(examples);
    return (
      model: model,
      accuracy: examples == null ? null : model.measure(examples),
      suggestions: questions.map((name, features) => MapEntry(name, model.suggest(features))),
    );
  });

  Future<NameFeatures?> _featuresOf(String name) async {
    final clean = cleanName(name);
    if (clean.isEmpty) return null;
    return _features[clean] ??= NameFeatures(await _meaning(clean), clean);
  }

  /// The average of the model's output for each word piece, scaled to length 1.
  Future<Float32List> _meaning(String cleanName) async {
    final ids = _words.encode(cleanName);
    final shape = [1, ids.length];
    final inputs = {
      'input_ids': await OrtValue.fromList(Int64List.fromList(ids), shape),
      'attention_mask': await OrtValue.fromList(
        Int64List.fromList(List.filled(ids.length, 1)),
        shape,
      ),
      'token_type_ids': await OrtValue.fromList(Int64List(ids.length), shape),
    };
    var outputs = const <String, OrtValue>{};
    try {
      outputs = await _session.run(inputs);
      final values = (await outputs.values.first.asFlattenedList()).cast<num>();
      final meaning = Float32List(CategoryModel.meaningLength);
      for (var i = 0; i < values.length; i++) {
        meaning[i % meaning.length] += values[i];
      }
      final length = sqrt(meaning.fold(0.0, (sum, value) => sum + value * value));
      for (var i = 0; i < meaning.length; i++) {
        meaning[i] /= length;
      }
      return meaning;
    } finally {
      for (final value in [...inputs.values, ...outputs.values]) {
        await value.dispose();
      }
    }
  }
}
