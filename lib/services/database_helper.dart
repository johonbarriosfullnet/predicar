import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'predicas_app.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // 1. Tabla de Prédicas (Libros)
    await db.execute('''
      CREATE TABLE predicas (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        archivo_original TEXT
      )
    ''');

    // 2. Tabla de Capítulos
    await db.execute('''
      CREATE TABLE capitulos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        predica_id INTEGER NOT NULL,
        titulo TEXT NOT NULL,
        FOREIGN KEY (predica_id) REFERENCES predicas(id) ON DELETE CASCADE
      )
    ''');

    // 3. Tabla de Versículos (Aquí se guarda el texto modificado con colores)
    await db.execute('''
      CREATE TABLE versiculos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        capitulo_id INTEGER NOT NULL,
        numero TEXT NOT NULL,
        texto TEXT NOT NULL,
        FOREIGN KEY (capitulo_id) REFERENCES capitulos(id) ON DELETE CASCADE
      )
    ''');

    // 4. Tabla de Historial de Compartidos (La tabla aparte que pediste)
    await db.execute('''
      CREATE TABLE historial_compartidos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        predica_id INTEGER NOT NULL,
        capitulo_id INTEGER NOT NULL,
        lugar TEXT NOT NULL,
        fecha TEXT NOT NULL,
        FOREIGN KEY (predica_id) REFERENCES predicas(id) ON DELETE CASCADE,
        FOREIGN KEY (capitulo_id) REFERENCES capitulos(id) ON DELETE CASCADE
      )
    ''');
  }

  // 🔥 MÉTODOS CRUD BÁSICOS
  
  // Actualizar texto de un versículo (Guarda los colores/símbolos)
  Future<void> actualizarTextoVersiculo(int versiculoId, String nuevoTexto) async {
    final db = await database;
    await db.update(
      'versiculos',
      {'texto': nuevoTexto},
      where: 'id = ?',
      whereArgs: [versiculoId],
    );
  }

  // Guardar en el historial de compartidos
  Future<void> registrarCompartido(int predicaId, int capituloId, String lugar) async {
    final db = await database;
    await db.insert('historial_compartidos', {
      'predica_id': predicaId,
      'capitulo_id': capituloId,
      'lugar': lugar,
      'fecha': DateTime.now().toIso8601String(),
    });
  }

  // Obtener historial de una prédica
  Future<List<Map<String, dynamic>>> obtenerHistorial(int predicaId) async {
    final db = await database;
    return await db.query(
      'historial_compartidos',
      where: 'predica_id = ?',
      whereArgs: [predicaId],
      orderBy: 'fecha DESC',
    );
  }
  
  // (Aquí agregarías los métodos para insertar/borrar prédicas completas más adelante)
}