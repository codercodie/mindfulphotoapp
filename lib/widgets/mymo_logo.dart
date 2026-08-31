import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/active_theme_provider.dart';

class MymoLogo extends ConsumerWidget {
  final double size;
  final Color? color;
  final double shadowOpacity;

  const MymoLogo({
    super.key,
    this.size = 72,
    this.color,
    this.shadowOpacity = 0.45,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeTheme = ref.watch(activeThemePackProvider);
    final resolvedColor = color ?? activeTheme.primary;

    return SizedBox.square(
      dimension: size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Opacity(
            opacity: shadowOpacity,
            child: Image.asset(
              'assets/branding/mymo_logo_shadow.png',
              fit: BoxFit.contain,
            ),
          ),
          Image.asset(
            'assets/branding/mymo_logo_top.png',
            fit: BoxFit.contain,
            color: resolvedColor,
            colorBlendMode: BlendMode.srcIn,
          ),
        ],
      ),
    );
  }
}

class MymoLogoHeader extends ConsumerWidget {
  final String displayName;

  const MymoLogoHeader({super.key, required this.displayName});

  String _greetingForNow() {
    final hour = DateTime.now().hour;

    if (hour < 12) {
      return 'Good morning';
    }

    if (hour < 18) {
      return 'Good day';
    }

    return 'Good evening';
  }

  String _symbolForNow() {
    final hour = DateTime.now().hour;

    if (hour < 12) {
      return '🌤️';
    }

    if (hour < 18) {
      return '☀️';
    }

    return '🌙';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final activeTheme = ref.watch(activeThemePackProvider);

    return Row(
      children: [
        MymoLogo(size: 54, color: activeTheme.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            '${_symbolForNow()} ${_greetingForNow()}, $displayName',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}
