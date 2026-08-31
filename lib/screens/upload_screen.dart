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
import '../content/text_moment_options.dart';
import '../models/post.dart';
import '../models/reaction.dart';
import '../state/post_store.dart';
import '../state/profile_store.dart';
import '../theme/app_design.dart';
import '../theme/text_styles.dart';
import '../widgets/text_moment_editor.dart';

class UploadScreen extends ConsumerStatefulWidget {
  final VoidCallback? onMomentSaved;

  const UploadScreen({super.key, this.onMomentSaved});

  @override
  ConsumerState<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends ConsumerState<UploadScreen>
    with SingleTickerProviderStateMixin {
  static const int captionLimit = 220;

  final ImagePicker _picker = ImagePicker();
  final TextEditingController _captionController = TextEditingController();
  final TextEditingController _textMomentController = TextEditingController();
  final GlobalKey _textCanvasKey = GlobalKey();

  late final TabController _tabController;

  XFile? _selectedImage;

  TextMomentBackground _selectedBackground = textMomentBackgrounds.first;
  TextMomentFont _selectedFont = textMomentFonts.first;
  double _fontSize = 30;
  TextAlign _textAlign = TextAlign.center;
  final List<String> _selectedStickers = [];
  TextEditorSection _selectedEditorSection = TextEditorSection.background;

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_handleTabChange);
    _textMomentController.addListener(_refreshTextPreview);
  }

  void _handleTabChange() {
    FocusManager.instance.primaryFocus?.unfocus();
  }

  void _refreshTextPreview() {
    if (mounted) {
      setState(() {});
    }
  }

  String _formatFriendlyDate(DateTime date) {
    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];

    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return '${weekdays[date.weekday - 1]} '
        '${date.day} '
        '${months[date.month - 1]} '
        '${date.year}';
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
          initAspectRatio: CropAspectRatioPreset.square,
          lockAspectRatio: true,
          aspectRatioPresets: [CropAspectRatioPreset.square],
        ),
        IOSUiSettings(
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

    try {
      final temporaryDraftImage = await _copyPickedPhotoToTempDraft(
        File(croppedImage.path),
      );

      if (!mounted) {
        return;
      }

      await _deleteSelectedTemporaryPhoto();

      if (!mounted) {
        return;
      }

      setState(() {
        _selectedImage = XFile(temporaryDraftImage.path);
      });
    } catch (error) {
      _showMessage('Could not prepare photo: $error');
    }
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
                Text('Add a photo', style: text.sectionTitle),
                const SizedBox(height: AppSpacing.sm),
                ListTile(
                  leading: const Icon(Icons.photo_camera_outlined),
                  title: const Text('Take a photo'),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _pickImage(ImageSource.camera);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library_outlined),
                  title: const Text('Choose from gallery'),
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

  Future<File> _copyPickedPhotoToTempDraft(File imageFile) async {
    if (!await imageFile.exists()) {
      throw StateError(
        'There was an error copying the selected photo. Please try again.',
      );
    }

    final tempDirectory = await getTemporaryDirectory();

    final draftsDirectory = Directory(
      path.join(tempDirectory.path, 'draft_uploads'),
    );

    await draftsDirectory.create(recursive: true);

    final originalExtension = path.extension(imageFile.path);
    final extension = originalExtension.isEmpty ? '.jpg' : originalExtension;

    final draftFile = File(
      path.join(
        draftsDirectory.path,
        'draft_${DateTime.now().microsecondsSinceEpoch}$extension',
      ),
    );

    return imageFile.copy(draftFile.path);
  }

  Future<void> _deleteSelectedTemporaryPhoto() async {
    final selectedImage = _selectedImage;

    if (selectedImage == null) {
      return;
    }

    final tempDirectory = await getTemporaryDirectory();
    final tempPath = path.normalize(tempDirectory.path);
    final imagePath = path.normalize(selectedImage.path);

    final isTemporaryImage =
        imagePath == tempPath || path.isWithin(tempPath, imagePath);

    if (!isTemporaryImage) {
      return;
    }

    final file = File(selectedImage.path);

    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<File?> _copyPhotoToPostDirectory(
    XFile selectedImage,
    String postId,
  ) async {
    final sourceFile = File(selectedImage.path);

    if (!await sourceFile.exists()) {
      throw StateError(
        'There was an error copying the selected photo. Please try again.',
      );
    }

    final appDirectory = await getApplicationDocumentsDirectory();
    final postsDirectory = Directory(path.join(appDirectory.path, 'posts'));

    await postsDirectory.create(recursive: true);

    final originalExtension = path.extension(selectedImage.path);
    final extension = originalExtension.isEmpty ? '.jpg' : originalExtension;

    return sourceFile.copy(path.join(postsDirectory.path, '$postId$extension'));
  }

  Future<File?> _renderTextMomentToFile(String postId) async {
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
    PostMomentType momentType = PostMomentType.photo,
    String? textMomentText,
    String? textMomentBackgroundId,
    String? textMomentFontId,
    double? textMomentFontSize,
    String? textMomentAlign,
    List<String> textMomentStickers = const [],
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
      momentType: momentType,
      textMomentText: textMomentText,
      textMomentBackgroundId: textMomentBackgroundId,
      textMomentFontId: textMomentFontId,
      textMomentFontSize: textMomentFontSize,
      textMomentAlign: textMomentAlign,
      textMomentStickers: List<String>.unmodifiable(textMomentStickers),
    );

    ref.read(postStoreProvider.notifier).addPost(post);

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Moment uploaded')));

    widget.onMomentSaved?.call();
  }

  Future<void> _confirmPhotoMoment() async {
    final selectedImage = _selectedImage;

    if (selectedImage == null) {
      _showMessage('Choose a photo first.');
      return;
    }

    final caption = _captionController.text.trim();

    if (caption.length > captionLimit) {
      _showMessage('Caption cannot exceed $captionLimit characters.');
      return;
    }

    try {
      final postId = 'post_${DateTime.now().microsecondsSinceEpoch}';
      final savedImage = await _copyPhotoToPostDirectory(selectedImage, postId);

      if (savedImage == null) {
        throw StateError(
          'There was an error copying the selected photo. Please try again.',
        );
      }

      await _deleteSelectedTemporaryPhoto();

      await _savePost(imageFile: savedImage, postId: postId, caption: caption);

      if (!mounted) {
        return;
      }

      setState(() {
        _selectedImage = null;
        _captionController.clear();
      });
    } catch (error) {
      _showMessage('Could not upload moment: $error');
    }
  }

  Future<void> _confirmTextMoment() async {
    final momentText = _textMomentController.text.trim();

    if (momentText.isEmpty) {
      _showMessage('Add a few words to your moment first.');
      return;
    }

    try {
      final postId = 'post_${DateTime.now().microsecondsSinceEpoch}';
      final renderedFile = await _renderTextMomentToFile(postId);

      if (renderedFile == null) {
        throw StateError('The text moment could not be rendered');
      }

      await _savePost(
        imageFile: renderedFile,
        postId: postId,
        caption: '',
        momentType: PostMomentType.text,
        textMomentText: momentText,
        textMomentBackgroundId: _selectedBackground.id,
        textMomentFontId: _selectedFont.id,
        textMomentFontSize: _fontSize,
        textMomentAlign: _textAlignToId(_textAlign),
        textMomentStickers: _selectedStickers,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _textMomentController.clear();
        _selectedBackground = textMomentBackgrounds.first;
        _selectedFont = textMomentFonts.first;
        _fontSize = 30;
        _textAlign = TextAlign.center;
        _selectedStickers.clear();
        _selectedEditorSection = TextEditorSection.background;
      });
    } catch (error) {
      _showMessage('Could not upload moment: $error');
    }
  }

  Future<void> _uploadCurrentMoment() async {
    if (_tabController.index == 0) {
      await _confirmPhotoMoment();
      return;
    }

    await _confirmTextMoment();
  }

  void _toggleSticker(String sticker) {
    setState(() {
      if (_selectedStickers.contains(sticker)) {
        _selectedStickers.remove(sticker);
        return;
      }

      final maxStickers = 4;
      if (_selectedStickers.length >= maxStickers) {
        _showMessage('Add up to $maxStickers stickers.');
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
    _tabController
      ..removeListener(_handleTabChange)
      ..dispose();

    _captionController.dispose();

    _textMomentController
      ..removeListener(_refreshTextPreview)
      ..dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final prompt = defaultPack.prompts.first;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        bottom: false,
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
              child: TabBar(
                controller: _tabController,
                dividerColor: Colors.transparent,
                indicatorSize: TabBarIndicatorSize.tab,
                tabs: const [
                  Tab(text: 'Photo'),
                  Tab(text: 'Text'),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildPhotoMode(prompt.text),
                  _buildTextMode(prompt.text),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoMode(String promptText) {
    final colors = Theme.of(context).colorScheme;
    final hasSelectedImage = _selectedImage != null;

    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        0,
        AppSpacing.screenHorizontal,
        AppSpacing.screenBottom + 10,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _MomentComposer(
            preview: hasSelectedImage
                ? _SelectedPhotoPreview(imagePath: _selectedImage!.path)
                : _UploadIllustration(
                    colors: colors,
                    onTap: _showImageSourcePicker,
                  ),
            promptText: promptText,
            input: TextField(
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
          if (!hasSelectedImage)
            OutlinedButton.icon(
              onPressed: _showImageSourcePicker,
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: const Text('Choose photo'),
            )
          else
            OutlinedButton.icon(
              onPressed: _showImageSourcePicker,
              icon: const Icon(Icons.swap_horiz),
              label: const Text('Change photo'),
            ),
          const SizedBox(height: AppSpacing.sm),
          ElevatedButton.icon(
            onPressed: _uploadCurrentMoment,
            icon: const Icon(Icons.cloud_upload_outlined),
            label: const Text('Upload your moment'),
          ),
        ],
      ),
    );
  }

  Widget _buildTextMode(String promptText) {
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        0,
        AppSpacing.screenHorizontal,
        AppSpacing.screenBottom + 10,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _MomentComposer(
            preview: RepaintBoundary(
              key: _textCanvasKey,
              child: TextMomentCanvas(
                text: _textMomentController.text,
                background: _selectedBackground,
                font: _selectedFont,
                fontSize: _fontSize,
                textAlign: _textAlign,
                stickers: _selectedStickers,
                radius: AppRadius.largeValue,
              ),
            ),
            promptText: promptText,
            input: TextField(
              controller: _textMomentController,
              maxLength: 180,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Say it with words...',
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
            onPressed: _uploadCurrentMoment,
            icon: const Icon(Icons.cloud_upload_outlined),
            label: const Text('Upload your moment'),
          ),
        ],
      ),
    );
  }
}

class _MomentComposer extends StatelessWidget {
  final Widget preview;
  final String promptText;
  final Widget input;

  const _MomentComposer({
    required this.preview,
    required this.promptText,
    required this.input,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 260),
            child: preview,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          "Today's prompt",
          style: text.appBodyStrong.copyWith(color: colors.primary),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          promptText,
          style: text.appBody.copyWith(
            height: 1.35,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: colors.surfaceContainerHighest.withValues(alpha: 0.35),
            borderRadius: AppRadius.medium,
          ),
          child: input,
        ),
      ],
    );
  }
}

class _UploadIllustration extends StatelessWidget {
  final ColorScheme colors;
  final Future<void> Function() onTap;

  const _UploadIllustration({required this.colors, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: Center(
        child: Semantics(
          button: true,
          label: 'Choose a photo',
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(999),
            child: Container(
              width: 92,
              height: 92,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.primary.withValues(alpha: 0.16),
                border: Border.all(
                  color: colors.primary.withValues(alpha: 0.32),
                ),
              ),
              child: Icon(
                Icons.add_photo_alternate_outlined,
                size: 38,
                color: colors.primary,
              ),
            ),
          ),
        ),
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
