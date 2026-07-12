import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../models/post.dart';
import '../state/post_store.dart';
import '../theme/app_design.dart';
import '../theme/text_styles.dart';
import '../widgets/post_image.dart';

class EditPostScreen extends ConsumerStatefulWidget {
  final String postId;

  const EditPostScreen({super.key, required this.postId});

  @override
  ConsumerState<EditPostScreen> createState() => _EditPostScreenState();
}

class _EditPostScreenState extends ConsumerState<EditPostScreen> {
  static const int captionLimit = 220;

  final ImagePicker _picker = ImagePicker();
  final TextEditingController _captionController = TextEditingController();

  bool _loadedInitialPost = false;
  XFile? _replacementImage;

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  void _loadInitialPost(Post post) {
    if (_loadedInitialPost) {
      return;
    }

    _captionController.text = post.caption;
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

  Future<void> _pickReplacementImage() async {
    final image = await _picker.pickImage(
      source: ImageSource.gallery,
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
          toolbarTitle: 'crop your moment',
          initAspectRatio: CropAspectRatioPreset.square,
          lockAspectRatio: true,
          aspectRatioPresets: [CropAspectRatioPreset.square],
        ),
        IOSUiSettings(
          title: 'crop your moment',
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
      _replacementImage = XFile(croppedImage.path);
    });
  }

  Future<String?> _copyReplacementImageToPostsDirectory() async {
    final replacementImage = _replacementImage;

    if (replacementImage == null) {
      return null;
    }

    final appDirectory = await getApplicationDocumentsDirectory();
    final postsDirectory = Directory(path.join(appDirectory.path, 'posts'));

    await postsDirectory.create(recursive: true);

    final originalExtension = path.extension(replacementImage.path);
    final extension = originalExtension.isEmpty ? '.jpg' : originalExtension;

    final editedFileName =
        '${widget.postId}_edit_${DateTime.now().microsecondsSinceEpoch}$extension';

    final savedImage = await File(
      replacementImage.path,
    ).copy(path.join(postsDirectory.path, editedFileName));

    return savedImage.path;
  }

  Future<void> _saveChanges() async {
    final caption = _captionController.text.trim();

    if (caption.length > captionLimit) {
      _showMessage('caption cannot exceed $captionLimit characters.');
      return;
    }

    try {
      final replacementImagePath =
          await _copyReplacementImageToPostsDirectory();

      ref
          .read(postStoreProvider.notifier)
          .updatePost(
            postId: widget.postId,
            caption: caption,
            imagePath: replacementImagePath,
          );

      if (!mounted) {
        return;
      }

      _showMessage('moment updated');
      Navigator.of(context).pop();
    } catch (error) {
      _showMessage('could not update moment: $error');
    }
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
    final colors = Theme.of(context).colorScheme;

    if (post == null) {
      return Scaffold(
        appBar: AppBar(title: Text('edit moment', style: text.screenTitle)),
        body: Center(child: Text('moment not found', style: text.appBody)),
      );
    }

    _loadInitialPost(post);

    final previewImagePath = _replacementImage?.path ?? post.imagePath;

    return Scaffold(
      appBar: AppBar(title: Text('edit moment', style: text.screenTitle)),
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
              child: PostImage(imagePath: previewImagePath),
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
          OutlinedButton.icon(
            onPressed: _pickReplacementImage,
            icon: const Icon(Icons.crop_outlined),
            label: const Text('replace and crop image'),
          ),
          const SizedBox(height: AppSpacing.sm),
          ElevatedButton.icon(
            onPressed: _saveChanges,
            icon: const Icon(Icons.check),
            label: const Text('save changes'),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'This creates a new cropped image for the moment. '
            'The existing image file is left alone.',
            textAlign: TextAlign.center,
            style: text.meta.copyWith(
              color: colors.onSurface.withValues(alpha: 0.64),
            ),
          ),
        ],
      ),
    );
  }
}
