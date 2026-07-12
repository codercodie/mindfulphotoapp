import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../content/text_moment_options.dart';
import '../models/post.dart';
import '../state/post_store.dart';
import '../theme/app_design.dart';
import '../theme/text_styles.dart';
import '../widgets/post_image.dart';
import '../widgets/text_moment_editor.dart';

class EditPostScreen extends ConsumerStatefulWidget {
  final String postId;

  const EditPostScreen({super.key, required this.postId});

  @override
  ConsumerState<EditPostScreen> createState() => _EditPostScreenState();
}

class _EditPostScreenState extends ConsumerState<EditPostScreen> {
  static const int captionLimit = 220;

  final TextEditingController _captionController = TextEditingController();
  final TextEditingController _textMomentController = TextEditingController();
  final GlobalKey _textCanvasKey = GlobalKey();

  bool _loadedInitialPost = false;

  TextMomentBackground _selectedBackground = textMomentBackgrounds.first;
  TextMomentFont _selectedFont = textMomentFonts.first;
  double _fontSize = 30;
  TextAlign _textAlign = TextAlign.center;
  final List<String> _selectedStickers = [];
  TextEditorSection _selectedEditorSection = TextEditorSection.background;

  @override
  void dispose() {
    _captionController.dispose();
    _textMomentController.dispose();
    super.dispose();
  }

  void _loadInitialPost(Post post) {
    if (_loadedInitialPost) {
      return;
    }

    _captionController.text = post.caption;

    if (post.isTextMoment) {
      _textMomentController.text = post.textMomentText ?? post.caption;

      _selectedBackground = _backgroundById(post.textMomentBackgroundId);

      _selectedFont = _fontById(post.textMomentFontId);
      _fontSize = post.textMomentFontSize ?? 30;
      _textAlign = _textAlignFromId(post.textMomentAlign);
      _selectedStickers
        ..clear()
        ..addAll(post.textMomentStickers);
    }

    _loadedInitialPost = true;
  }

  Post? _findPost(List<Post> posts) {
    for (final post in posts) {
      if (post.id == widget.postId) {
        return post;
      }
    }

    return null;
  }

  TextMomentBackground _backgroundById(String? id) {
    for (final background in textMomentBackgrounds) {
      if (background.id == id) {
        return background;
      }
    }

    return textMomentBackgrounds.first;
  }

  TextMomentFont _fontById(String? id) {
    for (final font in textMomentFonts) {
      if (font.id == id) {
        return font;
      }
    }

    return textMomentFonts.first;
  }

  TextAlign _textAlignFromId(String? id) {
    switch (id) {
      case 'left':
        return TextAlign.left;
      case 'right':
        return TextAlign.right;
      case 'center':
      default:
        return TextAlign.center;
    }
  }

  String _textAlignToId(TextAlign alignment) {
    switch (alignment) {
      case TextAlign.left:
        return 'left';
      case TextAlign.right:
        return 'right';
      case TextAlign.center:
      default:
        return 'center';
    }
  }

  Future<File?> _renderTextMomentToFile() async {
    await WidgetsBinding.instance.endOfFrame;

    final boundary =
        _textCanvasKey.currentContext?.findRenderObject()
            as RenderRepaintBoundary?;

    if (boundary == null) {
      return null;
    }

    final image = await boundary.toImage(pixelRatio: 3);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);

    if (byteData == null) {
      return null;
    }

    final appDirectory = await getApplicationDocumentsDirectory();
    final postsDirectory = Directory(path.join(appDirectory.path, 'posts'));

    await postsDirectory.create(recursive: true);

    final file = File(
      path.join(
        postsDirectory.path,
        '${widget.postId}_text_edit_${DateTime.now().microsecondsSinceEpoch}.png',
      ),
    );

    await file.writeAsBytes(byteData.buffer.asUint8List(), flush: true);

