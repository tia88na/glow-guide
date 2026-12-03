import 'package:material_ui/material_ui.dart';

import '../theme/glow_colors.dart';

/// A product's colour as a round dot with a hairline edge, so a light
/// colour still shows on white. A product without a colour of its own, such
/// as a clear balm, gets a grey dot crossed by a thin line.
class ProductSwatch extends StatelessWidget {
  const ProductSwatch({super.key, required this.argb, this.size = 36});

  /// The product's `swatchColor`.
  final int? argb;

  final double size;

  /// The dot of a product without a colour of its own.
  static const noColour = Color(0xFFE6E0DC);

  @override
  Widget build(BuildContext context) {
    final argb = this.argb;
    final dot = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: argb == null ? noColour : Color(argb),
        border: Border.all(color: const Color(0x14261D1A)),
      ),
    );
    if (argb != null) return dot;
    return CustomPaint(foregroundPainter: const _SlashPainter(), child: dot);
  }
}

/// A line across the dot, from its upper right to its lower left.
class _SlashPainter extends CustomPainter {
  const _SlashPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final inset = size.shortestSide * 0.25;
    canvas.drawLine(
      Offset(size.width - inset, inset),
      Offset(inset, size.height - inset),
      Paint()
        ..color = GlowColors.inkMuted
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_SlashPainter oldDelegate) => false;
}
