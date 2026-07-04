import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../content/text_glimmer_options.dart';
import '../theme/app_design.dart';
import '../theme/text_styles.dart';

enum TextEditorSection { background, font, size, alignment, stickers }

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
  final TextEditorSection selectedSection;
  final ValueChanged<TextEditorSection> onSectionChanged;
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
    required this.selectedSection,
    required this.onSectionChanged,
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
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: colors.surfaceContainerHighest.withValues(alpha: 0.45),
            borderRadius: AppRadius.medium,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: textController,
                maxLines: 4,
                maxLength: 60,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  filled: true,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        SizedBox(
          height: 58,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _SectionButton(
                icon: Icons.palette_outlined,
                tooltip: 'background',
                selected: selectedSection == TextEditorSection.background,
                onTap: () => onSectionChanged(TextEditorSection.background),
              ),
              _SectionButton(
                icon: Icons.text_fields,
                tooltip: 'font',
                selected: selectedSection == TextEditorSection.font,
                onTap: () => onSectionChanged(TextEditorSection.font),
              ),
              _SectionButton(
                icon: Icons.format_size,
                tooltip: 'text size',
                selected: selectedSection == TextEditorSection.size,
                onTap: () => onSectionChanged(TextEditorSection.size),
              ),
              _SectionButton(
                icon: Icons.format_align_center,
                tooltip: 'alignment',
                selected: selectedSection == TextEditorSection.alignment,
                onTap: () => onSectionChanged(TextEditorSection.alignment),
              ),
              _SectionButton(
                icon: Icons.emoji_emotions_outlined,
                tooltip: 'stickers',
                selected: selectedSection == TextEditorSection.stickers,
                onTap: () => onSectionChanged(TextEditorSection.stickers),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: _sectionBody(context, text, colors),
        ),
      ],
    );
  }

  Widget _sectionBody(
    BuildContext context,
    TextTheme text,
    ColorScheme colors,
  ) {
    switch (selectedSection) {
      case TextEditorSection.background:
        return SizedBox(
          key: const ValueKey('background'),
          height: 66,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: textGlimmerBackgrounds.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (context, index) {
              final option = textGlimmerBackgrounds[index];
              final isSelected = option.id == selectedBackground.id;

              return InkWell(
                onTap: () => onBackgroundChanged(option),
                borderRadius: AppRadius.medium,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 66,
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
              );
            },
          ),
        );

      case TextEditorSection.font:
        return SizedBox(
          key: const ValueKey('font'),
          height: 48,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: textGlimmerFonts.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.xs),
            itemBuilder: (context, index) {
              final option = textGlimmerFonts[index];
              return ChoiceChip(
                label: Text(option.name),
                selected: option.id == selectedFont.id,
                onSelected: (_) => onFontChanged(option),
              );
            },
          ),
        );

      case TextEditorSection.size:
        return Row(
          key: const ValueKey('size'),
          children: [
            const Icon(Icons.text_decrease),
            Expanded(
              child: Slider(
                min: 20,
                max: 42,
                divisions: 11,
                value: fontSize,
                label: fontSize.round().toString(),
                onChanged: onFontSizeChanged,
              ),
            ),
            const Icon(Icons.text_increase),
            const SizedBox(width: AppSpacing.xs),
            Text(
              fontSize.round().toString(),
              style: text.label.copyWith(color: colors.primary),
            ),
          ],
        );

      case TextEditorSection.alignment:
        return Center(
          key: const ValueKey('alignment'),
          child: SegmentedButton<TextAlign>(
            showSelectedIcon: true,
            segments: const [
              ButtonSegment(
                value: TextAlign.left,
                icon: Icon(Icons.format_align_left),
              ),
              ButtonSegment(
                value: TextAlign.center,
                icon: Icon(Icons.format_align_center),
              ),
              ButtonSegment(
                value: TextAlign.right,
                icon: Icon(Icons.format_align_right),
              ),
            ],
            selected: {textAlign},
            onSelectionChanged: (selection) {
              onTextAlignChanged(selection.first);
            },
          ),
        );

      case TextEditorSection.stickers:
        return SizedBox(
          key: const ValueKey('stickers'),
          height: 48,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: textGlimmerStickers.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.xs),
            itemBuilder: (context, index) {
              final sticker = textGlimmerStickers[index];
              final selected = selectedStickers.contains(sticker);

              return FilterChip(
                showCheckmark: false,
                selected: selected,
                avatar: Text(sticker),
                label: const SizedBox.shrink(),
                onSelected: (_) => onStickerToggled(sticker),
              );
            },
          ),
        );
    }
  }
}

class _SectionButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final bool selected;
  final VoidCallback onTap;

  const _SectionButton({
    required this.icon,
    required this.tooltip,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.xs),
      child: Tooltip(
        message: tooltip,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.medium,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 58,
            decoration: BoxDecoration(
              color: selected
                  ? colors.primary.withValues(alpha: 0.16)
                  : colors.surface,
              borderRadius: AppRadius.medium,
              border: Border.all(
                color: selected
                    ? colors.primary
                    : colors.onSurface.withValues(alpha: 0.14),
              ),
            ),
            child: Icon(
              icon,
              color: selected ? colors.primary : colors.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}