    return file;
  }

  Future<void> _saveCaption() async {
    final caption = _captionController.text.trim();

    if (caption.length > captionLimit) {
      _showMessage('caption cannot exceed $captionLimit characters.');
      return;
    }

    ref
        .read(postStoreProvider.notifier)
        .updateCaption(postId: widget.postId, caption: caption);

    if (!mounted) {
      return;
    }

    _showMessage('caption updated');
    Navigator.of(context).pop();
  }

  Future<void> _saveTextMoment() async {
    final textValue = _textMomentController.text.trim();

    if (textValue.isEmpty) {
      _showMessage('add a few words to your moment first.');
      return;
    }

    try {
      final renderedFile = await _renderTextMomentToFile();

      if (renderedFile == null) {
        throw StateError('the text moment could not be rendered');
      }

      ref
          .read(postStoreProvider.notifier)
          .updateTextMoment(
            postId: widget.postId,
            imagePath: renderedFile.path,
            text: textValue,
            backgroundId: _selectedBackground.id,
            fontId: _selectedFont.id,
            fontSize: _fontSize,
            textAlign: _textAlignToId(_textAlign),
            stickers: _selectedStickers,
          );

      if (!mounted) {
        return;
      }

      _showMessage('text moment updated');
      Navigator.of(context).pop();
    } catch (error) {
      _showMessage('could not update text moment: $error');
    }
  }

  void _toggleSticker(String sticker) {
    setState(() {
      if (_selectedStickers.contains(sticker)) {
        _selectedStickers.remove(sticker);
        return;
      }

      if (_selectedStickers.length >= 4) {
        _showMessage('you can add up to four stickers.');
        return;
      }

      _selectedStickers.add(sticker);
    });
  }

  void _showMessage(String message) {
    if (!mounted) {
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final posts = ref.watch(postStoreProvider);
    final post = _findPost(posts);

    final text = Theme.of(context).textTheme;

    if (post == null) {
      return Scaffold(
        appBar: AppBar(title: Text('edit moment', style: text.screenTitle)),
        body: Center(child: Text('moment not found', style: text.appBody)),
      );
    }

    _loadInitialPost(post);

    if (post.isTextMoment) {
      return _buildTextMomentEditor(post);
    }

    return _buildCaptionEditor(post);
  }

  Widget _buildCaptionEditor(Post post) {
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text('edit caption', style: text.screenTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          AppSpacing.sm,
          AppSpacing.screenHorizontal,
          AppSpacing.screenBottom,
        ),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 280),
              child: PostImage(imagePath: post.imagePath),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            post.prompt,
            style: text.appBody.copyWith(
              fontWeight: FontWeight.w600,
              height: 1.35,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest.withValues(alpha: 0.35),
              borderRadius: AppRadius.medium,
            ),
            child: TextField(
              controller: _captionController,
              maxLength: captionLimit,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Add a caption...',
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ElevatedButton.icon(
            onPressed: _saveCaption,
            icon: const Icon(Icons.check),
            label: const Text('save caption'),
          ),
        ],
      ),
    );
  }

  Widget _buildTextMomentEditor(Post post) {
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text('edit text moment', style: text.screenTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          AppSpacing.sm,
          AppSpacing.screenHorizontal,
          AppSpacing.screenBottom,
        ),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 260),
              child: RepaintBoundary(
                key: _textCanvasKey,
                child: TextMomentCanvas(
                  text: _textMomentController.text,
                  background: _selectedBackground,
                  font: _selectedFont,
                  fontSize: _fontSize,
                  textAlign: _textAlign,
                  stickers: _selectedStickers,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            post.prompt,
            style: text.appBody.copyWith(
              fontWeight: FontWeight.w600,
              height: 1.35,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest.withValues(alpha: 0.35),
              borderRadius: AppRadius.medium,
            ),
            child: TextField(
              controller: _textMomentController,
              maxLength: 180,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) {
                setState(() {});
              },
              decoration: const InputDecoration(
                hintText: 'Write your moment...',
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextMomentControls(
            textController: _textMomentController,
            selectedBackground: _selectedBackground,
            selectedFont: _selectedFont,
            fontSize: _fontSize,
            textAlign: _textAlign,
            selectedStickers: _selectedStickers,
            selectedSection: _selectedEditorSection,
            onSectionChanged: (value) {
              setState(() {
                _selectedEditorSection = value;
              });
            },
            onBackgroundChanged: (value) {
              setState(() {
                _selectedBackground = value;
              });
            },
            onFontChanged: (value) {
              setState(() {
                _selectedFont = value;
              });
            },
            onFontSizeChanged: (value) {
              setState(() {
                _fontSize = value;
              });
            },
            onTextAlignChanged: (value) {
              setState(() {
                _textAlign = value;
              });
            },
            onStickerToggled: _toggleSticker,
          ),
          const SizedBox(height: AppSpacing.md),
          ElevatedButton.icon(
            onPressed: _saveTextMoment,
            icon: const Icon(Icons.check),
            label: const Text('save text moment'),
          ),
        ],
      ),
    );
  }
}
