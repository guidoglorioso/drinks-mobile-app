import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class NavDestination {
  const NavDestination(this.label, this.icon, this.selectedIcon, this.route);

  final String label;
  final Widget icon;
  final Widget selectedIcon;
  final String route;
}

const List<NavDestination> destinations = <NavDestination>[
  NavDestination('Home', Icon(Icons.home_outlined), Icon(Icons.home), '/home'),
  NavDestination(
    'Profile',
    Icon(Icons.person_outline),
    Icon(Icons.person),
    '/profile',
  ),
  NavDestination(
    'Settings',
    Icon(Icons.settings_outlined),
    Icon(Icons.settings),
    '/config',
  ),
  NavDestination(
    'Logout',
    Icon(Icons.power_settings_new_outlined),
    Icon(Icons.power_settings_new),
    '/logout',
  ),
];

class MainContainerScreen extends StatelessWidget {
  final Widget child; // <-- La pantalla actual que inyecta GoRouter

  const MainContainerScreen({super.key, required this.child});

  static final GlobalKey<ScaffoldState> scaffoldKey =
      GlobalKey<ScaffoldState>();

  static void openDrawer() {
    scaffoldKey.currentState!.openDrawer();
  }

  @override
  Widget build(BuildContext context) {
    final String currentRoute = GoRouterState.of(context).uri.path;

    final int calculateSelectedIndex = destinations.indexWhere(
      (d) => d.route == currentRoute,
    );

    return Scaffold(
      key: scaffoldKey, // Tu llave global del Provider
      drawer: NavigationDrawer(
        selectedIndex: calculateSelectedIndex >= 0 ? calculateSelectedIndex : 0,
        onDestinationSelected: (index) {
          Navigator.pop(context);
          context.go(destinations[index].route);
        },
        children: <Widget>[
          Padding(
            padding: const .fromLTRB(28, 16, 16, 10),
            child: Text(
              'Header',
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          ...destinations.map((NavDestination destination) {
            return NavigationDrawerDestination(
              label: Text(destination.label),
              icon: destination.icon,
              selectedIcon: destination.selectedIcon,
            );
          }),
        ],
      ),
      body:
          child, // <-- GoRouter pone automáticamente la pantalla correspondiente aquí
    );
  }
}
