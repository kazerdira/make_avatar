# Avatar Maker

A flexible, industrial-grade Flutter package for creating customizable avatars using layered SVG composition.

## Features

- **Layered SVG Composition**: Stack multiple SVG parts with proper z-ordering
- **Runtime Color Customization**: Replace placeholder colors in SVGs at runtime
- **Auto-Discovery**: Automatically discovers SVG assets from your asset folders
- **Full Editor Widget**: Ready-to-use avatar editor with category tabs and color pickers
- **Flexible Architecture**: Easy to extend with custom parts and categories
- **Serializable Config**: Save and restore avatar configurations as JSON
- **Performance Optimized**: SVG caching and synchronous rendering options

## Installation

Add to your `pubspec.yaml`:

```yaml
dependencies:
  avatar_maker:
    path: path/to/avatar_maker
```

## Quick Start

### 1. Add SVG Assets

Place your SVG files in the appropriate category folders:

```
lib/assets/
├── face/
│   ├── face_01.svg
│   └── face_02.svg
├── eyes/
│   ├── eyes_01.svg
│   └── eyes_02.svg
├── hair/
│   ├── hair_01.svg
│   └── hair_02_back.svg  # Back layer (renders behind face)
└── ... (other categories)
```

### 2. Initialize the Registry

```dart
// Discover all SVG parts automatically
final registry = await PartsRegistry.discover(
  basePath: 'lib/assets',  // or 'packages/your_package/lib/assets' if in a package
);
```

### 3. Create a Config and Display

```dart
// Create default config with preset colors
var config = AvatarConfig.defaults();

// Select parts
config = config
    .withPart(PartCategory.face, 'face_01')
    .withPart(PartCategory.eyes, 'eyes_02')
    .withPart(PartCategory.hair, 'hair_01');

// Customize colors
config = config
    .withColor('SKIN', Color(0xFFFFDBAC))
    .withColor('HAIR_PRIMARY', Color(0xFF2C1810));

// Display
AvatarWidget(
  config: config,
  registry: registry,
  size: 200,
)
```

### 4. Use the Editor (Optional)

```dart
AvatarEditor(
  initialConfig: AvatarConfig.defaults(),
  registry: registry,
  onChanged: (config) {
    // Called on every change
    print('Config updated');
  },
  onSave: (config) {
    // Called when user presses save
    final json = config.toJson();
    // Persist the JSON
  },
)
```

## SVG Asset Guidelines

### Consistent ViewBox

All SVGs should use the same viewBox for proper alignment:

```svg
<svg viewBox="0 0 200 200" xmlns="http://www.w3.org/2000/svg">
  ...
</svg>
```

### Placeholder Colors

Use uppercase placeholder names for colors that should be customizable:

```svg
<svg viewBox="0 0 200 200" xmlns="http://www.w3.org/2000/svg">
  <ellipse fill="#SKIN" ... />
  <circle fill="#EYE_PRIMARY" ... />
  <path fill="#HAIR_PRIMARY" ... />
</svg>
```

### Standard Color Slots

| Slot | Usage |
|------|-------|
| `SKIN` | Skin base color |
| `SKIN_SHADOW` | Skin shadows |
| `HAIR_PRIMARY` | Main hair color |
| `HAIR_SECONDARY` | Hair highlights/shadows |
| `EYE_PRIMARY` | Iris color |
| `EYE_SECONDARY` | Pupil/eye details |
| `EYE_WHITE` | Eye whites |
| `EYEBROW` | Eyebrow color |
| `MOUTH` | Lip color |
| `MOUTH_SECONDARY` | Mouth details |
| `BEARD` | Facial hair |
| `CLOTHES_PRIMARY` | Main clothing color |
| `CLOTHES_SECONDARY` | Clothing accents |
| `ACCESSORY_PRIMARY` | Accessory color |
| `ACCESSORY_SECONDARY` | Accessory accents |

### Back Layers (Hair Behind Face)

For hair that should render behind the face, use the `_back` suffix:

