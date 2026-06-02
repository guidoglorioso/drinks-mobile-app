import 'package:drinks_mobile_app/domain/app_theme.dart';
import 'package:drinks_mobile_app/domain/common_widgets.dart'; // Asumo que acá tenés ShowTheme() y CircleColor()
import 'package:drinks_mobile_app/presentation/providers/color_theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// --- PANTALLA PRINCIPAL ---
class TextScreen extends ConsumerStatefulWidget {
  const TextScreen({super.key});

  @override
  ConsumerState<TextScreen> createState() => _TextScreenState();
}

class _TextScreenState extends ConsumerState<TextScreen> {
  // Manejamos el tamaño y tipo de letra localmente en esta pantalla

  @override
  Widget build(BuildContext context) {
    final themeData = ref.watch(appThemeProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        title: const Text(
          'Text configuration',
          style: TextStyle(fontWeight: FontWeight.w500, fontSize: 20),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        elevation: 1,
        scrolledUnderElevation: 1,
        backgroundColor: Colors.white,
      ),
      body: ListView(
        physics: const ClampingScrollPhysics(),
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16.0),
            child: ShowTheme(),
          ),

          // --- TAMAÑO DE TEXTO ---
          TextControlSize(),

          const Divider(
            height: 1,
            color: Color(0xFFE0E0E0),
            indent: 16,
            endIndent: 16,
          ),

          // --- TIPO DE LETRA ---
          TextControlFont(),

          const Divider(
            height: 1,
            color: Color(0xFFE0E0E0),
            indent: 16,
            endIndent: 16,
          ),

          // --- COLOR DE TEXTO (Widget Independiente compatible con Riverpod) ---
          TextControlColor(),
        ],
      ),
    );
  }
}

class TextControlSize extends ConsumerWidget {
  const TextControlSize({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 1. Escuchamos el estado global del tema para el tamaño y los colores del sistema
    final themeData = ref.watch(appThemeProvider);
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.format_size, color: Color(0xFF757575)),
              const SizedBox(width: 16),
              const Expanded(
                child: Text(
                  'Font size',
                  style: TextStyle(fontWeight: FontWeight.w500, fontSize: 16),
                ),
              ),
              Text(
                themeData.fontSize
                    .toInt()
                    .toString(), // 2. Leemos el tamaño desde el Provider
                style: TextStyle(
                  color: primaryColor,
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Slider(
              value: themeData.fontSize, // 3. Vinculamos el valor actual
              min: 10,
              max: 20,
              divisions: 10, //
              onChanged: (value) {
                // 4. Modificamos el estado global sin usar setState local
                ref.read(appThemeProvider.notifier).setTextSize(value);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class TextControlFont extends ConsumerWidget {
  const TextControlFont({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 1. Escuchamos el tema global y los colores del sistema
    final themeData = ref.watch(appThemeProvider);
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Encabezado de la sección
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              children: [
                Icon(Icons.font_download, color: Color(0xFF757575)),
                SizedBox(width: 16),
                Text(
                  'Font type',
                  style: TextStyle(fontWeight: FontWeight.w500, fontSize: 16),
                ),
              ],
            ),
          ),

          // Listado de fuentes mapeado desde AppTheme
          Padding(
            padding: const EdgeInsets.only(left: 40.0, right: 16.0),
            child: Column(
              children: fontFamilies.map((font) {
                // 2. Evaluamos si está seleccionado usando el estado del provider
                final isSelected = themeData.fontFamily == font;

                return GestureDetector(
                  onTap: () {
                    // 3. Modificamos la fuente en el provider global (sin setState local)
                    ref.read(appThemeProvider.notifier).setTextFont(font);
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 4),
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 16,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFFF3E5F5)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      children: [
                        Text(
                          font,
                          style: TextStyle(fontFamily: font, fontSize: 15),
                        ),
                        if (isSelected) ...[
                          const Spacer(),
                          Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              color: primaryColor,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

// --- SELECTOR DE COLOR (ConsumerWidget simplificado) ---
class TextControlColor extends ConsumerWidget {
  const TextControlColor({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(appThemeProvider.notifier);
    final primaryColor = Theme.of(context).colorScheme.primary;
    final Color textColor = notifier.state.currentTextColor;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            children: [
              Icon(Icons.circle, color: textColor),
              const SizedBox(width: 12),
              const Text(
                'Text Color',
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
              final isSelected = textColor == colorVal;

              return GestureDetector(
                onTap: () {
                  notifier.setTextColor(index);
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
    );
  }
}
