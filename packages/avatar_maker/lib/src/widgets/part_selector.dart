import 'package:flutter/material.dart';

import '../models/models.dart';
import '../registry/parts_registry.dart';
import '../rendering/avatar_composer.dart';
import 'avatar_widget.dart';

/// A compact horizontal part selector for a single category.
///
/// Useful when you want to embed part selection inline rather than
/// using the full [AvatarEditor].
///
/// Example:
/// ```dart
/// PartSelector(
///   category: PartCategory.eyes,
///   config: currentConfig,
///   registry: registry,
///   onPartSelected: (partId) => updateConfig(partId),
/// )
/// ```
class PartSelector extends StatelessWidget {
  /// Category to show parts for
  final PartCategory category;

  /// Current avatar config (for colors and current selection)
  final AvatarConfig config;

  /// Registry of available parts
  final PartsRegistry registry;

  /// Called when a part is selected
  final ValueChanged<String?> onPartSelected;

  /// Height of the selector
  final double height;

  /// Size of each thumbnail
  final double thumbnailSize;

  /// Whether to show "none" option
  final bool allowNone;

  /// Optional composer for caching
  final AvatarComposer? composer;

  const PartSelector({
    super.key,
    required this.category,
    required this.config,
    required this.registry,
    required this.onPartSelected,
    this.height = 80,
    this.thumbnailSize = 64,
    this.allowNone = true,
    this.composer,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final parts = registry.getPartsForCategory(category);
    final selectedId = config.getSelectedPart(category);

    return SizedBox(
      height: height,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        itemCount: parts.length + (allowNone ? 1 : 0),
        itemBuilder: (context, index) {
          // None option
          if (allowNone && index == 0) {
            return Padding(
              padding: const EdgeInsets.all(4),
              child: _Thumbnail(
                isSelected: selectedId == null,
                size: thumbnailSize,
                onTap: () => onPartSelected(null),
                child: Icon(
                  Icons.block,
                  size: thumbnailSize * 0.5,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            );
          }

          final part = parts[index - (allowNone ? 1 : 0)];
          final isSelected = part.id == selectedId;

          return Padding(
            padding: const EdgeInsets.all(4),
            child: _Thumbnail(
              isSelected: isSelected,
              size: thumbnailSize,
              onTap: () => onPartSelected(part.id),
              child: AvatarWidget(
                config: AvatarConfig(
                  selectedParts: {category: part.id},
                  colors: config.colors,
                ),
                registry: registry,
                composer: composer,
                placeholder: const SizedBox.shrink(),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Thumbnail extends StatelessWidget {
  final bool isSelected;
  final double size;
  final VoidCallback onTap;
  final Widget child;

  const _Thumbnail({
    required this.isSelected,
    required this.size,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected
                ? theme.colorScheme.primary
                : theme.colorScheme.outline.withValues(alpha: 0.2),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: theme.colorScheme.primary.withValues(alpha: 0.3),
                    blurRadius: 8,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        clipBehavior: Clip.antiAlias,
        child: child,
      ),
    );
  }
}

/// A simple color selector row.
///
/// Example:
/// ```dart
/// ColorSelector(
///   selectedColor: currentColor,
///   colors: skinTones,
///   onColorSelected: (color) => updateSkinColor(color),
/// )
/// ```
class ColorSelector extends StatelessWidget {
  /// Currently selected color
  final Color selectedColor;

  /// Available colors to choose from
  final List<Color> colors;

  /// Called when a color is selected
  final ValueChanged<Color> onColorSelected;

  /// Height of the selector
  final double height;

  /// Size of each color circle
  final double circleSize;

  const ColorSelector({
    super.key,
    required this.selectedColor,
    required this.colors,
    required this.onColorSelected,
    this.height = 48,
    this.circleSize = 32,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      height: height,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        itemCount: colors.length,
        itemBuilder: (context, index) {
          final color = colors[index];
          final isSelected = color == selectedColor;

          return Padding(
            padding: const EdgeInsets.all(4),
            child: GestureDetector(
              onTap: () => onColorSelected(color),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: circleSize,
                height: circleSize,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected
                        ? theme.colorScheme.primary
                        : theme.colorScheme.outline.withValues(alpha: 0.3),
                    width: isSelected ? 2 : 1,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: theme.colorScheme.primary
                                .withValues(alpha: 0.3),
                            blurRadius: 6,
                            spreadRadius: 1,
                          ),
                        ]
                      : null,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
