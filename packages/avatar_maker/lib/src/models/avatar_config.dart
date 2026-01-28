import 'dart:ui';

import 'part_category.dart';

/// Configuration for an avatar.
///
/// This holds all the user's selections:
/// - Which part is selected for each category
/// - Color values for each color slot
///
/// This class is serializable to JSON for persistence.
class AvatarConfig {
  /// Selected part ID for each category.
  ///
  /// Key: [PartCategory]
  /// Value: Part ID (e.g., 'eyes_01') or null if none selected
  final Map<PartCategory, String?> selectedParts;

  /// Color values for each color slot.
  ///
  /// Key: Color slot name (e.g., 'SKIN', 'HAIR_PRIMARY')
  /// Value: [Color] to use
  ///
  /// Common slots:
  /// - SKIN: Skin tone
  /// - HAIR_PRIMARY: Main hair color
  /// - HAIR_SECONDARY: Hair highlights/shadows
  /// - EYE_PRIMARY: Iris color
  /// - EYE_SECONDARY: Eye details
  /// - CLOTHES_PRIMARY: Main clothing color
  /// - CLOTHES_SECONDARY: Clothing accents
  /// - ACCESSORY_PRIMARY: Accessory color
  final Map<String, Color> colors;

  const AvatarConfig({
    this.selectedParts = const {},
    this.colors = const {},
  });

  /// Create a default configuration with common colors
  factory AvatarConfig.defaults() {
    return AvatarConfig(
      selectedParts: {},
      colors: {
        'SKIN': const Color(0xFFFFDBAC),
        'SKIN_SHADOW': const Color(0xFFE8C097),
        'HAIR_PRIMARY': const Color(0xFF2C1810),
        'HAIR_SECONDARY': const Color(0xFF1A0F0A),
        'EYE_PRIMARY': const Color(0xFF634E34),
        'EYE_SECONDARY': const Color(0xFF2C2416),
        'EYE_WHITE': const Color(0xFFFFFFF0),
        'EYEBROW': const Color(0xFF2C1810),
        'MOUTH': const Color(0xFFCC8080),
        'MOUTH_SECONDARY': const Color(0xFF993333),
        'CLOTHES_PRIMARY': const Color(0xFF4A90D9),
        'CLOTHES_SECONDARY': const Color(0xFF2E5A87),
        'ACCESSORY_PRIMARY': const Color(0xFFD4AF37),
        'ACCESSORY_SECONDARY': const Color(0xFF996515),
        'BEARD': const Color(0xFF2C1810),
      },
    );
  }

  /// Copy with modifications
  AvatarConfig copyWith({
    Map<PartCategory, String?>? selectedParts,
    Map<String, Color>? colors,
  }) {
    return AvatarConfig(
      selectedParts: selectedParts ?? Map.from(this.selectedParts),
      colors: colors ?? Map.from(this.colors),
    );
  }

  /// Set a specific part selection
  AvatarConfig withPart(PartCategory category, String? partId) {
    final newParts = Map<PartCategory, String?>.from(selectedParts);
    newParts[category] = partId;
    return copyWith(selectedParts: newParts);
  }

  /// Set a specific color
  AvatarConfig withColor(String slot, Color color) {
    final newColors = Map<String, Color>.from(colors);
    newColors[slot] = color;
    return copyWith(colors: newColors);
  }

  /// Remove a part selection
  AvatarConfig withoutPart(PartCategory category) {
    final newParts = Map<PartCategory, String?>.from(selectedParts);
    newParts.remove(category);
    return copyWith(selectedParts: newParts);
  }

  /// Get the selected part ID for a category
  String? getSelectedPart(PartCategory category) => selectedParts[category];

  /// Get a color value, with optional fallback
  Color getColor(String slot, [Color fallback = const Color(0xFFCCCCCC)]) {
    return colors[slot] ?? fallback;
  }

  /// Check if a category has a selection
  bool hasSelection(PartCategory category) =>
      selectedParts[category] != null && selectedParts[category]!.isNotEmpty;

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'selectedParts': selectedParts.map(
        (k, v) => MapEntry(k.assetFolder, v),
      ),
      'colors': colors.map(
        (k, v) => MapEntry(k, v.toARGB32().toRadixString(16).padLeft(8, '0')),
      ),
    };
  }

  /// Create from JSON
  factory AvatarConfig.fromJson(Map<String, dynamic> json) {
    final partsJson = json['selectedParts'] as Map<String, dynamic>?;
    final colorsJson = json['colors'] as Map<String, dynamic>?;

    return AvatarConfig(
      selectedParts: partsJson?.map((k, v) {
            final category = PartCategory.fromFolder(k);
            if (category == null) return MapEntry(PartCategory.face, null);
            return MapEntry(category, v as String?);
          }) ??
          {},
      colors: colorsJson?.map((k, v) {
            final colorValue = int.tryParse(v as String, radix: 16);
            return MapEntry(
              k,
              colorValue != null ? Color(colorValue) : const Color(0xFFCCCCCC),
            );
          }) ??
          {},
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AvatarConfig &&
          runtimeType == other.runtimeType &&
          _mapsEqual(selectedParts, other.selectedParts) &&
          _mapsEqual(colors, other.colors);

  @override
  int get hashCode => Object.hash(
        Object.hashAll(selectedParts.entries),
        Object.hashAll(colors.entries),
      );

  bool _mapsEqual<K, V>(Map<K, V> a, Map<K, V> b) {
    if (a.length != b.length) return false;
    for (final key in a.keys) {
      if (a[key] != b[key]) return false;
    }
    return true;
  }

  @override
  String toString() =>
      'AvatarConfig(parts: ${selectedParts.length}, colors: ${colors.length})';
}
