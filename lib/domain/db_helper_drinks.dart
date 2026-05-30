import 'package:drinks_mobile_app/domain/db_initializer.dart';
import 'package:drinks_mobile_app/domain/repository_drinks.dart';
import 'package:sqflite/sqflite.dart';

// Asumo que la clase Drink está en este path o el que uses en tu proyecto
// import 'package:drinks_mobile_app/models/drink.dart';

class DbHelperDrinks {
  // Singleton
  static final DbHelperDrinks _instance = DbHelperDrinks._internal();
  DbHelperDrinks._internal();
  static DbHelperDrinks get instance => _instance;

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    var db = await DbInit.instance.database;

    // await db.execute('''
    //         DROP TABLE drinks;
    //       ''');
    // 1. Tabla: drinks
    List<Map<String, dynamic>> table = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type='table' AND name='drinks';",
    );
    if (table.isEmpty) {
      await db.execute('''
        CREATE TABLE drinks(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          created_at TEXT DEFAULT CURRENT_TIMESTAMP NOT NULL,
          name TEXT NOT NULL,
          method TEXT NOT NULL,
          garnish TEXT NOT NULL,
          imageUrl TEXT NOT NULL,
          ingredients TEXT NOT NULL,
          idUser INTEGER REFERENCES users(idUser) ON DELETE CASCADE,
          isFav BOOLEAN DEFAULT 0
        );
      ''');
    }
    //var a = getDb();

    return db;
  }

  Future<bool> addDrinkDB(Drink drinkData, int idUser) async {
    final db = await database;

    int check = await db.rawInsert(
      '''
      INSERT INTO drinks (name, method, garnish, imageUrl, ingredients, idUser, isFav)
      VALUES (?, ?, ?, ?, ?, ?, ?);
    ''',
      [
        drinkData.name,
        drinkData.method,
        drinkData.garnish,
        drinkData.imageUrl,
        drinkData.ingredients,
        idUser,
        (drinkData.isFav ? 1 : 0),
      ],
    );

    return check > 0;
  }

  Future<bool> editDrinkDB(int idDrink, Drink drinkDataNew) async {
    final db = await database;

    // Verificamos quién es el dueño del trago
    final List<Map<String, dynamic>> result = await db.rawQuery(
      'SELECT idUser FROM drinks WHERE id = ? LIMIT 1;',
      [idDrink],
    );

    if (result.isEmpty) return false; // El trago no existe

    int check = await db.rawUpdate(
      '''
      UPDATE drinks
      SET name = ?, method = ?, garnish = ?, imageUrl = ?, ingredients = ?
      WHERE id = ?;
    ''',
      [
        drinkDataNew.name,
        drinkDataNew.method,
        drinkDataNew.garnish,
        drinkDataNew.imageUrl,
        drinkDataNew.ingredients,
        idDrink,
      ],
    );

    return check > 0;
  }

  Future<bool> changeSetting(String columna, dynamic valor, int idDrink) async {
    final db = await database;

    const columnasPermitidas = [
      'name',
      'method',
      'garnish',
      'imageUrl',
      'ingredients',
      'isFav',
    ];

    if (!columnasPermitidas.contains(columna)) {
      throw ArgumentError(
        'Intento de búsqueda por columna no válida o peligrosa: $columna',
      );
    }
    int count = await db.rawUpdate(
      '''
        UPDATE drinks SET $columna = ?  WHERE id = ?;
        ''',
      [valor, idDrink],
    );

    return count > 0;
  }

  Future<bool> deleteDrinkDB(int idDrink) async {
    final db = await database;

    // Si es privado, lo eliminamos físicamente
    int check = await db.rawDelete('DELETE FROM drinks WHERE id = ?;', [
      idDrink,
    ]);

    return check > 0;
  }

  Future<List<Map<String, dynamic>>> getDb() async {
    final db = await database;

    List<Map<String, dynamic>> resultado = await db.rawQuery('''
        SELECT * FROM drinks;
        ''');
    return resultado;
  }

  Future<List<Drink>> getDrinksByUser(int userId) async {
    final db = await database;

    // Traemos los tragos cuyo dueño sea el usuario logueado OR sean del sistema (null)
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      '''
      SELECT * FROM drinks
      WHERE idUser = ? OR idUser IS NULL
      ORDER BY created_at DESC;
    ''',
      [userId],
    );

    // Mapeamos el resultado de la consulta SQL a objetos de tipo Drink
    return List.generate(maps.length, (i) {
      return Drink(
        id: maps[i]['id'],
        name: maps[i]['name'] as String,
        method: maps[i]['method'] as String,
        imageUrl: maps[i]['imageUrl'] as String,
        garnish: maps[i]['garnish'] as String,
        ingredients: maps[i]['ingredients'] as String,
        isFav: (maps[i]['isFav'] == 1 || maps[i]['isFav'] == true),
      );
    });
  }
}
