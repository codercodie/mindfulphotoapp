import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../content/text_glimmer_options.dart';
import '../theme/app_design.dart';
import '../theme/text_styles.dart';

class TextGlimmerCanvas extends StatelessWidget {
  final String text;
  final TextGlimmerBackground background;
  final TextGlimmerFont font;
  final double fontSize;
  final TextAlign textAlign;
  final List<String> stickers;

  const TextGlimmerCanvas({
    super.key,
    required this.text,
    required this.background,
    required this.font,
    required this.fontSize,
    required this.textAlign,
    required this.stickers,
  });

  TextStyle _fontStyle() {
    final base = TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w600,
      height: 1.25,
      color: background.textColor,
    );

    switch (font.id) {
      case 'nunito':
        return GoogleFonts.nunito(textStyle: base);
      case 'comfortaa':
        return GoogleFonts.comfortaa(textStyle: base);
      case 'patrick_hand':
        return GoogleFonts.patrickHand(textStyle: base);
      case 'quicksand':
      default:
        return GoogleFonts.quicksand(textStyle: base);
    }
  }

  Alignment _textAlignment() {
    switch (textAlign) {
      case TextAlign.left:
        return Alignment.centerLeft;
      case TextAlign.right:
        return Alignment.centerRight;
      case TextAlign.center:
      default:
        return Alignment.center;
    }
  }

  @override
  Widget build(BuildContext context) {
    final displayText = text.trim().isEmpty
        ? 'your little moment goes here...'
        : text.trim();

    return AspectRatio(
      aspectRatio: 1,
      child: ClipRRect(
        borderRadius: AppRadius.large,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: background.colors.first,
            gradient: background.isGradient
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: background.colors,
                  )
                : null,
          ),
          child: Stack(
            children: [
              if (stickers.isNotEmpty)
                Positioned(left: 18, top: 18, child: _Sticker(stickers[0])),
              if (stickers.length > 1)
                Positioned(right: 18, top: 18, child: _Sticker(stickers[1])),
              if (stickers.length > 2)
                Positioned(left: 18, bottom: 18, child: _Sticker(stickers[2])),
              if (stickers.length > 3)
                Positioned(right: 18, bottom: 18, child: _Sticker(stickers[3])),
              Padding(
                padding: const EdgeInsets.all(44),
                child: Align(
                  alignment: _textAlignment(),
                  child: Text(
                    displayText,
                    textAlign: textAlign,
                    maxLines: 8,
                    overflow: TextOverflow.ellipsis,
                    style: _fontStyle(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Sticker extends StatelessWidget {
  final String value;

  const _Sticker(this.value);

  @override
  Widget build(BuildContext context) {
    return Text(value, style: const TextStyle(fontSize: 34, height: 1));
  }
}

class TextGlimmerControls extends StatelessWidget {
  final TextEditingController textController;
  final TextGlimmerBackground selectedBackground;
  final TextGlimmerFont selectedFont;
  final double fontSize;
  final TextAlign textAlign;
  final List<String> selectedStickers;
  final ValueChanged<TextGlimmerBackground> onBackgroundChanged;
  final ValueChanged<TextGlimmerFont> onFontChanged;
  final ValueChanged<double> onFontSizeChanged;
  final ValueChanged<TextAlign> onTextAlignChanged;
  final ValueChanged<String> onStickerToggled;

  const TextGlimmerControls({
    super.key,
    required this.textController,
    required this.selectedBackground,
    required this.selectedFont,
    required this.fontSize,
    required this.textAlign,
    required this.selectedStickers,
    required this.onBackgroundChanged,
    required this.onFontChanged,
    required this.onFontSizeChanged,
    required this.onTextAlignChanged,
    required this.onStickerToggled,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('your words', style: text.sectionTitle),
        const SizedBox(height: AppSpacing.xs),
        TextField(
          controller: textController,
          maxLines: 4,
          maxLength: 180,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            hintText: 'what made you smile?',
            filled: true,
            fillColor: colors.surfaceContainerHighest.withValues(alpha: 0.5),
            contentPadding: const EdgeInsets.all(AppSpacing.md),
            border: const OutlineInputBorder(
              borderRadius: AppRadius.medium,
              borderSide: BorderSide.none,
            ),
            enabledBorder: const OutlineInputBorder(
              borderRadius: AppRadius.medium,
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text('background', style: text.sectionTitle),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: 64,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: textGlimmerBackgrounds.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (context, index) {
              final option = textGlimmerBackgrounds[index];
              final isSelected = option.id == selectedBackground.id;

              return Semantics(
                label: option.name,
                selected: isSelected,
                button: true,
                child: InkWell(
                  onTap: () {
                    onBackgroundChanged(option);
                  },
                  borderRadius: AppRadius.medium,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 64,
                    decoration: BoxDecoration(
                      gradient: option.isGradient
                          ? LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: option.colors,
                            )
                          : null,
                      color: option.colors.first,
                      borderRadius: AppRadius.medium,
                      border: Border.all(
                        color: isSelected
                            ? colors.primary
                            : colors.onSurface.withValues(alpha: 0.14),
                        width: isSelected ? 3 : 1,
                      ),
                    ),
                    child: isSelected
                        ? Icon(Icons.check, color: option.textColor)
                        : null,
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text('font', style: text.sectionTitle),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: textGlimmerFonts.map((option) {
            return ChoiceChip(
              label: Text(option.name),
              selected: option.id == selectedFont.id,
              onSelected: (_) {
                onFontChanged(option);
              },
            );
          }).toList(),
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            Expanded(child: Text('text size', style: text.sectionTitle)),
            Text(
              fontSize.round().toString(),
              style: text.label.copyWith(color: colors.primary),
            ),
          ],
        ),
        Slider(
          min: 20,
          max: 42,
          divisions: 11,
          value: fontSize,
          label: fontSize.round().toString(),
          onChanged: onFontSizeChanged,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text('alignment', style: text.sectionTitle),
        const SizedBox(height: AppSpacing.sm),
        SegmentedButton<TextAlign>(
          segments: const [
            ButtonSegment(
              value: TextAlign.left,
              icon: Icon(Icons.format_align_left),
              label: Text('left'),
            ),
            ButtonSegment(
              value: TextAlign.center,
              icon: Icon(Icons.format_align_center),
              label: Text('centre'),
            ),
            ButtonSegment(
              value: TextAlign.right,
              icon: Icon(Icons.format_align_right),
              label: Text('right'),
            ),
          ],
          selected: {textAlign},
          onSelectionChanged: (selection) {
            onTextAlignChanged(selection.first);
          },
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            Expanded(child: Text('stickers', style: text.sectionTitle)),
            Text(
              '${selectedStickers.length}/4',
              style: text.label.copyWith(color: colors.primary),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: textGlimmerStickers.map((sticker) {
            final selected = selectedStickers.contains(sticker);

            return FilterChip(
              showCheckmark: false,
              selected: selected,
              avatar: Text(sticker),
              label: const SizedBox.shrink(),
              onSelected: (_) {
                onStickerToggled(sticker);
              },
            );
          }).toList(),
        ),
      ],
    );
  }
}
