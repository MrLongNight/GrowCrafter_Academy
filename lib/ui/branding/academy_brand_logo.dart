import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// Displays the official GrowCrafter Academy full logo from its source SVG.
class AcademyBrandLogo extends StatelessWidget {
  const AcademyBrandLogo({required this.size, super.key});

  final double size;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    key: const Key('academy-brand-logo'),
    'game_assets/logo/growcrafter_logo2_full.svg',
    width: size,
    height: size,
    fit: BoxFit.contain,
    semanticsLabel: 'GrowCrafter Academy Logo',
  );
}
