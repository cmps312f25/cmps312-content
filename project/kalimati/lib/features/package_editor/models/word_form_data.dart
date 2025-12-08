import 'package:flutter/material.dart';
import 'package:kalimati/core/entities/definition.dart';
import 'package:kalimati/core/entities/resource.dart';
import 'package:kalimati/core/entities/sentence.dart';

/// Form data for a definition with text controllers
class DefinitionFormData {
  DefinitionFormData({String definitionText = '', String sourceText = ''})
    : textController = TextEditingController(text: definitionText),
      sourceController = TextEditingController(text: sourceText);

  final TextEditingController textController;
  final TextEditingController sourceController;

  Definition toDefinition() => Definition(
    text: textController.text.trim(),
    source: sourceController.text.trim(),
  );

  void dispose() {
    textController.dispose();
    sourceController.dispose();
  }
}

/// Form data for a sentence with text controller and resources
class SentenceFormData {
  SentenceFormData({String text = '', List<Resource>? resources})
    : textController = TextEditingController(text: text),
      resources = resources ?? [];

  final TextEditingController textController;
  List<Resource> resources;

  Sentence toSentence() => Sentence(
    text: textController.text.trim(),
    resources: List<Resource>.from(resources),
  );

  void dispose() {
    textController.dispose();
  }
}
