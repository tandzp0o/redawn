import 'dart:io';
import 'package:material_ui/material_ui.dart';

class PetCharacterView extends StatelessWidget {
  const PetCharacterView({
    super.key,
    required this.imagePath,
    this.isCustomFile = false,
    this.size = 96,
    this.opacity = 1.0,
    this.isSpeaking = false,
  });

  final String imagePath;
  final bool isCustomFile;
  final double size;
  final double opacity;
  final bool isSpeaking;

  @override
  Widget build(BuildContext context) {
    Widget img;
    if (isCustomFile && imagePath.isNotEmpty) {
      img = ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.24),
        child: Image.file(
          File(imagePath),
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => Image.asset(
            'assets/pets/gentle_female/idle.png',
            width: size,
            height: size,
            fit: BoxFit.contain,
          ),
        ),
      );
    } else {
      img = Image.asset(
        imagePath,
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => Image.asset(
          'assets/pets/gentle_female/idle.png',
          width: size,
          height: size,
          fit: BoxFit.contain,
        ),
      );
    }

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 220),
      opacity: opacity.clamp(0.35, 1.0),
      child: AnimatedScale(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutBack,
        scale: isSpeaking ? 1.05 : 1.0,
        child: img,
      ),
    );
  }
}
