import 'package:material_ui/material_ui.dart';

import '../../models/look.dart';
import 'look_portrait.dart';

/// The face wearing a look in a circle, with a thin ring around it.
class LookAvatar extends StatelessWidget {
  const LookAvatar({
    super.key,
    required this.look,
    this.size = 48,
    this.ring = Colors.white,
  });

  final Look look;
  final double size;
  final Color ring;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(shape: BoxShape.circle, color: ring),
      child: ClipOval(
        child: LookPortrait(look: look, viewport: LookPortrait.faceViewport),
      ),
    );
  }
}
