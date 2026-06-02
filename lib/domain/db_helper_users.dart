import 'package:drinks_mobile_app/domain/db_initializer.dart';
import 'package:sqflite/sqflite.dart';

class UserData {
  // 1. Atributos de la clase bien tipados
  final int idUser;
  final String username;
  final String email;
  final String psw;
  final String pictureUrl;

  const UserData({
    required this.idUser,
    required this.username,
    required this.email,
    required this.psw,
    required this.pictureUrl,
  });

  factory UserData.fromMap(Map<String, dynamic> user) {
    return UserData(
      idUser: user['idUser'],
      username: user['userName']?.toString() ?? '',
      email: user['email']?.toString() ?? '',
      psw: user['psw']?.toString() ?? '',
      pictureUrl: user['pictureUrl']?.toString() ?? '',
    );
  }
  UserData copyWith({
    int? idUser,
    String? username,
    String? email,
    String? psw,
    String? pictureUrl,
  }) {
    return UserData(
      idUser: idUser ?? this.idUser,
      username: username ?? this.username,
      email: email ?? this.email,
      psw: psw ?? this.psw,
      pictureUrl: pictureUrl ?? this.pictureUrl,
    );
  }
}

class DbHelperUsers {
  // Singleton
  static final DbHelperUsers _instance = DbHelperUsers._internal();

  DbHelperUsers._internal();

  static DbHelperUsers get instance => _instance;

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    var db = await DbInit.instance.database;
    // await db.execute('''
    //         DROP TABLE users;
    //       ''');
    final List<Map<String, dynamic>> table = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type='table' AND name='users';",
    );
    if (table.isEmpty) {
      await db.execute('''
            CREATE TABLE users(
              idUser INTEGER PRIMARY KEY AUTOINCREMENT,
              userName TEXT
               not NULL,
              email TEXT
                UNIQUE
                not NULL,
              psw TEXT
                not NULL,
              pictureUrl TEXT
            );
          ''');
    }
    //var a = getDb();
    return db;
  }

  Future<bool> addUser(UserData user) async {
    if (_database == null) {
      return false;
    }
    final db = await database;

    int check = await db.rawInsert(
      '''
            INSERT INTO users (userName, email, psw, pictureUrl)
            VALUES (?,?,?,?);
     ''',
      [user.username, user.email, user.psw, user.pictureUrl],
    );

    return (check > 0);
  }

  Future<bool> editUser(UserData user) async {
    final db = await database;

    int check = await db.rawUpdate(
      '''
        UPDATE users SET userName = ? , email = ?, psw = ?, pictureUrl = ? WHERE idUser = ?;
    ''',
      [user.username, user.email, user.psw, user.pictureUrl, user.idUser],
    );
    return (check > 0);
  }

  Future<UserData?> getUserBy(String columna, dynamic valor) async {
    const columnasPermitidas = ['idUser', 'email'];

    if (!columnasPermitidas.contains(columna)) {
      throw ArgumentError(
        'Intento de búsqueda por columna no válida o peligrosa: $columna',
      );
    }

    final db = await database;

    List<Map<String, dynamic>> resultado = await db.rawQuery(
      '''
    SELECT * FROM users WHERE $columna = ? LIMIT 1;
  ''',
      [valor],
    );

    if (resultado.isNotEmpty) {
      var user = resultado.first;
      return UserData.fromMap(user); // Retorna el mapa del usuario encontrado
    }

    return null;
  }

  Future<List<UserData>> getDb() async {
    final db = await database;

    final List<Map<String, dynamic>> resultado = await db.rawQuery('''
      SELECT * FROM users;
      ''');

    return resultado.map((mapa) => UserData.fromMap(mapa)).toList();
  }
}
