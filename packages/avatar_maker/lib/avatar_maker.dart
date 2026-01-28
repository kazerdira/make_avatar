/// A flexible, industrial-grade avatar creation package with layered SVG composition.
///
/// ## Getting Started
///
/// 1. Add SVG assets to the appropriate category folders
/// 2. Initialize the registry
/// 3. Create an avatar config
/// 4. Display with AvatarWidget or edit with AvatarEditor
///
/// ## Quick Example
///
/// ```dart
/// // Initialize registry (discovers SVG assets automatically)
/// final registry = await PartsRegistry.discover();
///
/// // Create default config
/// var config = AvatarConfig.defaults();
///
/// // Select some parts
/// config = config
///   .withPart(PartCategory.face, 'face_01')
///   .withPart(PartCategory.eyes, 'eyes_02')
///   .withColor('SKIN', Color(0xFFFFDBAC));
///
/// // Display
/// AvatarWidget(
///   config: config,
///   registry: registry,
///   size: 200,
/// )
/// ```
///
/// ## SVG Asset Guidelines
///
/// - Use consistent viewBox (e.g., `0 0 200 200`) for all parts
/// - Use uppercase placeholder colors (e.g., `fill="#SKIN"`)
/// - Place assets in category folders: `lib/assets/eyes/`, `lib/assets/hair/`, etc.
///
/// ## Color Slots
///
/// Common color slot names:
/// - `SKIN`, `SKIN_SHADOW` - Skin tones
/// - `HAIR_PRIMARY`, `HAIR_SECONDARY` - Hair colors
/// - `EYE_PRIMARY`, `EYE_SECONDARY`, `EYE_WHITE` - Eye colors
/// - `MOUTH`, `MOUTH_SECONDARY` - Lip colors
/// - `EYEBROW` - Eyebrow color
/// - `BEARD` - Facial hair color
/// - `CLOTHES_PRIMARY`, `CLOTHES_SECONDARY` - Clothing colors
/// - `ACCESSORY_PRIMARY`, `ACCESSORY_SECONDARY` - Accessory colors
library avatar_maker;

export 'src/models/models.dart';
export 'src/registry/registry.dart';
export 'src/rendering/rendering.dart';
export 'src/utils/utils.dart';
export 'src/widgets/widgets.dart';
