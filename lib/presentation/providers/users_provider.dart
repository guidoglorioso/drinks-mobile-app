import 'package:drinks_mobile_app/domain/db_helper_users.dart';
import 'package:drinks_mobile_app/domain/repository_users.dart';
import 'package:flutter_riverpod/legacy.dart';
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
      await _saveUserData();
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

  Future<bool> editUser(UserData newData) async {
    if (state.idUser < 0) return false; // No inicializado
    if (state.idUser != newData.idUser) return false; // No coinciden los ids.

    // ojo aca que no se valida cambios en la base de datos en forma externa.

    bool success = await _usersRepository.db.editUser(newData);

    if (success) {
      state = newData;
      await _saveUserData();
    }
    return success;
  }

  Future<bool> editUrlPicture(String newUrl) async {
    if (state.idUser < 0) return false; // No inicializado

    var newState = state.copyWith(pictureUrl: newUrl);

    //Idem editUsername
    bool success = await _usersRepository.db.editUser(newState);

    if (success) {
      state = newState;
      await _saveUserData();
    }
    return success;
  }

  Future<bool> _saveUserData() async {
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
      'username': prefs.getString('userName') ?? '',
      'email': prefs.getString('email') ?? '',
      'psw': prefs.getString('psw') ?? '',
      'pictureUrl': prefs.getString('pictureUrl') ?? '',
    };

    state = UserData.fromMap(userMap);

    return true;
  }
}
