import 'package:expense_tracker/categories/category_model.dart';
import 'package:expense_tracker/categories/category_suggester.dart';
import 'package:expense_tracker/parsing/categorise.dart';

class FakeSuggester implements CategorySuggester {
  Map<String, Suggestion> answers = {};
  SuggestionAccuracy accuracy = (choices: 0, suggested: 0, right: 0);

  /// The choices it was last told to learn from.
  Map<String, Category> learned = {};

  @override
  Future<({Map<String, Suggestion> suggestions, SuggestionAccuracy accuracy})> suggest(
    Map<String, Category> choices,
    Iterable<String> names,
  ) async {
    learned = choices;
    return (suggestions: {for (final name in names) name: ?answers[name]}, accuracy: accuracy);
  }
}
