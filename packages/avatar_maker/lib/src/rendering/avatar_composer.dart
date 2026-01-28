import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../models/models.dart';
import '../registry/parts_registry.dart';
import '../utils/svg_colorizer.dart';

/// Composes avatar parts into a renderable widget.
///
/// This handles:
/// - Loading SVG assets
/// - Applying color customizations
/// - Layering parts in correct z-order
/// - Caching for performance
class AvatarComposer {
  final PartsRegistry registry;
  final AssetBundle? _bundle;

  /// Cache for loaded SVG strings
  final Map<String, String> _svgCache = {};

  AvatarComposer({
    required this.registry,
    AssetBundle? bundle,
  }) : _bundle = bundle;

  /// Build a list of widgets for the avatar layers.
  ///
  /// Returns widgets sorted by zIndex, ready to be stacked.
  Future<List<Widget>> compose(
    AvatarConfig config, {
    BoxFit fit = BoxFit.contain,
    Alignment alignment = Alignment.center,
  }) async {
    final widgets = <_LayerData>[];

    // Collect all selected parts
    for (final entry in config.selectedParts.entries) {
      final partId = entry.value;
      if (partId == null || partId.isEmpty) continue;

      final part = registry.getPart(partId);
      if (part == null) continue;

      // Load and colorize SVG
      final svgString = await _loadSvg(part.assetPath);
      if (svgString == null) continue;

      final colorizedSvg = SvgColorizer.apply(svgString, config.colors);

      widgets.add(_LayerData(
        zIndex: part.zIndex,
        offset: part.offset,
        widget: SvgPicture.string(
          colorizedSvg,
          fit: fit,
          alignment: alignment,
        ),
      ));
    }

    // Sort by zIndex
    widgets.sort((a, b) => a.zIndex.compareTo(b.zIndex));

    // Apply offsets and return
    return widgets.map((layer) {
      if (layer.offset == Offset.zero) {
        return layer.widget;
      }
      return Transform.translate(
        offset: layer.offset,
        child: layer.widget,
      );
    }).toList();
  }

  /// Compose synchronously using pre-loaded SVGs.
  ///
  /// Call [preload] first to populate the cache.
  List<Widget> composeSync(
    AvatarConfig config, {
    BoxFit fit = BoxFit.contain,
    Alignment alignment = Alignment.center,
  }) {
    final widgets = <_LayerData>[];

    for (final entry in config.selectedParts.entries) {
      final partId = entry.value;
      if (partId == null || partId.isEmpty) continue;

      final part = registry.getPart(partId);
      if (part == null) continue;

      final svgString = _svgCache[part.assetPath];
      if (svgString == null) continue;

      final colorizedSvg = SvgColorizer.apply(svgString, config.colors);

      widgets.add(_LayerData(
        zIndex: part.zIndex,
        offset: part.offset,
        widget: SvgPicture.string(
          colorizedSvg,
          fit: fit,
          alignment: alignment,
        ),
      ));
    }

    widgets.sort((a, b) => a.zIndex.compareTo(b.zIndex));

    return widgets.map((layer) {
      if (layer.offset == Offset.zero) {
        return layer.widget;
      }
      return Transform.translate(
        offset: layer.offset,
        child: layer.widget,
      );
    }).toList();
  }

  /// Preload SVGs for a config into cache.
  Future<void> preload(AvatarConfig config) async {
    for (final partId in config.selectedParts.values) {
      if (partId == null || partId.isEmpty) continue;

      final part = registry.getPart(partId);
      if (part == null) continue;

      if (!_svgCache.containsKey(part.assetPath)) {
        final svg = await _loadSvg(part.assetPath);
        if (svg != null) {
          _svgCache[part.assetPath] = svg;
        }
      }
    }
  }

  /// Preload all parts in registry
  Future<void> preloadAll() async {
    for (final part in registry.all) {
      if (!_svgCache.containsKey(part.assetPath)) {
        final svg = await _loadSvg(part.assetPath);
        if (svg != null) {
          _svgCache[part.assetPath] = svg;
        }
      }
    }
  }

  /// Preload parts for a specific category
  Future<void> preloadCategory(PartCategory category) async {
    for (final part in registry.getPartsForCategory(category)) {
      if (!_svgCache.containsKey(part.assetPath)) {
        final svg = await _loadSvg(part.assetPath);
        if (svg != null) {
          _svgCache[part.assetPath] = svg;
        }
      }
    }
  }

  /// Clear the SVG cache
  void clearCache() => _svgCache.clear();

  /// Check if a part is cached
  bool isCached(String assetPath) => _svgCache.containsKey(assetPath);

  /// Get cache size
  int get cacheSize => _svgCache.length;

  Future<String?> _loadSvg(String assetPath) async {
    try {
      final bundle = _bundle ?? rootBundle;
      return await bundle.loadString(assetPath);
    } catch (e) {
      debugPrint('AvatarComposer: Failed to load $assetPath: $e');
      return null;
    }
  }
}

/// Internal class to hold layer data during composition
class _LayerData {
  final int zIndex;
  final Offset offset;
  final Widget widget;

  const _LayerData({
    required this.zIndex,
    required this.offset,
    required this.widget,
  });
}
