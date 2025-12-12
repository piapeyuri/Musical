import 'package:flutter/material.dart';

/// Global gradient presets used across the whole app.
const List<List<Color>> appGradients = [
  [Color(0xFF00D2FF), Color(0xFF928DAB)], // blue-grey
  [Color(0xFF16BFFD), Color(0xFFCB3066)], // cyan-pink
  [Color(0xFF74EBD5), Color(0xFF9FACE6)], // mint-lavender
  [Color(0xFFFF9A9E), Color(0xFFFAD0C4)], // soft pink
];

/// Helper to fetch gradient by index safely
List<Color> getGradient(int index) {
  return appGradients[index % appGradients.length];
}
