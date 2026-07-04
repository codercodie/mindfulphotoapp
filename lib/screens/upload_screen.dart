import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../config/app_config.dart';
import '../content/text_glimmer_options.dart';
import '../models/post.dart';
import '../models/reaction.dart';
import '../state/post_store.dart';
import '../state/profile_store.dart';
import '../theme/app_design.dart';
import '../theme/text_styles.dart';
import '../widgets/text_glimmer_editor.dart';

enum UploadMode { photo, text }

class UploadScreen extends ConsumerStatefulWidget {
  final VoidCallback? onGlimmerSaved;

  const UploadScreen({super.key, this.onGlimmerSaved});

  @override
  ConsumerState<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends ConsumerState<UploadScreen> {
  static const int captionLimit = 220;

  final ImagePicker _picker = ImagePicker();
  final TextEditingController _captionController = TextEditingController();
  final TextEditingController _textGlimmerController = TextEditingController();
  final GlobalKey _textCanvasKey = GlobalKey();

  UploadMode _mode = UploadMode.photo;
  XFile? _selectedImage;

  TextGlimmerBackground _selectedBackground = textGlimmerBackgrounds.first;
  TextGlimmerFont _selectedFont = textGlimmerFonts.first;
  double _fontSize = 30;
  TextAlign _textAlign = TextAlign.center;
  final List<String> _selectedStickers = [];

  @override
  void initState() {
    super.initState();
    _textGlimmerController.addListener(_refreshTextPreview);
  }

  void _refreshTextPreview() {
    if (mounted) {
      setState(() {});
    }
  }

  String _formatFriendlyDate(DateTime date) {
    const weekdays = [
      'monday',
      'tuesday',
      'wednesday',
      'thursday',
      'friday',
      'saturday',
      'sunday',
    ];

    const months = [
      'january',
      'february',
      'march',
      'april',
      'may',
      'june',
      'july',
      'august',
      'september',
      'october',
      'november',
      'december',
    ];

    return '${weekdays[date.weekday - 1]} '
        '${date.day} '
        '${months[date.month - 1]} '
        '${date.year}';
  }

  Future<void> _pickImage(ImageSource source) async {
    final image = await _picker.pickImage(
      source: source,
      imageQuality: 95,
      maxWidth: 2000,
    );

    if (image == null || !mounted) {
      return;
    }

    final croppedImage = await ImageCropper().cropImage(
      sourcePath: image.path,
      aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
      maxWidth: 1600,
      maxHeight: 1600,
      compressQuality: 90,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'crop your glimmer',
          initAspectRatio: CropAspectRatioPreset.square,
          lockAspectRatio: true,
          aspectRatioPresets: [CropAspectRatioPreset.square],
        ),
        IOSUiSettings(
          title: 'crop your glimmer',
          aspectRatioLockEnabled: true,
          resetAspectRatioEnabled: false,
          aspectRatioPickerButtonHidden: true,
          aspectRatioPresets: [CropAspectRatioPreset.square],
        ),
      ],
    );

    if (croppedImage == null || !mounted) {
      return;
    }

