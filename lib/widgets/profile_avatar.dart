import 'dart:io';

import 'package:flutter/material.dart';

import '../theme/app_design.dart';

class ProfileAvatar extends StatelessWidget {
  final String? imagePath;
  final double? radius;
  final double? size;
  final bool square;

  const ProfileAvatar({
    super.key,
    required this.imagePath,
    this.radius,
    this.size,
    this.square = false,
  });

  double get _size {
    if (size != null) {
      return size!;
    }

    return (radius ?? 24) * 2;
  }

  ImageProvider<Object>? _imageProvider() {
    final value = imagePath?.trim();

    if (value == null || value.isEmpty) {
      return null;
    }

    if (value.startsWith('assets/')) {
      return AssetImage(value);
    }

    final file = File(value);

    if (file.existsSync()) {
      return FileImage(file);
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final imageProvider = _imageProvider();

    if (!square) {
      return CircleAvatar(
        radius: _size / 2,
        backgroundColor: colors.primaryContainer,
        backgroundImage: imageProvider,
        child: imageProvider == null
            ? Icon(
                Icons.person,
                size: _size * 0.55,
                color: colors.onPrimaryContainer,
              )
            : null,
      );
    }

    return Container(
      width: _size,
      height: _size,
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: AppRadius.medium,
        border: Border.all(color: colors.onSurface.withValues(alpha: 0.1)),
        image: imageProvider == null
            ? null
            : DecorationImage(image: imageProvider, fit: BoxFit.cover),
      ),
      child: imageProvider == null
          ? Icon(
              Icons.person,
              size: _size * 0.55,
              color: colors.onPrimaryContainer,
            )
          : null,
    );
  }
}
