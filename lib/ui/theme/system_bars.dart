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

/// Light status bar icons over a camera picture, with the light navigation
/// bar of the sheet under it: the face scan.
const glowCameraSystemBars = SystemUiOverlayStyle(
  statusBarColor: Color(0x00000000),
  statusBarIconBrightness: Brightness.light,
  statusBarBrightness: Brightness.dark,
  systemNavigationBarColor: GlowColors.background,
  systemNavigationBarIconBrightness: Brightness.dark,
);
