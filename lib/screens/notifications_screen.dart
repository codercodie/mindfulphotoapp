import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:spark/state/profile_store.dart';

import '../theme/app_design.dart';
import '../theme/text_styles.dart';

class NotificationsScreen extends ConsumerWidget {
  final String? userId;

  const NotificationsScreen({super.key, this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    // final colors = Theme.of(context).colorScheme;

    // final currentUser = ref.watch(profileStoreProvider);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: userId != null,
        titleSpacing: AppSpacing.screenHorizontal,
        title: Text('Notifications', style: text.screenTitle),
      ),
      body: const Center(child: Text('No notifications yet')),
    );
  }
}
