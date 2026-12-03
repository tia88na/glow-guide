import 'package:flutter/services.dart';

import 'glow_colors.dart';

/// Dark status and navigation bar icons, for screens on the light
/// background or under a light picture.
const glowLightSystemBars = SystemUiOverlayStyle(
  statusBarColor: Color(0x00000000),
  statusBarIconBrightness: Brightness.dark,
  statusBarBrightness: Brightness.light,
  systemNavigationBarColor: GlowColors.background,
  systemNavigationBarIconBrightness: Brightness.dark,
);
