/// Categories for avatar parts.
///
/// Each category represents a distinct layer of the avatar.
/// The order here does NOT determine render order - that's handled by [zIndex].
enum PartCategory {
  /// Base face shape
  face('face', 'Face'),

  /// Eyes
  eyes('eyes', 'Eyes'),

  /// Eyebrows
  eyebrows('eyebrows', 'Eyebrows'),

  /// Nose
  nose('nose', 'Nose'),

  /// Mouth/lips
  mouth('mouth', 'Mouth'),

  /// Hair (can have back and front layers)
  hair('hair', 'Hair'),

  /// Facial hair
  beard('beard', 'Beard'),

  /// Glasses, earrings, etc.
  accessories('accessories', 'Accessories'),

  /// Shirts, jackets, etc.
  clothes('clothes', 'Clothes');

  const PartCategory(this.assetFolder, this.displayName);

  /// Folder name inside assets directory
  final String assetFolder;

  /// Human-readable name for UI
  final String displayName;

  /// Get category from folder name
  static PartCategory? fromFolder(String folder) {
    for (final category in values) {
      if (category.assetFolder == folder) return category;
    }
    return null;
  }
}
