import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/models.dart';

/// Registry for all available avatar parts.
///
/// This class discovers and manages all SVG parts available in the assets.
/// It can be populated in two ways:
///
/// 1. **Automatic discovery** (from asset manifest):
///    ```dart
///    final registry = await PartsRegistry.discover('packages/avatar_maker/lib/assets');
///    ```
///
/// 2. **Manual registration**:
///    ```dart
///    final registry = PartsRegistry();
///    registry.register(AvatarPart(...));
///    ```
///
/// 3. **From JSON definition**:
///    ```dart
///    final registry = await PartsRegistry.fromAssetManifest('assets/parts.json');
///    ```
class PartsRegistry {
  final Map<String, AvatarPart> _parts = {};
  final Map<PartCategory, List<AvatarPart>> _byCategory = {};

  /// Default constructor
  PartsRegistry();

  /// Get all registered parts
  Iterable<AvatarPart> get all => _parts.values;

  /// Get total count of parts
  int get count => _parts.length;

  /// Check if empty
  bool get isEmpty => _parts.isEmpty;

  /// Get all categories that have parts
  Set<PartCategory> get availableCategories => _byCategory.keys.toSet();

  /// Register a single part
  void register(AvatarPart part) {
    _parts[part.id] = part;
    _byCategory.putIfAbsent(part.category, () => []).add(part);
  }

  /// Register multiple parts
  void registerAll(Iterable<AvatarPart> parts) {
    for (final part in parts) {
      register(part);
    }
  }

  /// Unregister a part by ID
  void unregister(String partId) {
    final part = _parts.remove(partId);
    if (part != null) {
      _byCategory[part.category]?.remove(part);
    }
  }

  /// Clear all registrations
  void clear() {
    _parts.clear();
    _byCategory.clear();
  }

  /// Get a part by ID
  AvatarPart? getPart(String id) => _parts[id];

  /// Get all parts for a category
  List<AvatarPart> getPartsForCategory(PartCategory category) {
    return List.unmodifiable(_byCategory[category] ?? []);
  }

  /// Get parts sorted by zIndex (for rendering)
  List<AvatarPart> getSortedParts(Iterable<String> partIds) {
    final parts =
        partIds.map((id) => _parts[id]).whereType<AvatarPart>().toList();
    parts.sort((a, b) => a.zIndex.compareTo(b.zIndex));
    return parts;
  }

  /// Discover parts from asset bundle.
  ///
  /// This scans the asset manifest for SVG files in the given base path.
  /// Parts are auto-registered with default zIndex values based on their category.
  ///
  /// [basePath] - Base path to scan (e.g., 'packages/avatar_maker/lib/assets')
  /// [bundle] - Asset bundle to use (defaults to rootBundle)
  static Future<PartsRegistry> discover({
    String basePath = 'lib/assets',
    AssetBundle? bundle,
  }) async {
    final registry = PartsRegistry();
    final assetBundle = bundle ?? rootBundle;

    // Load the asset manifest - try different formats for compatibility
    Map<String, dynamic> manifest;
    try {
      final manifestContent =
          await assetBundle.loadString('AssetManifest.json');
      manifest = json.decode(manifestContent) as Map<String, dynamic>;
    } catch (e) {
      // Try the newer smcbin format or handle error
      try {
        final manifestContent =
            await assetBundle.loadString('AssetManifest.smcbin');
        manifest = json.decode(manifestContent) as Map<String, dynamic>;
      } catch (e2) {
        // If neither works, return empty registry
        return registry;
      }
    }

    // Find all SVG files in our asset directories
    for (final assetPath in manifest.keys) {
      if (!assetPath.endsWith('.svg')) continue;
      if (!assetPath.contains(basePath)) continue;

      // Parse the path to extract category and part ID
      // Expected format: basePath/category/partId.svg
      final relativePath = assetPath.split(basePath).last;
      final segments =
          relativePath.split('/').where((s) => s.isNotEmpty).toList();

      if (segments.length < 2) continue;

      final categoryFolder = segments[0];
      final fileName = segments[1];
      final category = PartCategory.fromFolder(categoryFolder);

      if (category == null) continue;

      // Extract part ID from filename (remove .svg)
      final partId = fileName.replaceAll('.svg', '');

      // Check if this is a back layer (e.g., hair_01_back.svg)
      final isBackLayer = partId.endsWith('_back');

      // Determine zIndex based on category and layer type
      int zIndex = _getDefaultZIndex(category, isBackLayer);

      registry.register(AvatarPart(
        id: partId,
        category: category,
        assetPath: assetPath,
        zIndex: zIndex,
        colorSlots: _getDefaultColorSlots(category),
        isBackLayer: isBackLayer,
      ));
    }

    return registry;
  }

  /// Load parts from a JSON manifest file.
  ///
  /// The JSON should be an array of part definitions:
  /// ```json
  /// [
  ///   {
  ///     "id": "eyes_01",
  ///     "category": "eyes",
  ///     "assetPath": "lib/assets/eyes/eyes_01.svg",
  ///     "zIndex": 22,
  ///     "colorSlots": ["EYE_PRIMARY", "EYE_SECONDARY"]
  ///   }
  /// ]
  /// ```
  static Future<PartsRegistry> fromJson(
    String jsonPath, {
    AssetBundle? bundle,
  }) async {
    final registry = PartsRegistry();
    final assetBundle = bundle ?? rootBundle;

    final content = await assetBundle.loadString(jsonPath);
    final List<dynamic> partsJson = json.decode(content);

    for (final partJson in partsJson) {
      registry.register(AvatarPart.fromJson(partJson as Map<String, dynamic>));
    }

    return registry;
  }

  /// Create from a list of part definitions
  factory PartsRegistry.from(List<AvatarPart> parts) {
    final registry = PartsRegistry();
    registry.registerAll(parts);
    return registry;
  }

  /// Get default zIndex for a category
  static int _getDefaultZIndex(PartCategory category, bool isBackLayer) {
    if (isBackLayer) return 5; // Back layers always render first

    return switch (category) {
      PartCategory.face => 10,
      PartCategory.eyes => 22,
      PartCategory.eyebrows => 24,
      PartCategory.nose => 20,
      PartCategory.mouth => 21,
      PartCategory.hair => 45,
      PartCategory.beard => 30,
      PartCategory.accessories => 50,
      PartCategory.clothes => 60,
    };
  }

  /// Get default color slots for a category
  static List<String> _getDefaultColorSlots(PartCategory category) {
    return switch (category) {
      PartCategory.face => ['SKIN', 'SKIN_SHADOW'],
      PartCategory.eyes => ['EYE_PRIMARY', 'EYE_SECONDARY', 'EYE_WHITE'],
      PartCategory.eyebrows => ['EYEBROW'],
      PartCategory.nose => ['SKIN', 'SKIN_SHADOW'],
      PartCategory.mouth => ['MOUTH', 'MOUTH_SECONDARY'],
      PartCategory.hair => ['HAIR_PRIMARY', 'HAIR_SECONDARY'],
      PartCategory.beard => ['BEARD'],
      PartCategory.accessories => ['ACCESSORY_PRIMARY', 'ACCESSORY_SECONDARY'],
      PartCategory.clothes => ['CLOTHES_PRIMARY', 'CLOTHES_SECONDARY'],
    };
  }

  /// Export registry to JSON
  String toJson() {
    return json.encode(_parts.values.map((p) => p.toJson()).toList());
  }
}
