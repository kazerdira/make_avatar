import 'package:flutter/material.dart';

import '../models/models.dart';
import '../registry/parts_registry.dart';
import '../rendering/avatar_composer.dart';
import 'avatar_widget.dart';

/// Callback when avatar config changes
typedef AvatarConfigCallback = void Function(AvatarConfig config);

/// Full-featured avatar editor widget.
///
/// Provides:
/// - Category tabs for switching between part types
/// - Grid of available parts per category
/// - Color picker for customization
/// - Live preview of the avatar
///
/// Example:
/// ```dart
/// AvatarEditor(
///   initialConfig: AvatarConfig.defaults(),
///   registry: partsRegistry,
///   onChanged: (config) => print('Config updated'),
/// )
/// ```
class AvatarEditor extends StatefulWidget {
  /// Initial avatar configuration
  final AvatarConfig initialConfig;

  /// Registry of available parts
  final PartsRegistry registry;

  /// Called whenever the config changes
  final AvatarConfigCallback? onChanged;

  /// Called when user confirms/saves
  final AvatarConfigCallback? onSave;

  /// Size of the preview avatar
  final double previewSize;

  /// Size of part thumbnails in the selector
  final double thumbnailSize;

  /// Whether to show color pickers
  final bool showColorPickers;

  /// Custom color palette (if not provided, uses defaults)
  final List<Color>? colorPalette;

  /// Categories to show (if null, shows all available)
  final List<PartCategory>? categories;

  /// Background color for the preview
  final Color? previewBackgroundColor;

  /// Optional composer for caching
  final AvatarComposer? composer;

  const AvatarEditor({
    super.key,
    required this.initialConfig,
    required this.registry,
    this.onChanged,
    this.onSave,
    this.previewSize = 200,
    this.thumbnailSize = 64,
    this.showColorPickers = true,
    this.colorPalette,
    this.categories,
    this.previewBackgroundColor,
    this.composer,
  });

  @override
  State<AvatarEditor> createState() => _AvatarEditorState();
}

