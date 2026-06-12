import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class Report {
  final int? id;
  final String title;
  final String description;
  final double latitude;
  final double longitude;
  final String? imagePath;
  final DateTime createdAt;

  Report({
    this.id,
    required this.title,
    required this.description,
    required this.latitude,
    required this.longitude,
    this.imagePath,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'description': description,
        'latitude': latitude,
        'longitude': longitude,
        'imagePath': imagePath,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Report.fromMap(Map<String, dynamic> map) => Report(
        id: map['id'],
        title: map['title'],
        description: map['description'],
        latitude: map['latitude'],
        longitude: map['longitude'],
        imagePath: map['imagePath'],
        createdAt: DateTime.parse(map['createdAt']),
      );
}

class DatabaseHelper {
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  static Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'lapangan.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE reports(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            description TEXT NOT NULL,
            latitude REAL NOT NULL,
            longitude REAL NOT NULL,
            imagePath TEXT,
            createdAt TEXT NOT NULL
          )
        ''');
      },
    );
  }

  static Future<int> insertReport(Report report) async {
    final db = await database;
    return await db.insert('reports', report.toMap());
  }

  static Future<List<Report>> getAllReports() async {
    final db = await database;
    final maps = await db.query('reports', orderBy: 'createdAt DESC');
    return maps.map((m) => Report.fromMap(m)).toList();
  }

  static Future<int> deleteReport(int id) async {
    final db = await database;
    return await db.delete('reports', where: 'id = ?', whereArgs: [id]);
  }
}