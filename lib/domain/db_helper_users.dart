import 'package:drinks_mobile_app/domain/db_initializer.dart';
import 'package:sqflite/sqflite.dart';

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

  Future<bool> addUser(
    String username,
    String email,
    String psw,
    String url,
  ) async {
    if (_database == null) {
      return false;
    }
    final db = await database;

    int check = await db.rawInsert(
      '''
            INSERT INTO users (userName, email, psw, pictureUrl)
            VALUES (?,?,?,?);
     ''',
      [username, email, psw, url],
    );

    return (check > 0);
  }

  Future<bool> editUser(
    int idUser,
    String newUsername,
    String newEmail,
    String newPsw,
    String newUrl,
  ) async {
    final db = await database;

    int check = await db.rawUpdate(
      '''
        UPDATE users SET userName = ? , email = ?, psw = ?, pictureUrl = ? WHERE idUser = ?;
    ''',
      [newUsername, newEmail, newPsw, newUrl, idUser],
    );
    return (check > 0);
  }

  Future<Map<String, dynamic>?> getUserBy(String columna, dynamic valor) async {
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
      return Map<String, dynamic>.from(
        resultado.first,
      ); // Retorna el mapa del usuario encontrado
    }

    return null;
  }

  Future<List<Map<String, dynamic>>> getDb() async {
    final db = await database;

    List<Map<String, dynamic>> resultado = await db.rawQuery('''
        SELECT * FROM users;
        ''');
    return resultado;
  }
}
