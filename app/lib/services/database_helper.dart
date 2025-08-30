
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/movie.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  static Database? _database;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'movie_revs.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE movies(
        id INTEGER PRIMARY KEY,
        title TEXT,
        originalTitle TEXT,
        overview TEXT,
        posterPath TEXT,
        backdropPath TEXT,
        releaseDate TEXT,
        voteAverage REAL,
        voteCount INTEGER,
        popularity REAL,
        adult INTEGER,
        originalLanguage TEXT,
        video INTEGER
      )
    ''');
  }

  Future<void> insertMovie(Movie movie) async {
    final db = await database;
    await db.insert(
      'movies',
      {
        'id': movie.id,
        'title': movie.title,
        'originalTitle': movie.originalTitle,
        'overview': movie.overview,
        'posterPath': movie.posterPath,
        'backdropPath': movie.backdropPath,
        'releaseDate': movie.releaseDate,
        'voteAverage': movie.voteAverage,
        'voteCount': movie.voteCount,
        'popularity': movie.popularity,
        'adult': movie.adult ? 1 : 0,
        'originalLanguage': movie.originalLanguage,
        'video': movie.video ? 1 : 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteMovie(int id) async {
    final db = await database;
    await db.delete(
      'movies',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Movie>> getWatchlistMovies() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('movies');
    return List.generate(maps.length, (i) {
      return Movie(
        id: maps[i]['id'],
        title: maps[i]['title'],
        originalTitle: maps[i]['originalTitle'],
        overview: maps[i]['overview'],
        posterPath: maps[i]['posterPath'],
        backdropPath: maps[i]['backdropPath'],
        releaseDate: maps[i]['releaseDate'],
        voteAverage: maps[i]['voteAverage'],
        voteCount: maps[i]['voteCount'],
        popularity: maps[i]['popularity'],
        adult: maps[i]['adult'] == 1,
        genreIds: [], // genreIds are not stored in the database
        originalLanguage: maps[i]['originalLanguage'],
        video: maps[i]['video'] == 1,
      );
    });
  }

  Future<bool> isMovieInWatchlist(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'movies',
      where: 'id = ?',
      whereArgs: [id],
    );
    return maps.isNotEmpty;
  }
}