    setState(() {
      _selectedImage = XFile(croppedImage.path);
    });
  }

  Future<void> _showImageSourcePicker() async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      builder: (sheetContext) {
        final text = Theme.of(sheetContext).textTheme;

        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenHorizontal,
              AppSpacing.xs,
              AppSpacing.screenHorizontal,
              AppSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('add a photo', style: text.sectionTitle),
                const SizedBox(height: AppSpacing.sm),
                ListTile(
                  leading: const Icon(Icons.photo_camera_outlined),
                  title: const Text('take a photo'),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _pickImage(ImageSource.camera);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library_outlined),
                  title: const Text('choose from gallery'),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _pickImage(ImageSource.gallery);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<File?> _copyPhotoToPostDirectory(
    XFile selectedImage,
    String postId,
  ) async {
    final appDirectory = await getApplicationDocumentsDirectory();
    final postsDirectory = Directory(path.join(appDirectory.path, 'posts'));

    await postsDirectory.create(recursive: true);

    final originalExtension = path.extension(selectedImage.path);
    final extension = originalExtension.isEmpty ? '.jpg' : originalExtension;

    return File(
      selectedImage.path,
    ).copy(path.join(postsDirectory.path, '$postId$extension'));
  }

  Future<File?> _renderTextGlimmerToFile(String postId) async {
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

    final file = File(path.join(postsDirectory.path, '$postId.png'));

    await file.writeAsBytes(byteData.buffer.asUint8List(), flush: true);

    return file;
  }

  Future<void> _savePost({
    required File imageFile,
    required String postId,
    required String caption,
  }) async {
    final prompt = defaultPack.prompts.first;
    final currentUser = ref.read(profileStoreProvider);

    final post = Post(
      id: postId,
      authorId: currentUser.id,
      prompt: prompt.text,
      caption: caption,
      imagePath: imageFile.path,
      createdAt: DateTime.now(),
      reactions: const <Reaction, int>{},
    );

    ref.read(postStoreProvider.notifier).addPost(post);

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('glimmer saved')));

    widget.onGlimmerSaved?.call();
  }

  Future<void> _confirmPhotoGlimmer() async {
    final selectedImage = _selectedImage;

    if (selectedImage == null) {
      return;
    }

    final caption = _captionController.text.trim();

    if (caption.length > captionLimit) {
      _showMessage('caption cannot exceed $captionLimit characters.');
      return;
    }

    try {
      final postId = 'post_${DateTime.now().microsecondsSinceEpoch}';
      final savedImage = await _copyPhotoToPostDirectory(selectedImage, postId);

      if (savedImage == null) {
        throw StateError('the photo could not be copied');
      }

      await _savePost(imageFile: savedImage, postId: postId, caption: caption);

      if (!mounted) {
        return;
      }

      setState(() {
        _selectedImage = null;
        _captionController.clear();
      });
    } catch (error) {
      _showMessage('could not save glimmer: $error');
    }
  }

  Future<void> _confirmTextGlimmer() async {
    final glimmerText = _textGlimmerController.text.trim();

    if (glimmerText.isEmpty) {
      _showMessage('add a few words to your glimmer first.');
      return;
    }

    try {
      final postId = 'post_${DateTime.now().microsecondsSinceEpoch}';
      final renderedFile = await _renderTextGlimmerToFile(postId);

      if (renderedFile == null) {
        throw StateError('the text glimmer could not be rendered');
      }

      await _savePost(imageFile: renderedFile, postId: postId, caption: '');

      if (!mounted) {
        return;
      }

      setState(() {
        _textGlimmerController.clear();
        _selectedBackground = textGlimmerBackgrounds.first;
        _selectedFont = textGlimmerFonts.first;
        _fontSize = 30;
        _textAlign = TextAlign.center;
        _selectedStickers.clear();
      });
    } catch (error) {
      _showMessage('could not save glimmer: $error');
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
  void dispose() {
    _captionController.dispose();
    _textGlimmerController
      ..removeListener(_refreshTextPreview)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final prompt = defaultPack.prompts.first;
    final hasSelectedImage = _selectedImage != null;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: AppSpacing.screenBottom + 10),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenHorizontal,
                  AppSpacing.md,
                  AppSpacing.screenHorizontal,
                  AppSpacing.xs,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _formatFriendlyDate(DateTime.now()),
                    style: text.sectionTitle,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenHorizontal,
                ),
                child: SegmentedButton<UploadMode>(
                  segments: const [
                    ButtonSegment(
                      value: UploadMode.photo,
                      icon: Icon(Icons.photo_outlined),
                      label: Text('photo'),
                    ),
                    ButtonSegment(
                      value: UploadMode.text,
                      icon: Icon(Icons.edit_outlined),
                      label: Text('text'),
                    ),
                  ],
                  selected: {_mode},
                  onSelectionChanged: (selection) {
                    setState(() {
                      _mode = selection.first;
                    });
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              if (_mode == UploadMode.photo)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenHorizontal,
                  ),
                  child: hasSelectedImage
                      ? _SelectedPhotoPreview(imagePath: _selectedImage!.path)
                      : _UploadIllustration(colors: colors),
                )
              else
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenHorizontal,
                  ),
                  child: RepaintBoundary(
                    key: _textCanvasKey,
                    child: TextGlimmerCanvas(
                      text: _textGlimmerController.text,
                      background: _selectedBackground,
                      font: _selectedFont,
                      fontSize: _fontSize,
                      textAlign: _textAlign,
                      stickers: _selectedStickers,
                    ),
                  ),
                ),
              const SizedBox(height: AppSpacing.md),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenHorizontal,
                ),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: AppRadius.large,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        _mode == UploadMode.photo
                            ? hasSelectedImage
                                  ? 'your glimmer'
                                  : 'capture today’s glimmer'
                            : 'write today’s glimmer',
                        textAlign: TextAlign.center,
                        style: text.screenTitle,
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: colors.primary.withValues(alpha: 0.08),
                          borderRadius: AppRadius.medium,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'today’s prompt',
                              style: text.label.copyWith(color: colors.primary),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(prompt.text, style: text.promptText),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      if (_mode == UploadMode.photo)
                        if (!hasSelectedImage) ...[
                          ElevatedButton.icon(
                            onPressed: _showImageSourcePicker,
                            icon: const Icon(
                              Icons.add_photo_alternate_outlined,
                            ),
                            label: const Text('add a photo'),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'take a photo or choose one from your gallery',
                            textAlign: TextAlign.center,
                            style: text.meta.copyWith(
                              color: colors.onSurface.withValues(alpha: 0.68),
                            ),
                          ),
                        ] else ...[
                          Text('add a caption', style: text.cardTitle),
                          const SizedBox(height: AppSpacing.xs),
                          TextField(
                            controller: _captionController,
                            maxLines: 4,
                            maxLength: captionLimit,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: InputDecoration(
                              hintText: 'write something about your glimmer...',
                              filled: true,
                              fillColor: colors.surfaceContainerHighest
                                  .withValues(alpha: 0.5),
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
                          const SizedBox(height: AppSpacing.md),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _showImageSourcePicker,
                                  icon: const Icon(Icons.swap_horiz),
                                  label: const Text('change'),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: _confirmPhotoGlimmer,
                                  icon: const Icon(Icons.auto_awesome),
                                  label: const Text('share'),
                                ),
                              ),
                            ],
                          ),
                        ]
                      else ...[
                        TextGlimmerControls(
                          textController: _textGlimmerController,
                          selectedBackground: _selectedBackground,
                          selectedFont: _selectedFont,
                          fontSize: _fontSize,
                          textAlign: _textAlign,
                          selectedStickers: _selectedStickers,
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
                        const SizedBox(height: AppSpacing.xl),
                        ElevatedButton.icon(
                          onPressed: _confirmTextGlimmer,
                          icon: const Icon(Icons.auto_awesome),
                          label: const Text('share text glimmer'),
                        ),
                      ],
                    ],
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

class _UploadIllustration extends StatelessWidget {
  final ColorScheme colors;

  const _UploadIllustration({required this.colors});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 280,
      width: double.infinity,
      child: Image.asset(
        'assets/illustrations/upload_glimmer.png',
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: 0.08),
              borderRadius: AppRadius.large,
            ),
            child: Icon(
              Icons.photo_outlined,
              size: 90,
              color: colors.primary.withValues(alpha: 0.65),
            ),
          );
        },
      ),
    );
  }
}

class _SelectedPhotoPreview extends StatelessWidget {
  final String imagePath;

  const _SelectedPhotoPreview({required this.imagePath});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: AppRadius.large,
      child: AspectRatio(
        aspectRatio: 1,
        child: Image.file(
          File(imagePath),
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return const Center(
              child: Icon(Icons.broken_image_outlined, size: 52),
            );
          },
        ),
      ),
    );
  }
}
