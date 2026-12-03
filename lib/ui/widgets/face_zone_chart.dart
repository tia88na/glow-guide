import 'package:material_ui/material_ui.dart';

import '../../models/look.dart';
import 'mannequin_face.dart';

/// [MannequinFace] with a step's zones marked on it, their tint breathing
/// slowly so the eye finds them. Still when the phone asks for less motion.
class FaceZoneChart extends StatefulWidget {
  const FaceZoneChart({
    super.key,
    required this.zones,
    this.style = FaceZoneStyle.chart,
    this.viewport = MannequinFace.defaultViewport,
    this.backdropColor,
    this.semanticLabel,
  });

  final List<ZoneId> zones;
  final FaceZoneStyle style;
  final Rect viewport;
  final Color? backdropColor;
  final String? semanticLabel;

  @override
  State<FaceZoneChart> createState() => _FaceZoneChartState();
}

class _FaceZoneChartState extends State<FaceZoneChart>
    with SingleTickerProviderStateMixin {
  /// One way of the breath; it runs there and back.
  static const _breath = Duration(milliseconds: 1300);

  late final _pulse = AnimationController(vsync: this, duration: _breath);
  late final _eased = CurvedAnimation(parent: _pulse, curve: Curves.easeInOut);
  bool _still = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context);
    if (_still) {
      _pulse.stop();
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _eased.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MannequinFace(
      viewport: widget.viewport,
      backdropColor: widget.backdropColor,
      zones: widget.zones,
      zoneStyle: widget.style,
      zonePulse: _still || widget.zones.isEmpty ? null : _eased,
      semanticLabel: widget.semanticLabel,
    );
  }
}
