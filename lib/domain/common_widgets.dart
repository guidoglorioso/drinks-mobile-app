import 'package:flutter/material.dart';

class ShowTheme extends StatelessWidget {
  const ShowTheme({super.key});

  @override
  Widget build(BuildContext context) {
    // Obtenemos los colores y tipografías del tema actual mediante el contexto
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Center(
      child: Container(
        // Dimensiones fijas que simulan la proporción de un celular
        width: 310,
        height: 540,
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(
            36.0,
          ), // Bordes redondeados de smartphone
          boxShadow: [
            BoxShadow(
              color: colors.shadow.withOpacity(0.15),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
          border: Border.all(
            color: const Color(0xFF2D2D2D), // Borde del marco
            width: 4,
          ),
        ),
        // ClipRRect para que el contenido de la "pantalla" respete las esquinas redondeadas del celular
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32.0),
          child: Scaffold(
            backgroundColor: colors.surface,
            // AppBar simulada del celular
            appBar: AppBar(
              title: Text(
                'Drinks menu',
                // Usamos la fuente del tema para el título de la barra
                style: theme.textTheme.titleMedium,
              ),
              centerTitle: true,
              backgroundColor: colors.surfaceContainer,
              foregroundColor: colors.onSurface,
              elevation: 0,
              scrolledUnderElevation: 0,
              toolbarHeight: 50,
              // Agregamos un leading simulado
              leading: Icon(Icons.menu, size: 20, color: colors.onSurface),
              actions: [
                Icon(Icons.search, size: 20, color: colors.onSurface),
                const SizedBox(width: 12),
              ],
            ),
            body: Stack(
              children: [
                // Contenido de la Pantalla del Celular
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Tarjeta/Card interna
                      Container(
                        padding: const EdgeInsets.all(12.0),
                        decoration: BoxDecoration(
                          color: colors.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: colors.primaryContainer,
                              radius: 18,
                              child: Icon(
                                Icons.person,
                                size: 18,
                                color: colors.onPrimaryContainer,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Welcome!',
                                  style: theme.textTheme.bodyMedium,
                                ),
                                Text(
                                  'Making things prettier...',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Texto de ejemplo aplicando fuentes y colores del tema
                      Text(
                        'This is how it should look',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Drinks are always a good idea',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),

                      const Spacer(), // Empuja el botón hacia abajo (estilo mobile)
                      // Botón principal de la app simulada
                      SizedBox(
                        width: double.infinity,
                        height: 44,
                        child: FilledButton(
                          onPressed: () {},
                          style: FilledButton.styleFrom(
                            backgroundColor:
                                colors.primary, // Se pinta del color dinámico
                            foregroundColor: colors.onPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                24.0,
                              ), // Botón estilo Material 3
                            ),
                          ),
                          child: Text(
                            'Get a drink',
                            // Heredamos el estilo labelLarge del tema para que use la tipografía correcta
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontSize: 13,
                              color: colors.onPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CircleColor extends StatelessWidget {
  const CircleColor({
    super.key,
    required this.colorVal,
    required this.isSelected,
    required this.primaryColor,
    required this.colorName,
  });

  final Color colorVal;
  final bool isSelected;
  final Color primaryColor;
  final String colorName;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: colorVal,
            shape: BoxShape.circle,
            border: Border.all(
              color: isSelected ? primaryColor : const Color(0xFFE0E0E0),
              width: isSelected ? 3 : 2,
            ),
          ),
          child: isSelected
              ? Center(
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                )
              : null,
        ),
        const SizedBox(height: 4),
        Text(
          colorName,
          style: const TextStyle(fontSize: 11, color: Color(0xFF757575)),
        ),
      ],
    );
  }
}

Widget notLoadingImg({required double width, required double height}) {
  return Container(
    width: width,
    height: height,
    color: Colors.white,
    child: const Icon(Icons.broken_image, size: 16, color: Colors.grey),
  );
}
