import 'dart:ui';

/// Utility for replacing placeholder colors in SVG strings.
///
/// SVG files should use placeholder color codes that get replaced at runtime.
///
/// Example SVG:
/// ```svg
/// <svg>
///   <circle fill="#SKIN" ... />
///   <path fill="#HAIR_PRIMARY" ... />
/// </svg>
/// ```
///
/// Usage:
/// ```dart
/// final colorized = SvgColorizer.apply(svgString, {
///   'SKIN': Color(0xFFFFDBAC),
///   'HAIR_PRIMARY': Color(0xFF2C1810),
/// });
/// ```
class SvgColorizer {
  SvgColorizer._();

  /// Apply color replacements to an SVG string.
  ///
  /// [svgString] - The raw SVG content
  /// [colorMap] - Map of slot names to colors
  ///
  /// Returns the SVG string with colors replaced.
  static String apply(String svgString, Map<String, Color> colorMap) {
    if (colorMap.isEmpty) return svgString;

    var result = svgString;

    for (final entry in colorMap.entries) {
      final slot = entry.key;
      final color = entry.value;
      final hexColor = _colorToHex(color);

      // Replace both formats: fill="#SLOT" and fill="#slot"
      // Also handles stroke and style attributes
      result = result
          .replaceAll('#$slot', '#$hexColor')
          .replaceAll('#${slot.toLowerCase()}', '#$hexColor')
          .replaceAll('#${slot.toUpperCase()}', '#$hexColor');
    }

    return result;
  }

  /// Apply color replacements and also handle opacity.
  ///
  /// This version also sets fill-opacity based on the color's alpha channel.
  static String applyWithOpacity(
      String svgString, Map<String, Color> colorMap) {
    if (colorMap.isEmpty) return svgString;

    var result = svgString;

    for (final entry in colorMap.entries) {
      final slot = entry.key;
      final color = entry.value;
      final hexColor = _colorToHex(color);
      final opacity = color.a.toStringAsFixed(2);

      // For colors with transparency, we need to handle it specially
      if (color.a < 1.0) {
        // Replace fill="#SLOT" with fill="#hexColor" fill-opacity="0.xx"
        result = result.replaceAllMapped(
          RegExp('fill="#$slot"', caseSensitive: false),
          (match) => 'fill="#$hexColor" fill-opacity="$opacity"',
        );
        result = result.replaceAllMapped(
          RegExp('stroke="#$slot"', caseSensitive: false),
          (match) => 'stroke="#$hexColor" stroke-opacity="$opacity"',
        );
      } else {
        result = result
            .replaceAll('#$slot', '#$hexColor')
            .replaceAll('#${slot.toLowerCase()}', '#$hexColor')
            .replaceAll('#${slot.toUpperCase()}', '#$hexColor');
      }
    }

    return result;
  }

  /// Extract all color slots from an SVG string.
  ///
  /// Finds all `#UPPERCASE_WORDS` patterns that look like placeholders.
  /// Useful for discovering what slots an SVG uses.
  static Set<String> extractSlots(String svgString) {
    final pattern = RegExp(r'#([A-Z][A-Z0-9_]+)');
    final matches = pattern.allMatches(svgString);
    return matches.map((m) => m.group(1)!).toSet();
  }

  /// Validate that an SVG has all required color slots.
  ///
  /// Returns a list of missing slots, empty if all present.
  static List<String> validateSlots(
    String svgString,
    List<String> requiredSlots,
  ) {
    final found = extractSlots(svgString);
    return requiredSlots.where((slot) => !found.contains(slot)).toList();
  }

  /// Convert a Color to hex string (without #).
  static String _colorToHex(Color color) {
    // Get RGB values (ignore alpha for the hex color itself)
    final r = (color.r * 255).round().toRadixString(16).padLeft(2, '0');
    final g = (color.g * 255).round().toRadixString(16).padLeft(2, '0');
    final b = (color.b * 255).round().toRadixString(16).padLeft(2, '0');
    return '$r$g$b'.toUpperCase();
  }

  /// Parse a hex color string to Color.
  static Color hexToColor(String hex) {
    final buffer = StringBuffer();
    if (hex.length == 6 || hex.length == 7) {
      buffer.write('FF');
    }
    buffer.write(hex.replaceFirst('#', ''));
    return Color(int.parse(buffer.toString(), radix: 16));
  }
}
