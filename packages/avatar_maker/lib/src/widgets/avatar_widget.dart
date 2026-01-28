import 'package:flutter/material.dart';

import '../models/models.dart';
import '../registry/parts_registry.dart';
import '../rendering/avatar_composer.dart';

/// Main widget for displaying an avatar.
///
/// Example:
/// ```dart
/// AvatarWidget(
///   config: myAvatarConfig,
///   registry: partsRegistry,
///   size: 200,
/// )
/// ```
class AvatarWidget extends StatefulWidget {
  /// The avatar configuration
  final AvatarConfig config;

  /// Registry containing available parts
  final PartsRegistry registry;

  /// Size of the avatar (width and height)
  final double? size;

  /// Width of the avatar (if size is null)
  final double? width;

  /// Height of the avatar (if size is null)
  final double? height;

  /// Background color
  final Color? backgroundColor;

  /// Background decoration (overrides backgroundColor)
  final Decoration? backgroundDecoration;

  /// How to fit the SVGs
  final BoxFit fit;

  /// Alignment within the container
  final Alignment alignment;

  /// Widget to show while loading
  final Widget? placeholder;

  /// Widget to show on error
  final Widget? errorWidget;

  /// Clip behavior
  final Clip clipBehavior;

  /// Optional composer (for sharing cache across widgets)
  final AvatarComposer? composer;

  const AvatarWidget({
    super.key,
    required this.config,
    required this.registry,
    this.size,
    this.width,
    this.height,
    this.backgroundColor,
    this.backgroundDecoration,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.placeholder,
    this.errorWidget,
    this.clipBehavior = Clip.none,
    this.composer,
  });

  @override
  State<AvatarWidget> createState() => _AvatarWidgetState();
}

class _AvatarWidgetState extends State<AvatarWidget> {
  late AvatarComposer _composer;
  List<Widget>? _layers;
  bool _loading = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _composer = widget.composer ?? AvatarComposer(registry: widget.registry);
    _loadAvatar(isInitial: true);
  }

  @override
  void didUpdateWidget(AvatarWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Reload if config or registry changed
    if (widget.config != oldWidget.config ||
        widget.registry != oldWidget.registry) {
      _loadAvatar();
    }

    // Update composer if provided
    if (widget.composer != null && widget.composer != oldWidget.composer) {
      _composer = widget.composer!;
      _loadAvatar();
    }
  }

  Future<void> _loadAvatar({bool isInitial = false}) async {
    // Only show loading on initial load, not updates
    if (isInitial) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    try {
      final layers = await _composer.compose(
        widget.config,
        fit: widget.fit,
        alignment: widget.alignment,
      );

      if (mounted) {
        setState(() {
          _layers = layers;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e;
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final effectiveWidth = widget.size ?? widget.width;
    final effectiveHeight = widget.size ?? widget.height;

    Widget content;

    if (_loading) {
      content = widget.placeholder ??
          const Center(child: CircularProgressIndicator.adaptive());
    } else if (_error != null) {
      content = widget.errorWidget ??
          Center(
            child: Icon(
              Icons.error_outline,
              color: Theme.of(context).colorScheme.error,
            ),
          );
    } else if (_layers == null || _layers!.isEmpty) {
      content = widget.placeholder ?? const SizedBox.shrink();
    } else {
      content = Stack(
        fit: StackFit.expand,
        alignment: widget.alignment,
        clipBehavior: widget.clipBehavior,
        children: _layers!,
      );
    }

    return RepaintBoundary(
      child: Container(
        width: effectiveWidth,
        height: effectiveHeight,
        decoration: widget.backgroundDecoration,
        color:
            widget.backgroundDecoration == null ? widget.backgroundColor : null,
        clipBehavior: widget.clipBehavior,
        child: content,
      ),
    );
  }
}

/// A synchronous version of AvatarWidget that requires pre-loaded SVGs.
///
/// Use this when you need immediate rendering without async loading.
/// Call [AvatarComposer.preload] before using this widget.
class AvatarWidgetSync extends StatelessWidget {
  final AvatarConfig config;
  final AvatarComposer composer;
  final double? size;
  final double? width;
  final double? height;
  final Color? backgroundColor;
  final Decoration? backgroundDecoration;
  final BoxFit fit;
  final Alignment alignment;
  final Clip clipBehavior;

  const AvatarWidgetSync({
    super.key,
    required this.config,
    required this.composer,
    this.size,
    this.width,
    this.height,
    this.backgroundColor,
    this.backgroundDecoration,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.clipBehavior = Clip.none,
  });

  @override
  Widget build(BuildContext context) {
    final layers = composer.composeSync(
      config,
      fit: fit,
      alignment: alignment,
    );

    final effectiveWidth = size ?? width;
    final effectiveHeight = size ?? height;

    return Container(
      width: effectiveWidth,
      height: effectiveHeight,
      decoration: backgroundDecoration,
      color: backgroundDecoration == null ? backgroundColor : null,
      clipBehavior: clipBehavior,
      child: Stack(
        fit: StackFit.expand,
        alignment: alignment,
        clipBehavior: clipBehavior,
        children: layers,
      ),
    );
  }
}