class _AvatarEditorState extends State<AvatarEditor>
    with SingleTickerProviderStateMixin {
  late AvatarConfig _config;
  late AvatarComposer _composer;
  late TabController _tabController;
  late List<PartCategory> _categories;

  @override
  void initState() {
    super.initState();
    _config = widget.initialConfig;
    _composer = widget.composer ?? AvatarComposer(registry: widget.registry);

    // Get available categories
    _categories =
        widget.categories ?? widget.registry.availableCategories.toList()
          ..sort((a, b) => a.index.compareTo(b.index));

    _tabController = TabController(
      length: _categories.length + (widget.showColorPickers ? 1 : 0),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _updateConfig(AvatarConfig newConfig) {
    setState(() => _config = newConfig);
    widget.onChanged?.call(newConfig);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        // Preview
        Container(
          padding: const EdgeInsets.all(16),
          child: AvatarWidget(
            config: _config,
            registry: widget.registry,
            size: widget.previewSize,
            backgroundColor: widget.previewBackgroundColor ??
                theme.colorScheme.surfaceContainerHighest,
            composer: _composer,
          ),
        ),

        // Category tabs
        TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: [
            ..._categories.map((c) => Tab(text: c.displayName)),
            if (widget.showColorPickers) const Tab(text: 'Colors'),
          ],
        ),

        // Content
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              ..._categories.map((c) => _buildPartSelector(c)),
              if (widget.showColorPickers) _buildColorPickers(),
            ],
          ),
        ),

        // Save button (if callback provided)
        if (widget.onSave != null)
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => widget.onSave?.call(_config),
                child: const Text('Save'),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPartSelector(PartCategory category) {
    final parts = widget.registry.getPartsForCategory(category);
    final selectedId = _config.getSelectedPart(category);

    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: widget.thumbnailSize + 16,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
      ),
      itemCount: parts.length + 1, // +1 for "none" option
      itemBuilder: (context, index) {
        // First item is "none" option
        if (index == 0) {
          return _PartThumbnail(
            isSelected: selectedId == null,
            size: widget.thumbnailSize,
            onTap: () => _updateConfig(_config.withoutPart(category)),
            child: const Icon(Icons.block, size: 32),
          );
        }

        final part = parts[index - 1];
        final isSelected = part.id == selectedId;

        return _PartThumbnail(
          isSelected: isSelected,
          size: widget.thumbnailSize,
          onTap: () => _updateConfig(_config.withPart(category, part.id)),
          child: AvatarWidget(
            config: AvatarConfig(
              selectedParts: {category: part.id},
              colors: _config.colors,
            ),
            registry: widget.registry,
            composer: _composer,
          ),
        );
      },
    );
  }

  Widget _buildColorPickers() {
    final colorSlots = <String, Color>{};

    // Collect all color slots from selected parts
    for (final entry in _config.selectedParts.entries) {
      final partId = entry.value;
      if (partId == null) continue;

      final part = widget.registry.getPart(partId);
      if (part == null) continue;

      for (final slot in part.colorSlots) {
        colorSlots[slot] = _config.getColor(slot);
      }
    }

    // If no parts selected, show all common color slots
    if (colorSlots.isEmpty) {
      colorSlots.addAll(_config.colors);
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: colorSlots.entries.map((entry) {
        return _ColorPickerRow(
          label: _formatColorSlotName(entry.key),
          color: entry.value,
          palette: widget.colorPalette ?? _defaultPalette,
          onColorChanged: (color) {
            _updateConfig(_config.withColor(entry.key, color));
          },
        );
      }).toList(),
    );
  }

  String _formatColorSlotName(String slot) {
    // Convert SNAKE_CASE to Title Case
    return slot
        .toLowerCase()
        .split('_')
        .map((word) =>
            word.isEmpty ? '' : '${word[0].toUpperCase()}${word.substring(1)}')
        .join(' ');
  }

  static const _defaultPalette = [
    // Skin tones
    Color(0xFFFFDBAC),
    Color(0xFFE8C097),
    Color(0xFFD4A574),
    Color(0xFFC68642),
    Color(0xFF8D5524),
    Color(0xFF6B4423),
    // Hair colors
    Color(0xFF090806),
    Color(0xFF2C1810),
    Color(0xFF4A3728),
    Color(0xFF6B4423),
    Color(0xFF8B4513),
    Color(0xFFB87333),
    Color(0xFFD4A574),
    Color(0xFFE6BE8A),
    Color(0xFFF5DEB3),
    Color(0xFFFFFFFF),
    // Eye colors
    Color(0xFF634E34),
    Color(0xFF3D671D),
    Color(0xFF2E536F),
    Color(0xFF497665),
    Color(0xFF7B3F00),
    Color(0xFF1C1C1C),
    // Clothing/accessory colors
    Color(0xFFE53935),
    Color(0xFFD81B60),
    Color(0xFF8E24AA),
    Color(0xFF5E35B1),
    Color(0xFF3949AB),
    Color(0xFF1E88E5),
    Color(0xFF039BE5),
    Color(0xFF00ACC1),
    Color(0xFF00897B),
    Color(0xFF43A047),
    Color(0xFF7CB342),
    Color(0xFFFDD835),
    Color(0xFFFFB300),
    Color(0xFFFB8C00),
    Color(0xFFF4511E),
    Color(0xFF6D4C41),
    Color(0xFF757575),
    Color(0xFF546E7A),
    Color(0xFF000000),
    Color(0xFFFFFFFF),
  ];
}

class _PartThumbnail extends StatelessWidget {
  final bool isSelected;
  final double size;
  final VoidCallback onTap;
  final Widget child;

  const _PartThumbnail({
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
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected
                ? theme.colorScheme.primary
                : theme.colorScheme.outline.withValues(alpha: 0.3),
            width: isSelected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: child,
      ),
    );
  }
}

class _ColorPickerRow extends StatelessWidget {
  final String label;
  final Color color;
  final List<Color> palette;
  final ValueChanged<Color> onColorChanged;

  const _ColorPickerRow({
    required this.label,
    required this.color,
    required this.palette,
    required this.onColorChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(color: theme.colorScheme.outline),
                ),
              ),
              const SizedBox(width: 12),
              Text(label, style: theme.textTheme.titleSmall),
            ],
          ),
        ),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: palette.map((c) {
            final isSelected = c == color;
            return GestureDetector(
              onTap: () => onColorChanged(c),
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: c,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected
                        ? theme.colorScheme.primary
                        : theme.colorScheme.outline.withValues(alpha: 0.3),
                    width: isSelected ? 2 : 1,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
