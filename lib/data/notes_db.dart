import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/note.dart';

//definimos la clase general para inicializar database la cual se usará 1 vez
class NotesDb {
  NotesDb._(); //La clase inicia vacía

  //variable estática - valor fijo que definimos y no va a cambiar
  static final NotesDb instance = NotesDb._();
  Database? _db; //variable de tipo Database

  //función future asíncrona
  Future<Database> get database async {
    if (_db != null) return _db!; //si no es nula entonces retornamos la bd
    final dbPath = await getDatabasesPath(); //esperará para obtener el path de la bd que importamos (el paquete de path)
    final path = join(dbPath, 'demo_crud.db');
    _db = await openDatabase(
      path,
      version: 1, //versión estándar
      onCreate: (db, v) async {
        //creamos la tabla con los campos id, text, fecha y categoría
        await db.execute('''
          CREATE TABLE notes(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            text TEXT NOT NULL,
            fecha TEXT NOT NULL,
            categoria TEXT NOT NULL
          );
        ''');
      },
    );
    return _db!;
  }

  //Create
  Future<int> create(Note n) async {
    final db = await database;
    //insertamos la nota, eliminando el id porque se autogenera
    return db.insert('notes', n.toMap()..remove('id'));
  }

  //Update
  Future<int> update(Note n) async {
    final db = await database;
    //actualizamos los campos text, fecha y categoría según el id
    return db.update(
      'notes',
      {
        'text': n.text,
        'fecha': n.fecha.toIso8601String(),
        'categoria': n.categoria,
      },
      where: 'id = ?',
      whereArgs: [n.id],
    );
  }

  //Delete
  Future<int> delete(int id) async {
    final db = await database;
    //eliminamos la nota según el id
    return db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }

  //Read - list
  Future<List<Note>> readAll() async {
    final db = await database;
    //consulta directa a la bd, nos devuelve las notas filtradas por id descendente
    final res = await db.query('notes', orderBy: 'id DESC');
    //un Map devuelve una serie de elementos
    return res.map((e) => Note.fromMap(e)).toList();
  }
}