import 'package:drinks_mobile_app/presentation/providers/color_theme_provider.dart';
import 'package:drinks_mobile_app/presentation/providers/users_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class LogOutScreen extends ConsumerStatefulWidget {
  const LogOutScreen({super.key});

  @override
  ConsumerState<LogOutScreen> createState() => _LogOutScreenState();
}

class _LogOutScreenState extends ConsumerState<LogOutScreen> {
  @override
  void initState() {
    super.initState();
    final userNotifier = ref.read(appUserProvider.notifier);
    final themeNotifier = ref.read(appThemeProvider.notifier);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await userNotifier.logoutUser();
      themeNotifier.resetTheme();
      if (!mounted) return;
      context.go('/login');
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Acá podés poner el logo de tu app de bebidas
            Icon(Icons.local_bar, size: 80, color: Colors.deepOrange),
            SizedBox(height: 24),
            CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
