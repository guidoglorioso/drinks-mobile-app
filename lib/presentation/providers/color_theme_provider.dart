import 'package:drinks_mobile_app/domain/app_theme.dart';
import 'package:flutter_riverpod/legacy.dart';

final appThemeProvider = StateNotifierProvider<AppThemeNotifier, AppTheme>((
  ref,
) {
  return AppThemeNotifier();
});

class AppThemeNotifier extends StateNotifier<AppTheme> {
  AppThemeNotifier() : super(AppTheme()); // valor por defecto en la aplicacion.

  // 1. Modifica el color semilla/principal del tema (Material 3 Seed)
  void setThemeColor(int colorIndex) {
    state = state.copyWith(colorIndx: colorIndex);
  }

  // 2. Modifica si la app está en modo oscuro o claro
  void setThemeBrightness(bool isDark) {
    state = state.copyWith(isDark: isDark);
  }

  // 3. Modifica el color de las letras (Índice de la lista de colores)
  void setTextColor(int colorIndexText) {
    state = state.copyWith(colorIndxText: colorIndexText);
  }

  // 4. Modifica el tipo de letra (Recibe el String de la fuente: 'Roboto', 'Poppins', etc.)
  void setTextFont(String fontFamily) {
    state = state.copyWith(fontFamily: fontFamily);
  }

  // 5. Modifica el tamaño base de los textos (Recibe un double del slider: 12.0 a 28.0)
  void setTextSize(double fontSize) {
    state = state.copyWith(fontSize: fontSize);
  }

  void resetTheme() {
    state = AppTheme(); // pongo contexto default
  }
}
