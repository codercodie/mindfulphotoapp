import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spark/screens/notifications_screen.dart';

import 'screens/home_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/upload_screen.dart';
import 'state/active_theme_provider.dart';
import 'theme/build_theme.dart';

void main() {
  runApp(const ProviderScope(child: App()));
}

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeTheme = ref.watch(activeThemePackProvider);

    return MaterialApp(
      title: 'mymo',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(activeTheme),
      home: const MainNavigation(),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int selectedIndex = 0;

  final List<GlobalKey<NavigatorState>> _navigatorKeys = [
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
  ];

  // Home should keep its scroll position. The other tabs should feel fresh
  // whenever you switch to them, so these counters rebuild those tab
  // Navigators when selected.
  final List<int> _tabResetCounters = [0, 0, 0, 0];

  void _selectTab(int index) {
    if (index == selectedIndex) {
      if (index == 0) {
        _navigatorKeys[index].currentState?.popUntil((route) => route.isFirst);
      } else {
        setState(() {
          _tabResetCounters[index]++;
        });
      }

      return;
    }

    setState(() {
      selectedIndex = index;

      if (index != 0) {
        _tabResetCounters[index]++;
      }
    });
  }

  Future<bool> _handleBack() async {
    final navigator = _navigatorKeys[selectedIndex].currentState;

    if (navigator != null && navigator.canPop()) {
      navigator.pop();
      return false;
    }

    if (selectedIndex != 0) {
      setState(() {
        selectedIndex = 0;
      });
      return false;
    }

    return true;
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      const HomeScreen(),
      const NotificationsScreen(),
      UploadScreen(
        onMomentSaved: () {
          setState(() {
            selectedIndex = 0;
          });

          _navigatorKeys[0].currentState?.popUntil((route) => route.isFirst);
        },
      ),
      const ProfileScreen(),
    ];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) {
          return;
        }

        final shouldPop = await _handleBack();

        if (shouldPop && context.mounted) {
          Navigator.of(context).maybePop();
        }
      },
      child: Scaffold(
        body: IndexedStack(
          index: selectedIndex,
          children: [
            for (var index = 0; index < screens.length; index++)
              _TabNavigator(
                key: ValueKey('tab_$index-${_tabResetCounters[index]}'),
                navigatorKey: _navigatorKeys[index],
                child: screens[index],
              ),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          height: 66,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
          selectedIndex: selectedIndex,
          onDestinationSelected: _selectTab,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'home',
            ),
            NavigationDestination(
              icon: Icon(Icons.notifications_outlined),
              selectedIcon: Icon(Icons.notifications),
              label: 'notifications',
            ),
            NavigationDestination(
              icon: Icon(Icons.add_outlined),
              selectedIcon: Icon(Icons.add),
              label: 'add moment',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'me',
            ),
          ],
        ),
      ),
    );
  }
}

class _TabNavigator extends StatelessWidget {
  final GlobalKey<NavigatorState> navigatorKey;
  final Widget child;

  const _TabNavigator({
    super.key,
    required this.navigatorKey,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Navigator(
      key: navigatorKey,
      onGenerateRoute: (settings) {
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => child,
        );
      },
    );
  }
}
