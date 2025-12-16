import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../models/vault_item.dart';

class DatabaseHelper {
  // Singleton
  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'password_vault.db');

    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE app_lock (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        pin_hash TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE vault_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        username TEXT,
        password_encrypted TEXT NOT NULL,
        notes TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT
      )
    ''');
  }

  // CRUD: INSERT
  Future<int> insertVaultItem(VaultItem item) async {
    final db = await database;
    return await db.insert('vault_items', item.toMap());
  }

  // CRUD: READ ALL
  Future<List<VaultItem>> getAllVaultItems() async {
    final db = await database;
    final List<Map<String, dynamic>> result = await db.query(
      'vault_items',
      orderBy: 'id DESC',
    );
    return result.map((e) => VaultItem.fromMap(e)).toList();
  }

  // CRUD: READ ONE
  Future<VaultItem?> getVaultItem(int id) async {
    final db = await database;
    final result = await db.query(
      'vault_items',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (result.isEmpty) return null;
    return VaultItem.fromMap(result.first);
  }

  // CRUD: UPDATE
  Future<int> updateVaultItem(VaultItem item) async {
    final db = await database;
    return await db.update(
      'vault_items',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  // CRUD: DELETE
  Future<int> deleteVaultItem(int id) async {
    final db = await database;
    return await db.delete('vault_items', where: 'id = ?', whereArgs: [id]);
  }

  // PIN Management
  Future<bool> hasPin() async {
    final db = await database;
    final result = await db.query('app_lock');
    return result.isNotEmpty;
  }

  Future<void> savePin(String pinHash) async {
    final db = await database;
    await db.insert('app_lock', {
      'pin_hash': pinHash,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<String?> getSavedPinHash() async {
    final db = await database;
    final result = await db.query('app_lock', limit: 1);
    if (result.isEmpty) return null;
    return result.first['pin_hash'] as String;
  }

  // Update PIN with new hash
  Future<void> updatePin(String newHash) async {
    final db = await database;
    // Delete old PIN and insert new one
    await db.delete('app_lock');
    await db.insert('app_lock', {
      'pin_hash': newHash,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  // Reset vault: delete all vault items and app lock
  Future<void> resetVault() async {
    final db = await database;
    await db.delete('vault_items');
    await db.delete('app_lock');
  }
}
