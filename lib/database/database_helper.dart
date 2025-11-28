import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:spooky_bloc/models/audio_item.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

//Helper/Manager de la base de datos
class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() {
    return _instance;
  }

  DatabaseHelper._internal();

  //Método para obtener la base de datos
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  //Método para inicializar la base de datos
  Future<Database> _initDatabase() async {
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    //Obtener el path de la base de datos que creamos
    String path = join(await getDatabasesPath(), 'playoor.db');

    //Regresamos la base de datos con el path, version 1 y el método para crear la base de datos
    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  //Método para crear la BD
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE audioitem (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        assetPath TEXT NOT NULL,
        title TEXT NOT NULL,
        artist TEXT NOT NULL,
        imagePath TEXT NOT NULL
      )
    ''');

  }

  //Método para insertar
  Future<int> insertAudioItem(AudioItem item) async {
    final db = await database;
    return await db.insert(
      'audioitem',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  //Método para obtener todos los items de audio
  Future<List<AudioItem>> getAllAudioItems() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('audioitem');

    return List.generate(maps.length, (i) {
      return AudioItem.fromMap(maps[i]);
    });
  }

  //Método para comprobar si tenemos audioitems
  Future<bool> hasAudioItems() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM audioitem');
    final count = Sqflite.firstIntValue(result) ?? 0;
    return count > 0;
  }

  //Método para cargar canciones iniciales
  Future<void> loadInitialSongs() async {
    bool alreadyLoaded = await hasAudioItems();

    //Comprobamos si ya hay canciones cargadas, en ese caso lo regresamos sin crear una lista nueva
    if (alreadyLoaded) {
      return;
    }

    final List<AudioItem> audioList = [
      AudioItem(
        assetPath: "thetowninsideme.mp3",
        title: "The Town Inside Me",
        artist: "AISHA",
        imagePath: "assets/The Town Inside Me.jpg",
      ),
      AudioItem(
        assetPath: "milkofthemaddona.mp3",
        title: "milk of the maddona",
        artist: "Deftones",
        imagePath: "assets/private music.jpg",
      ),
      AudioItem(
        assetPath: "comeback.mp3",
        title: "Come Back",
        artist: "Pearl Jam",
        imagePath: "assets/comeback.jpeg",
      ),
      AudioItem(
        assetPath: "showmehowtolive.mp3",
        title: "Show Me How To Live",
        artist: "Audioslave",
        imagePath: "assets/Audioslave.jpg",
      ),
      AudioItem(
        assetPath: "nobody.mp3",
        title: "Nobody",
        artist: "Mitski",
        imagePath: "assets/Nobody.jpeg",
      ),
      AudioItem(
        assetPath: "bags.mp3",
        title: "Bags",
        artist: "Clairo",
        imagePath: "assets/Immunity.png",
      ),
      AudioItem(
        assetPath: "prettyplease.mp3",
        title: "PRETTY PLEASE",
        artist: "Dutch Melrose",
        imagePath: "assets/PRETTY PLEASE.jpeg",
      ),
      AudioItem(
        assetPath: "lovemenot.mp3",
        title: "Love Me Not",
        artist: "Ravyn Lenae",
        imagePath: "assets/Love Me Not.png",
      ),
    ];

    //usamos el método de insertar para guardarlas en la base de datos
    for (var song in audioList) {
      await insertAudioItem(song);
    }

  }

  //Métodos para actulizar, borrar y cerrar la BD
  Future<int> updateAudioItem(AudioItem item) async {
    final db = await database;
    return await db.update(
      'audioitem',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<int> deleteAudioItem(int id) async {
    final db = await database;
    return await db.delete('audioitem', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}
