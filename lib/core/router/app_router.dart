import 'package:drinks_mobile_app/domain/navigation_drawer.dart';
import 'package:drinks_mobile_app/domain/repository_drinks.dart';
import 'package:drinks_mobile_app/presentation/screens/color_palette.dart';
import 'package:drinks_mobile_app/presentation/screens/config_screen.dart';
import 'package:drinks_mobile_app/presentation/screens/detail_screen.dart';
import 'package:drinks_mobile_app/presentation/screens/edit_drink_screen.dart';
import 'package:drinks_mobile_app/presentation/screens/home_screen.dart';
import 'package:drinks_mobile_app/presentation/screens/login_screen.dart';
import 'package:drinks_mobile_app/presentation/screens/logout_screen.dart';
import 'package:drinks_mobile_app/presentation/screens/profile_screen.dart';
import 'package:drinks_mobile_app/presentation/screens/register_screen.dart';
import 'package:drinks_mobile_app/presentation/screens/start_screen.dart';
import 'package:drinks_mobile_app/presentation/screens/text_palette.dart';
import 'package:go_router/go_router.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    ShellRoute(
      // El 'child' es la pantalla de la ruta actual (Home, Perfil, etc.)
      builder: (context, state, child) {
        return MainContainerScreen(child: child);
      },
      routes: [
        GoRoute(path: '/', builder: (context, state) => StartScreen()),
        GoRoute(path: '/login', builder: (context, state) => LoginScreen()),
        GoRoute(
          path: '/register',
          builder: (context, state) => RegisterScreen(),
        ),
        GoRoute(path: '/home', builder: (context, state) => HomeScreen()),
        GoRoute(
          path: '/detail',
          builder: (context, state) =>
              DetailScreen(drink: state.extra as Drink),
        ),
        GoRoute(path: '/config', builder: (context, state) => ConfigScreen()),
        GoRoute(
          path: '/color-palette',
          builder: (context, state) => ThemeScreen(),
        ),
        GoRoute(
          path: '/text-palette',
          builder: (context, state) => TextScreen(),
        ),
        GoRoute(path: '/logout', builder: (context, state) => LogOutScreen()),
        GoRoute(
          path: '/edit-drink',
          builder: (context, state) =>
              EditDrinkScreen(drink: state.extra as Drink),
        ),
        GoRoute(path: '/profile', builder: (context, state) => ProfileScreen()),
      ],
    ),
  ],
);
