import 'package:flutter/widgets.dart';

enum VisionCategory {
  imageIntelligence,
  ocrText,
  businessEcommerce,
  aiPhotoStudio,
  creativeAccessibility,
}

enum VisionCapability { analysis, ocr, transformation, generation, editing }

enum VisionAvailability { comingSoon, available }

@immutable
class VisionTool {
  const VisionTool({
    required this.id,
    required this.category,
    required this.capability,
    required this.icon,
    required this.title,
    required this.description,
    required this.estimatedCredits,
    this.featured = false,
    this.availability = VisionAvailability.comingSoon,
  });

  final String id;
  final VisionCategory category;
  final VisionCapability capability;
  final IconData icon;
  final String title;
  final String description;
  final int estimatedCredits;
  final bool featured;
  final VisionAvailability availability;

  VisionTool copyWith({
    int? estimatedCredits,
    VisionAvailability? availability,
  }) {
    return VisionTool(
      id: id,
      category: category,
      capability: capability,
      icon: icon,
      title: title,
      description: description,
      estimatedCredits: estimatedCredits ?? this.estimatedCredits,
      featured: featured,
      availability: availability ?? this.availability,
    );
  }
}
