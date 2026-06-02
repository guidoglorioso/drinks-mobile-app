import 'dart:io';

import 'package:drinks_mobile_app/domain/db_helper_users.dart';
import 'package:drinks_mobile_app/domain/repository_users.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

final appUserProvider = StateNotifierProvider<AppUserNotifier, UserData>((ref) {
  return AppUserNotifier();
});

class AppUserNotifier extends StateNotifier<UserData> {
  AppUserNotifier()
    : super(
        UserData(idUser: -1, username: "", email: "", psw: "", pictureUrl: ""),
      );

  SharedPreferences? _prefs;
  final _usersRepository = Users();

  Future<void> loginUser(String email, String psw) async {
    try {
      UserData user = await _usersRepository.checkUser(email, psw);
      state = user;
      await _saveUserDataSP();
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<void> logoutUser() async {
    state = UserData(
      idUser: -1,
      username: "",
      email: "",
      psw: "",
      pictureUrl: "",
    );
    await _removeUserData();
  }

  Future<void> registerUser(String email, String psw) async {
    try {
      await _usersRepository.insertUser(email, psw);
    } catch (e) {
      throw Exception(e);
    }
  }

  String getUserUrlPicture() => state.pictureUrl;
  String getUsername() => state.username;
  String getEmail() => state.email;
  int getUserId() => state.idUser;

  Future<void> editUser(UserData newData) async {
    if (state.idUser < 0) {
      throw Exception(
        "No se encuentra inicializado el state",
      ); // No inicializado
    }
    if (state.idUser != newData.idUser) {
      throw Exception("No coinciden el userId anterior con el nuevo.");
    }

    // ojo aca que no se valida cambios en la base de datos en forma externa.

    try {
      await _usersRepository.editUserDB(newData);
      state = newData;
      await _saveUserDataSP();
    } catch (e) {
      throw Exception(
        "No fue posible cargar la DB, tampoco se cargo el sharedpreference",
      );
    }
  }

  Future<bool> editUrlPicture(String newUrl) async {
    if (state.idUser < 0) return false; // No inicializado

    var newState = state.copyWith(pictureUrl: newUrl);

    //Idem editUsername
    bool success = await _usersRepository.db.editUser(newState);

    if (success) {
      state = newState;
      await _saveUserDataSP();
    }
    return success;
  }

  Future<bool> _saveUserDataSP() async {
    if (_prefs == null) return false;
    if (state.idUser < 0) return false;

    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt('idUser', state.idUser);
    await prefs.setString('userName', state.username);
    await prefs.setString('email', state.email);
    await prefs.setString('psw', state.psw);
    await prefs.setString('pictureUrl', state.pictureUrl);

    await prefs.setBool('isLoggedIn', true);

    return true;
  }

  Future<bool> _removeUserData() async {
    if (_prefs == null) return false;

    await _prefs!.remove('idUser');
    await _prefs!.remove('userName');
    await _prefs!.remove('email');
    await _prefs!.remove('psw');
    await _prefs!.remove('pictureUrl');
    await _prefs!.setBool('isLoggedIn', false);

    return true;
  }

  Future<bool> loadPrefs() async {
    _prefs = await SharedPreferences.getInstance();
    final bool isLoggedIn = _prefs?.getBool('isLoggedIn') ?? false;

    if (isLoggedIn) {
      await _loadUserData();
    }
    return isLoggedIn;
  }

  Future<bool> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();

    final int? idUser = prefs.getInt('idUser');
    if (idUser == null) return false;

    final Map<String, dynamic> userMap = {
      'idUser': idUser,
      'userName': prefs.getString('userName') ?? '',
      'email': prefs.getString('email') ?? '',
      'psw': prefs.getString('psw') ?? '',
      'pictureUrl': prefs.getString('pictureUrl') ?? '',
    };

    state = UserData.fromMap(userMap);

    return true;
  }

  Future<void> searchAndSavePicture() async {
    if (state.idUser == -1) throw Exception("No se inicializo el state.");

    final ImagePicker picker = ImagePicker();

    // 1. Abrimos la galería para que el usuario elija la foto
    final XFile? imagenSeleccionada = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80, // Comprimimos imagen
    );

    // Si el usuario canceló y no eligió nada, salimos
    if (imagenSeleccionada == null) return;

    try {
      // 2. Obtenemos el directorio oculto y permanente de la App en el celular
      final Directory appDir = await getApplicationDocumentsDirectory();
      final String folderPath = appDir.path;

      // 3. Creamos un nombre de archivo único usando el ID del usuario
      // Ejemplo: /data/user/0/com.example/app_flutter/avatar_1.jpg
      final String extension = p.extension(imagenSeleccionada.path);
      final String nuevoNombreArchivo = 'avatar_${state.idUser}$extension';
      final String rutaDestinoFinal = p.join(folderPath, nuevoNombreArchivo);

      // 4. Copiamos físicamente el archivo temporal a nuestra carpeta segura
      final File archivoTemporal = File(imagenSeleccionada.path);
      await archivoTemporal.copy(rutaDestinoFinal);

      // 5. Actualizamos nuestro estado en memoria con la RUTA LOCAL del archivo
      // NOTA: 'pictureUrl' ahora va a guardar un path local (ej: /data/.../avatar_1.jpg)
      state = state.copyWith(pictureUrl: rutaDestinoFinal);

      // 6. Persistimos el cambio en SQLite y SharedPreferences como venías haciendo
      await editUser(state);
    } catch (e) {
      print("Error guardando la imagen localmente: $e");
    }
  }
}
