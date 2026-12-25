import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:expense_tracker/categories/category_model.dart';
import 'package:expense_tracker/categories/name_features.dart';
import 'package:expense_tracker/parsing/categorise.dart';
import 'package:flutter_test/flutter_test.dart';

/// Written by tool/category_model/train.py, so these check that Dart matches Python.
typedef _Sample = ({
  String name,
  String clean,
  List<int> ids,
  Float32List meaning,
  String best,
  double confidence,
});

void main() {
  const folder = 'assets/category_model';
  final samples = [
    for (final item in (jsonDecode(
      File('test/categories/model_samples.json').readAsStringSync(),
    ) as List).cast<Map<String, dynamic>>())
      (
        name: item['name'] as String,
        clean: item['clean'] as String,
        ids: (item['ids'] as List).cast<int>(),
        meaning: Float32List.fromList([
          for (final value in item['embedding'] as List) (value as num).toDouble(),
        ]),
        best: item['best'] as String,
        confidence: (item['confidence'] as num).toDouble(),
      ),
  ];
  final weights = File('$folder/weights.bin').readAsBytesSync().buffer.asFloat32List();
  final categories = File('$folder/categories.txt').readAsLinesSync();
  CategoryModel newModel() => CategoryModel(weights, categories);
  NameFeatures featuresOf(_Sample sample) => NameFeatures(sample.meaning, sample.clean);
  final person = samples.singleWhere((sample) => sample.best == 'person');
  final shops = samples.where((sample) => sample.best != 'person').toList();

  test('names are cleaned and split like in training', () {
    final words = WordPieces(File('$folder/vocab.txt').readAsStringSync());
    for (final sample in samples) {
      expect(cleanName(sample.name), sample.clean);
      expect(words.encode(sample.clean), sample.ids, reason: sample.name);
    }
    expect(cleanName('12345@okbank'), '');
    expect(words.encode('a ' * 100), hasLength(32));
  });

  test('the model knows every category of the app', () {
    expect(categories.toSet(), {...Category.values.map((c) => c.name), 'person'});
  });

  test('gives the same answers as in training', () {
    final model = newModel();
    for (final sample in shops) {
      final suggestion = model.suggest(featuresOf(sample));
      expect(suggestion.guesses.first.name, sample.best, reason: sample.name);
      expect(suggestion.sure?.name, sample.confidence >= 0.6 ? sample.best : null);
      expect(suggestion.guesses, hasLength(3));
    }
  });

  test('never suggests a category for a person', () {
    final model = newModel();
    expect(model.suggest(featuresOf(person)).sure, isNull);

    // Even after the owner sorted one, because the next person may be anyone.
    model.learn([(features: featuresOf(person), category: Category.home)]);
    expect(model.suggest(featuresOf(person)).sure, isNull);
  });

  test('learns a correction, also for another spelling, and keeps the rest', () {
    final model = newModel();
    final shop = shops.singleWhere((sample) => sample.clean == 'tatapower');
    model.learn([(features: featuresOf(shop), category: Category.fuel)]);
    expect(model.suggest(featuresOf(shop)).guesses.first, Category.fuel);
    final other = NameFeatures(shop.meaning, '${shop.clean} ez');
    expect(model.suggest(other).guesses.first, Category.fuel);
    for (final untouched in shops.where((sample) => sample != shop)) {
      expect(model.suggest(featuresOf(untouched)).guesses.first.name, untouched.best);
    }

    // Even a very odd choice stays with its own merchant.
    model.learn([(features: featuresOf(shops.first), category: Category.gifts)]);
    expect(model.suggest(featuresOf(shops.first)).guesses.first, Category.gifts);
    for (final untouched in shops.skip(1)) {
      expect(model.suggest(featuresOf(untouched)).guesses.first.name, untouched.best);
    }

    // Undoing the choice undoes what was learned.
    model.learn([]);
    expect(model.suggest(featuresOf(shop)).guesses.first.name, shop.best);
  });

  test('measures itself on choices that were held back', () {
    final model = newModel();
    final accuracy = model.measure([
      for (final sample in shops)
        (features: featuresOf(sample), category: Category.values.byName(sample.best)),
      (features: featuresOf(person), category: Category.home),
    ]);
    expect(accuracy.choices, samples.length);
    expect(accuracy.suggested, greaterThan(0));
    expect(accuracy.right, accuracy.suggested);

    // The right answer is only in the held-back choice itself, so it can't be guessed.
    final wrong = model.measure([(features: featuresOf(shops.first), category: Category.gifts)]);
    expect((wrong.suggested, wrong.right), (1, 0));
  });

  test('learns from many choices quickly', () {
    final watch = Stopwatch()..start();
    final examples = [
      for (var i = 0; i < 300; i++)
        (
          features: NameFeatures(shops[i % shops.length].meaning, 'shop $i ${i * 7919}'),
          category: Category.values[i % Category.values.length],
        ),
    ];
    newModel()
      ..learn(examples)
      ..measure(examples);
    expect(watch.elapsed, lessThan(const Duration(seconds: 60)));
  });
}
