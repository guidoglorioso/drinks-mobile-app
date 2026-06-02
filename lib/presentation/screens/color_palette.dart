import 'package:drinks_mobile_app/domain/app_theme.dart';
import 'package:drinks_mobile_app/domain/common_widgets.dart';
import 'package:drinks_mobile_app/presentation/providers/color_theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ThemeScreen extends ConsumerStatefulWidget {
  const ThemeScreen({super.key});

  @override
  ConsumerState<ThemeScreen> createState() => _ThemeScreenState();
}

class _ThemeScreenState extends ConsumerState<ThemeScreen> {
  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(appThemeProvider).isDark;
    return Scaffold(
      appBar: AppBar(
        title: Text("Paleta de colores"),
        actions: [
          IconButton(
            onPressed: () {
              ref.read(appThemeProvider.notifier).setThemeBrightness(!isDark);
            },
            icon: isDark ? Icon(Icons.dark_mode) : Icon(Icons.light_mode),
          ),
        ],
      ),
      body: BodyThemeScreen(),
    );
  }
}

class BodyThemeScreen extends ConsumerWidget {
  const BodyThemeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    final AppTheme themeData = ref.watch(appThemeProvider);
    Color _textColor = themeData.colorBackGround;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ShowTheme(),
            SizedBox(height: 25),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  Icon(Icons.circle, color: _textColor),
                  const SizedBox(width: 12),
                  const Text(
                    'Theme Color',
                    style: TextStyle(fontWeight: FontWeight.w500, fontSize: 16),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.only(left: 56.0, right: 16.0),
              child: Wrap(
                spacing: 16,
                runSpacing: 12,
                children: List.generate(colors.length, (index) {
                  final colorData =
                      colors[index]; // Obtenés el color usando el range (index)
                  final Color colorVal = colorData['value'];
                  final String colorName = colorData['name'];
                  final isSelected = _textColor == colorVal;

                  return GestureDetector(
                    onTap: () {
                      ref.read(appThemeProvider.notifier).setThemeColor(index);
                    },
                    child: CircleColor(
                      colorVal: colorVal,
                      isSelected: isSelected,
                      primaryColor: primaryColor,
                      colorName: colorName,
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
