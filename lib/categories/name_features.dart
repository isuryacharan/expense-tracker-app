import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

/// What the category model sees of a merchant's name. Everything here must match
/// tool/category_model/train.py, which the model was trained with.
class NameFeatures {
  NameFeatures(this.meaning, String cleanName) : buckets = _characterBuckets(cleanName);

  /// The number of buckets that groups of letters are sorted into.
  static const bucketCount = 8192;

  /// From the language model, with length 1.
  final Float32List meaning;

  /// The groups of 2 to 5 letters in the name, sorted. They connect different spellings.
  final Int32List buckets;

  /// Gives the letter groups length 1 too.
  double get bucketValue => buckets.isEmpty ? 0 : 1 / sqrt(buckets.length);

  /// How alike two names are: 0 when nothing matches, 2 when they are the same.
  double similarity(NameFeatures other) {
    var meanings = 0.0;
    for (var i = 0; i < meaning.length; i++) {
      meanings += meaning[i] * other.meaning[i];
    }
    var shared = 0;
    for (var i = 0, j = 0; i < buckets.length && j < other.buckets.length;) {
      final difference = buckets[i] - other.buckets[j];
      if (difference == 0) shared++;
      if (difference <= 0) i++;
      if (difference >= 0) j++;
    }
    return meanings + shared * bucketValue * other.bucketValue;
  }

  static Int32List _characterBuckets(String cleanName) {
    final found = <int>{};
    for (final word in cleanName.split(' ')) {
      if (word.isEmpty) continue;
      final letters = ' $word '.runes.toList();
      for (var size = 2; size <= 5; size++) {
        for (var start = 0; start + size <= letters.length; start++) {
          final group = String.fromCharCodes(letters, start, start + size);
          found.add(_hash(utf8.encode(group)) % bucketCount);
        }
      }
    }
    return Int32List.fromList(found.toList()..sort());
  }

  /// 32-bit FNV-1a.
  static int _hash(List<int> bytes) =>
      bytes.fold(0x811C9DC5, (hash, byte) => ((hash ^ byte) * 0x01000193) & 0xFFFFFFFF);
}

/// Lower case words only: no UPI handle, punctuation or long numbers. Can be empty.
String cleanName(String name) => name
    .toLowerCase()
    .replaceAll(RegExp(r'@.*$'), '')
    .replaceAll(RegExp("['’]"), '')
    .replaceAll(RegExp(r'\d{3,}'), ' ')
    .replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), ' ')
    .trim();

/// Splits a clean name into the word pieces that the language model knows.
class WordPieces {
  WordPieces(String vocabulary)
    : _ids = {
        for (final (id, piece) in const LineSplitter().convert(vocabulary).indexed) piece: id,
      };

  static const _maxLength = 32;
  final Map<String, int> _ids;

  List<int> encode(String cleanName) {
    final unknown = _ids['[UNK]']!;
    final ids = <int>[];
    for (final word in _withoutAccents(cleanName).split(' ')) {
      if (word.isNotEmpty) ids.addAll(_split(word) ?? [unknown]);
    }
    return [_ids['[CLS]']!, ...ids.take(_maxLength - 2), _ids['[SEP]']!];
  }

  /// Takes the longest known piece each time. Null when part of the word is unknown.
  List<int>? _split(String word) {
    if (word.length > 100) return null;
    final ids = <int>[];
    for (var start = 0; start < word.length;) {
      var end = word.length;
      int? id;
      for (; end > start; end--) {
        id = _ids['${start == 0 ? '' : '##'}${word.substring(start, end)}'];
        if (id != null) break;
      }
      if (id == null) return null;
      ids.add(id);
      start = end;
    }
    return ids;
  }

  static const _accented = 'àáâãäåçèéêëìíîïñòóôõöùúûüýÿ';
  static const _plain = 'aaaaaaceeeeiiiinooooouuuuyy';

  String _withoutAccents(String text) => text.replaceAllMapped(
    RegExp('[$_accented]'),
    (match) => _plain[_accented.indexOf(match[0]!)],
  );
}
