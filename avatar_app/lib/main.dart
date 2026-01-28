import 'package:flutter/material.dart';
import 'package:avatar_maker/avatar_maker.dart';

void main() {
  runApp(const AvatarApp());
}

class AvatarApp extends StatelessWidget {
  const AvatarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Avatar Maker App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  PartsRegistry? _registry;
  AvatarComposer? _composer; // Shared composer for caching
  AvatarConfig _config = AvatarConfig.defaults();
  bool _loading = true;
  bool _preloading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initRegistry();
  }

  Future<void> _initRegistry() async {
    try {
      // Create registry manually with known parts
      final registry = PartsRegistry();

      // Register face parts
      registry.register(
        AvatarPart(
          id: 'face_01',
          category: PartCategory.face,
          assetPath: 'packages/avatar_maker/lib/assets/face/face_01.svg',
          zIndex: 10,
          colorSlots: ['SKIN', 'SKIN_SHADOW'],
        ),
      );
      registry.register(
        AvatarPart(
          id: 'face_02',
          category: PartCategory.face,
          assetPath: 'packages/avatar_maker/lib/assets/face/face_02.svg',
          zIndex: 10,
          colorSlots: ['SKIN', 'SKIN_SHADOW'],
        ),
      );

      // Register eyes parts
      registry.register(
        AvatarPart(
          id: 'eyes_01',
          category: PartCategory.eyes,
          assetPath: 'packages/avatar_maker/lib/assets/eyes/eyes_01.svg',
          zIndex: 22,
          colorSlots: ['EYE_PRIMARY', 'EYE_SECONDARY', 'EYE_WHITE'],
        ),
      );
      registry.register(
        AvatarPart(
          id: 'eyes_02',
          category: PartCategory.eyes,
          assetPath: 'packages/avatar_maker/lib/assets/eyes/eyes_02.svg',
          zIndex: 22,
          colorSlots: ['EYE_PRIMARY', 'EYE_SECONDARY', 'EYE_WHITE'],
        ),
      );

      // Register eyebrows parts
      registry.register(
        AvatarPart(
          id: 'eyebrows_01',
          category: PartCategory.eyebrows,
          assetPath:
              'packages/avatar_maker/lib/assets/eyebrows/eyebrows_01.svg',
          zIndex: 24,
          colorSlots: ['EYEBROW'],
        ),
      );
      registry.register(
        AvatarPart(
          id: 'eyebrows_02',
          category: PartCategory.eyebrows,
          assetPath:
              'packages/avatar_maker/lib/assets/eyebrows/eyebrows_02.svg',
          zIndex: 24,
          colorSlots: ['EYEBROW'],
        ),
      );

      // Register nose parts
      registry.register(
        AvatarPart(
          id: 'nose_01',
          category: PartCategory.nose,
          assetPath: 'packages/avatar_maker/lib/assets/nose/nose_01.svg',
          zIndex: 20,
          colorSlots: ['SKIN', 'SKIN_SHADOW'],
        ),
      );
      registry.register(
        AvatarPart(
          id: 'nose_02',
          category: PartCategory.nose,
          assetPath: 'packages/avatar_maker/lib/assets/nose/nose_02.svg',
          zIndex: 20,
          colorSlots: ['SKIN', 'SKIN_SHADOW'],
        ),
      );

      // Register mouth parts
      registry.register(
        AvatarPart(
          id: 'mouth_01',
          category: PartCategory.mouth,
          assetPath: 'packages/avatar_maker/lib/assets/mouth/mouth_01.svg',
          zIndex: 21,
          colorSlots: ['MOUTH', 'MOUTH_SECONDARY'],
        ),
      );
      registry.register(
        AvatarPart(
          id: 'mouth_02',
          category: PartCategory.mouth,
          assetPath: 'packages/avatar_maker/lib/assets/mouth/mouth_02.svg',
          zIndex: 21,
          colorSlots: ['MOUTH', 'MOUTH_SECONDARY'],
        ),
      );

      // Register hair parts
      registry.register(
        AvatarPart(
          id: 'hair_01',
          category: PartCategory.hair,
          assetPath: 'packages/avatar_maker/lib/assets/hair/hair_01.svg',
          zIndex: 45,
          colorSlots: ['HAIR_PRIMARY', 'HAIR_SECONDARY'],
        ),
      );
      registry.register(
        AvatarPart(
          id: 'hair_02',
          category: PartCategory.hair,
          assetPath: 'packages/avatar_maker/lib/assets/hair/hair_02.svg',
          zIndex: 45,
          colorSlots: ['HAIR_PRIMARY', 'HAIR_SECONDARY'],
        ),
      );
      registry.register(
        AvatarPart(
          id: 'hair_03',
          category: PartCategory.hair,
          assetPath: 'packages/avatar_maker/lib/assets/hair/hair_03.svg',
          zIndex: 45,
          colorSlots: ['HAIR_PRIMARY', 'HAIR_SECONDARY'],
        ),
      );

      // Register beard parts
      registry.register(
        AvatarPart(
          id: 'beard_01',
          category: PartCategory.beard,
          assetPath: 'packages/avatar_maker/lib/assets/beard/beard_01.svg',
          zIndex: 30,
          colorSlots: ['BEARD'],
        ),
      );
      registry.register(
        AvatarPart(
          id: 'beard_02',
          category: PartCategory.beard,
          assetPath: 'packages/avatar_maker/lib/assets/beard/beard_02.svg',
          zIndex: 30,
          colorSlots: ['BEARD'],
        ),
      );

      // Register accessories (glasses)
      registry.register(
        AvatarPart(
          id: 'glasses_01',
          category: PartCategory.accessories,
          assetPath:
              'packages/avatar_maker/lib/assets/accessories/glasses_01.svg',
          zIndex: 50,
          colorSlots: ['ACCESSORY_PRIMARY', 'ACCESSORY_SECONDARY'],
        ),
      );
      registry.register(
        AvatarPart(
          id: 'glasses_02',
          category: PartCategory.accessories,
          assetPath:
              'packages/avatar_maker/lib/assets/accessories/glasses_02.svg',
          zIndex: 50,
          colorSlots: ['ACCESSORY_PRIMARY', 'ACCESSORY_SECONDARY'],
        ),
      );

      // Register clothes (shirts)
      registry.register(
        AvatarPart(
          id: 'shirt_01',
          category: PartCategory.clothes,
          assetPath: 'packages/avatar_maker/lib/assets/clothes/shirt_01.svg',
          zIndex: 5,
          colorSlots: ['CLOTHES_PRIMARY', 'CLOTHES_SECONDARY'],
        ),
      );
      registry.register(
        AvatarPart(
          id: 'shirt_02',
          category: PartCategory.clothes,
          assetPath: 'packages/avatar_maker/lib/assets/clothes/shirt_02.svg',
          zIndex: 5,
          colorSlots: ['CLOTHES_PRIMARY', 'CLOTHES_SECONDARY'],
        ),
      );

      // Create shared composer for caching
      final composer = AvatarComposer(registry: registry);

      // Set some default selections
      var config = _config;
      for (final category in registry.availableCategories) {
        final parts = registry.getPartsForCategory(category);
        if (parts.isNotEmpty) {
          config = config.withPart(category, parts.first.id);
        }
      }

      setState(() {
        _registry = registry;
        _composer = composer;
        _config = config;
        _loading = false;
        _preloading = true;
      });

      // Preload all SVGs in the background for smooth switching
      await composer.preloadAll();

      if (mounted) {
        setState(() {
          _preloading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  // Update config without triggering full rebuild
  void _updateConfig(AvatarConfig newConfig) {
    setState(() {
      _config = newConfig;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Avatar Maker'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          if (_preloading)
            const Padding(
              padding: EdgeInsets.all(12),
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.shuffle),
            tooltip: 'Randomize',
            onPressed: _registry != null ? _randomize : null,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Reset',
            onPressed: _registry != null ? _reset : null,
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading avatar parts...'),
          ],
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                'Failed to load avatar parts',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () {
                  setState(() {
                    _loading = true;
                    _error = null;
                  });
                  _initRegistry();
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_registry == null || _registry!.isEmpty) {
      return const Center(child: Text('No avatar parts found'));
    }

    // Use the optimized editor with shared composer
    return AvatarEditor(
      key: const ValueKey('avatar_editor'), // Stable key prevents rebuild
      initialConfig: _config,
      registry: _registry!,
      composer: _composer, // Share the composer for caching
      previewSize: 220,
      thumbnailSize: 72,
      previewBackgroundColor: Theme.of(
        context,
      ).colorScheme.surfaceContainerHigh,
      onChanged: _updateConfig,
      onSave: (config) {
        _showSaveDialog(config);
      },
    );
  }

  void _randomize() {
    if (_registry == null) return;

    var config = AvatarConfig.defaults();

    // Randomize colors
    final skinTones = [
      const Color(0xFFFFDBAC),
      const Color(0xFFE8C097),
      const Color(0xFFD4A574),
      const Color(0xFFC68642),
      const Color(0xFF8D5524),
    ];
    final hairColors = [
      const Color(0xFF090806),
      const Color(0xFF2C1810),
      const Color(0xFF6B4423),
      const Color(0xFFB87333),
      const Color(0xFFE6BE8A),
    ];
    final eyeColors = [
      const Color(0xFF634E34),
      const Color(0xFF3D671D),
      const Color(0xFF2E536F),
      const Color(0xFF1C1C1C),
    ];

    skinTones.shuffle();
    hairColors.shuffle();
    eyeColors.shuffle();

    config = config
        .withColor('SKIN', skinTones.first)
        .withColor('SKIN_SHADOW', _darken(skinTones.first, 0.15))
        .withColor('HAIR_PRIMARY', hairColors.first)
        .withColor('HAIR_SECONDARY', _darken(hairColors.first, 0.2))
        .withColor('EYEBROW', hairColors.first)
        .withColor('BEARD', hairColors.first)
        .withColor('EYE_PRIMARY', eyeColors.first);

    // Randomize parts
    for (final category in _registry!.availableCategories) {
      final parts = _registry!.getPartsForCategory(category);
      if (parts.isEmpty) continue;

      // 20% chance of no selection for optional parts
      if (category != PartCategory.face &&
          category != PartCategory.eyes &&
          DateTime.now().millisecond % 5 == 0) {
        continue;
      }

      final shuffledParts = parts.toList()..shuffle();
      config = config.withPart(category, shuffledParts.first.id);
    }

    _updateConfig(config);
  }

  Color _darken(Color color, double amount) {
    final hsl = HSLColor.fromColor(color);
    return hsl
        .withLightness((hsl.lightness - amount).clamp(0.0, 1.0))
        .toColor();
  }

  void _reset() {
    var config = AvatarConfig.defaults();

    // Select first part of each category
    for (final category in _registry!.availableCategories) {
      final parts = _registry!.getPartsForCategory(category);
      if (parts.isNotEmpty) {
        config = config.withPart(category, parts.first.id);
      }
    }

    _updateConfig(config);
  }

  void _showSaveDialog(AvatarConfig config) {
    final json = config.toJson();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Avatar Saved'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Configuration JSON:'),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SelectableText(
                  json.toString(),
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
