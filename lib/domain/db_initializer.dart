import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DbInit {
  static final DbInit _instance = DbInit._internal();
  static DbInit get instance => _instance;
  DbInit._internal();

  Database? _database;
  Future<Database>? _openFuture; // Evita que se abra dos veces en simultáneo

  Future<Database> get database async {
    if (_database != null) return _database!;

    // Si ya hay un proceso abriendo la base de datos, esperamos a ese mismo
    _openFuture ??= _initDatabase();
    _database = await _openFuture!;
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'drinks_mobile_app.db');

    _database = await openDatabase(
      path,
      version: 1,
      onConfigure: (db) async => await db.execute('PRAGMA foreign_keys = ON'),
      // NOTA: Dejamos el onCreate vacío porque tus helpers se van a encargar
      // de crear sus propias tablas bajo demanda usando tu idea.
    );
    return _database!;
  }
}
