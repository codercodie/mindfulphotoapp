import 'package:flutter/material.dart';

class TextMomentBackground {
  final String id;
  final String name;
  final List<Color> colors;
  final Color textColor;

  const TextMomentBackground({
    required this.id,
    required this.name,
    required this.colors,
    required this.textColor,
  });

  bool get isGradient => colors.length > 1;
}

class TextMomentFont {
  final String id;
  final String name;

  const TextMomentFont({required this.id, required this.name});
}

const textMomentBackgrounds = [
  TextMomentBackground(
    id: 'cozy_cream',
    name: 'cozy cream',
    colors: [Color(0xFFFFF2DF), Color(0xFFF7D7C4)],
    textColor: Color(0xFF4A3833),
  ),
  TextMomentBackground(
    id: 'lavender_dusk',
    name: 'lavender dusk',
    colors: [Color(0xFFDDD5F3), Color(0xFFAFA7D9)],
    textColor: Color(0xFF332E4F),
  ),
  TextMomentBackground(
    id: 'soft_moss',
    name: 'soft moss',
    colors: [Color(0xFFDDE8D5), Color(0xFFAFC5A5)],
    textColor: Color(0xFF2D402E),
  ),
  TextMomentBackground(
    id: 'sunset_peach',
    name: 'sunset peach',
    colors: [Color(0xFFFFD3BF), Color(0xFFE9A7B5)],
    textColor: Color(0xFF50323B),
  ),
  TextMomentBackground(
    id: 'moonlight',
    name: 'moonlight',
    colors: [Color(0xFF2D3150), Color(0xFF555A84)],
    textColor: Color(0xFFF4F0FF),
  ),
  TextMomentBackground(
    id: 'sea_glass',
    name: 'sea glass',
    colors: [Color(0xFFD5ECE8), Color(0xFF9FCBC8)],
    textColor: Color(0xFF234441),
  ),
  TextMomentBackground(
    id: 'candy_blush',
    name: 'candy blush',
    colors: [Color(0xFFFFE3EF), Color(0xFFF5BFD5)],
    textColor: Color(0xFF5A3446),
  ),
  TextMomentBackground(
    id: 'starfall',
    name: 'starfall',
    colors: [Color(0xFF252442), Color(0xFF665A91), Color(0xFFA889B7)],
    textColor: Color(0xFFFFF2C9),
  ),
];

const textMomentFonts = [
  TextMomentFont(id: 'quicksand', name: 'quicksand'),
  TextMomentFont(id: 'nunito', name: 'nunito'),
  TextMomentFont(id: 'comfortaa', name: 'comfortaa'),
  TextMomentFont(id: 'patrick_hand', name: 'handwritten'),
];

const textMomentStickers = [
  '🐦',
  '🪟',
  '✨',
  '🌙',
  '☁️',
  '🌿',
  '☕',
  '💛',
  '📚',
  '🌸',
  '⭐',
  '🐈',
  '🦋',
  '🌈',
  '🍂',
  '❄️',
];
