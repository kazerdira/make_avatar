import 'dart:ui';

import 'part_category.dart';

/// Represents a single avatar part (e.g., a specific eye style).
///
/// Each part has:
/// - A unique [id] within its category
/// - A [category] it belongs to
/// - An [assetPath] pointing to the SVG file
/// - A [zIndex] determining render order (higher = on top)
/// - Optional [offset] for position adjustment
/// - [colorSlots] defining which colors can be customized
class AvatarPart {
  /// Unique identifier within the category (e.g., 'eyes_01')
  final String id;

  /// Category this part belongs to
  final PartCategory category;

  /// Path to the SVG asset
  final String assetPath;

  /// Render order (higher values render on top)
  ///
  /// Recommended ranges:
  /// - 0-9: Background elements (hair back)
  /// - 10-19: Face
  /// - 20-29: Facial features (eyes, nose, mouth)
  /// - 30-39: Facial hair
  /// - 40-49: Hair front
  /// - 50-59: Accessories
  /// - 60-69: Clothes
  final int zIndex;

  /// Position offset from center (for fine-tuning alignment)
  final Offset offset;

  /// Color slots this part uses (e.g., ['SKIN', 'HAIR_PRIMARY'])
  ///
  /// These should match placeholder colors in your SVG:
  /// - SVG uses `fill="#SKIN"` or `fill="#HAIR_PRIMARY"`
  /// - At runtime, these get replaced with actual colors
  final List<String> colorSlots;

  /// Optional display name for UI
  final String? displayName;

  /// Whether this is a "back" layer (renders behind face)
  ///
  /// Useful for hair that should appear behind the face.
  final bool isBackLayer;

  const AvatarPart({
    required this.id,
    required this.category,
    required this.assetPath,
    required this.zIndex,
    this.offset = Offset.zero,
    this.colorSlots = const [],
    this.displayName,
    this.isBackLayer = false,
  });

  /// Create from JSON (for external part definitions)
  factory AvatarPart.fromJson(Map<String, dynamic> json) {
    return AvatarPart(
      id: json['id'] as String,
      category: PartCategory.values.firstWhere(
        (c) => c.assetFolder == json['category'],
      ),
      assetPath: json['assetPath'] as String,
      zIndex: json['zIndex'] as int? ?? _defaultZIndex(json['category']),
      offset: json['offset'] != null
          ? Offset(
              (json['offset']['x'] as num).toDouble(),
              (json['offset']['y'] as num).toDouble(),
            )
          : Offset.zero,
      colorSlots: (json['colorSlots'] as List<dynamic>?)?.cast<String>() ?? [],
      displayName: json['displayName'] as String?,
      isBackLayer: json['isBackLayer'] as bool? ?? false,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() => {
        'id': id,
        'category': category.assetFolder,
        'assetPath': assetPath,
        'zIndex': zIndex,
        'offset': {'x': offset.dx, 'y': offset.dy},
        'colorSlots': colorSlots,
        'displayName': displayName,
        'isBackLayer': isBackLayer,
      };

  /// Get default zIndex for a category
  static int _defaultZIndex(String category) {
    return switch (category) {
      'face' => 10,
      'eyes' => 22,
      'eyebrows' => 24,
      'nose' => 20,
      'mouth' => 21,
      'hair' => 45,
      'beard' => 30,
      'accessories' => 50,
      'clothes' => 60,
      _ => 25,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AvatarPart &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          category == other.category;

  @override
  int get hashCode => id.hashCode ^ category.hashCode;

  @override
  String toString() => 'AvatarPart($id, $category, z:$zIndex)';
}
