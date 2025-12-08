import 'package:kalimati/core/entities/definition.dart';
import 'package:kalimati/core/entities/sentence.dart';

class Word {
  String text;
  List<Sentence> sentences;
  List<Definition> definitions;

  Word({
    required this.text,
    required this.definitions,
    required this.sentences,
  });

  // Factory constructor for an empty Word
  factory Word.empty() {
    return Word(text: '', definitions: [], sentences: []);
  }

  Map<String, dynamic> toJson() => {
    'text': text,
    'definitions': definitions.map((d) => d.toJson()).toList(),
    'sentences': sentences.map((s) => s.toJson()).toList(),
  };

  factory Word.fromJson(Map<String, dynamic> json) {
    return Word(
      text: json['text'] ?? '',
      definitions:
          (json['definitions'] as List?)
              ?.map((d) => Definition.fromJson(d as Map<String, dynamic>))
              .toList() ??
          [],
      sentences:
          (json['sentences'] as List?)
              ?.map((s) => Sentence.fromJson(s as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}
