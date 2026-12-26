import 'package:flutter/widgets.dart';

enum WritingCategory { editing, communication, marketing, creative }

enum ToolAvailability { comingSoon, available }

enum WritingInputType { topic, text, message, product, video }

enum WritingOutputType {
  article,
  editedText,
  summary,
  message,
  socialPost,
  hashtags,
  copy,
  outline,
  translation,
  script,
  bio,
}

enum WritingProcessingCategory { instant, standard, extended }

@immutable
class WritingTool {
  const WritingTool(
    this.id,
    this.category,
    this.icon,
    this.title,
    this.description,
    this.estimatedCredits, {
    this.availability = ToolAvailability.comingSoon,
    this.inputType = WritingInputType.text,
    this.outputType = WritingOutputType.editedText,
    this.supportedOptions = const <String>[],
    this.maxInputLength = 8000,
    this.estimatedProcessingCategory = WritingProcessingCategory.standard,
  });

  final String id;
  final WritingCategory category;
  final IconData icon;
  final String title;
  final String description;
  final int? estimatedCredits;
  final ToolAvailability availability;
  final WritingInputType inputType;
  final WritingOutputType outputType;
  final List<String> supportedOptions;
  final int maxInputLength;
  final WritingProcessingCategory estimatedProcessingCategory;

  WritingTool copyWith({
    int? estimatedCredits,
    ToolAvailability? availability,
    int? maxInputLength,
  }) {
    return WritingTool(
      id,
      category,
      icon,
      title,
      description,
      estimatedCredits ?? this.estimatedCredits,
      availability: availability ?? this.availability,
      inputType: inputType,
      outputType: outputType,
      supportedOptions: supportedOptions,
      maxInputLength: maxInputLength ?? this.maxInputLength,
      estimatedProcessingCategory: estimatedProcessingCategory,
    );
  }
}