```
hair/
├── hair_01.svg           # Front layer (z-index: 45)
├── hair_02_back.svg      # Back layer (z-index: 5)
└── hair_02.svg           # Front layer for same style
```

## Z-Index Reference

Default z-index values (higher = renders on top):

| Category | Default z-index |
|----------|-----------------|
| Back layers (`*_back.svg`) | 5 |
| Face | 10 |
| Nose | 20 |
| Mouth | 21 |
| Eyes | 22 |
| Eyebrows | 24 |
| Beard | 30 |
| Hair (front) | 45 |
| Accessories | 50 |
| Clothes | 60 |

## Advanced Usage

### Custom Part Registration

```dart
final registry = PartsRegistry();

registry.register(AvatarPart(
  id: 'custom_eyes',
  category: PartCategory.eyes,
  assetPath: 'assets/custom/my_eyes.svg',
  zIndex: 25,  // Custom z-index
  colorSlots: ['EYE_PRIMARY', 'CUSTOM_COLOR'],
  offset: Offset(0, -5),  // Position adjustment
));
```

### From JSON Manifest

```dart
// parts.json
[
  {
    "id": "eyes_anime",
    "category": "eyes",
    "assetPath": "lib/assets/eyes/eyes_anime.svg",
    "zIndex": 22,
    "colorSlots": ["EYE_PRIMARY", "EYE_SECONDARY"]
  }
]

// Load
final registry = await PartsRegistry.fromJson('assets/parts.json');
```

### Sharing Composer Cache

```dart
// Create a shared composer for better performance
final composer = AvatarComposer(registry: registry);

// Preload all parts
await composer.preloadAll();

// Use in multiple widgets
AvatarWidget(
  config: config1,
  registry: registry,
  composer: composer,  // Shared composer
)

AvatarWidget(
  config: config2,
  registry: registry,
  composer: composer,  // Same composer, shared cache
)
```

### Synchronous Rendering

```dart
// Preload first
await composer.preload(config);

// Then use sync widget (no loading state)
AvatarWidgetSync(
  config: config,
  composer: composer,
)
```

### Inline Part Selectors

```dart
PartSelector(
  category: PartCategory.hair,
  config: currentConfig,
  registry: registry,
  onPartSelected: (partId) {
    setState(() {
      currentConfig = currentConfig.withPart(PartCategory.hair, partId);
    });
  },
)
```

### Color Selectors

```dart
ColorSelector(
  selectedColor: currentConfig.getColor('SKIN'),
  colors: skinTones,
  onColorSelected: (color) {
    setState(() {
      currentConfig = currentConfig.withColor('SKIN', color);
    });
  },
)
```

## Persistence

```dart
// Save
final json = config.toJson();
final jsonString = jsonEncode(json);
await prefs.setString('avatar', jsonString);

// Load
final jsonString = prefs.getString('avatar');
if (jsonString != null) {
  final json = jsonDecode(jsonString);
  config = AvatarConfig.fromJson(json);
}
```

## Project Structure

```
lib/
├── avatar_maker.dart           # Main export
├── src/
│   ├── models/
│   │   ├── avatar_config.dart  # User selections & colors
│   │   ├── avatar_part.dart    # Part metadata
│   │   └── part_category.dart  # Category enum
│   ├── registry/
│   │   └── parts_registry.dart # Part discovery & management
│   ├── rendering/
│   │   └── avatar_composer.dart # SVG loading & composition
│   ├── utils/
│   │   └── svg_colorizer.dart  # Color replacement
│   └── widgets/
│       ├── avatar_widget.dart  # Display widget
│       ├── avatar_editor.dart  # Full editor
│       └── part_selector.dart  # Inline selectors
└── assets/                     # SVG assets by category
```

## Adding New Categories

1. Add to `PartCategory` enum in `part_category.dart`
2. Add default z-index in `PartsRegistry._getDefaultZIndex()`
3. Add default color slots in `PartsRegistry._getDefaultColorSlots()`
4. Create asset folder and add SVGs
5. Update `pubspec.yaml` assets section

## License

MIT
