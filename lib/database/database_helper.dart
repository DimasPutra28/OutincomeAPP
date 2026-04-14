import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {

  static Database? _database;

  static Future<Database> getDatabase() async {

    if (_database != null) return _database!;

    String path = join(await getDatabasesPath(), "inoutcome.db");

    _database = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {

        await db.execute('''
        CREATE TABLE transactions(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          type TEXT,
          name TEXT,
          amount INTEGER,
          date TEXT
        )
        ''');

      },
    );

    return _database!;
  }

}