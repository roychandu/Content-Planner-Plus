import 'dart:async';
import 'dart:convert';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/idea_model.dart';

class LocalDatabaseService {
  static final LocalDatabaseService _instance = LocalDatabaseService._internal();
  static Database? _database;

  factory LocalDatabaseService() => _instance;

  LocalDatabaseService._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'content_planner_plus.db');

    final db = await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );

    // Run migration from SharedPreferences if needed
    await migrateFromSharedPreferences(db);

    return db;
  }

  Future<void> migrateFromSharedPreferences(Database db) async {
    final prefs = await SharedPreferences.getInstance();
    const migrationKey = 'sqlite_migration_v1_done';

    if (prefs.getBool(migrationKey) ?? false) {
      return;
    }

    // 1. Migrate User Profile
    final userId = prefs.getString('user_id');
    if (userId != null) {
      await db.insert(
        'user_profiles',
        {
          'userId': userId,
          'email': prefs.getString('user_email'),
          'name': prefs.getString('user_name'),
          'photoUrl': prefs.getString('user_photo'),
          'isPremiumMember': (prefs.getBool('isPremiumMember') ?? false) ? 1 : 0,
          'updatedAt': DateTime.now().toIso8601String(),
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }

    // 2. Migrate Business Info
    final businessName = prefs.getString('business_name');
    if (businessName != null) {
      await db.insert(
        'business_info',
        {
          'id': 'default',
          'name': businessName,
          'address': prefs.getString('business_address'),
          'phone': prefs.getString('business_phone'),
          'email': prefs.getString('business_email'),
          'logoPath': prefs.getString('business_logo'),
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }

    // 3. Migrate App Settings
    final keysToMigrate = [
      'app_theme',
      'app_language',
      'first_launch',
      'onboarding_completed',
      'business_setup_completed',
      'last_invoice_number',
      'invoice_counter',
      'default_tax_rate',
      'default_currency',
    ];

    for (final key in keysToMigrate) {
      final value = prefs.get(key);
      if (value != null) {
        await db.insert(
          'app_settings',
          {'key': key, 'value': value.toString()},
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
    }

    // Mark migration as done
    await prefs.setBool(migrationKey, true);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE ideas (
        id TEXT PRIMARY KEY,
        userId TEXT,
        title TEXT,
        text TEXT,
        voiceUrl TEXT,
        platform TEXT,
        contentType TEXT,
        status TEXT,
        createdAt TEXT,
        updatedAt TEXT,
        isReused INTEGER,
        originalIdeaId TEXT,
        metricsHistory TEXT,
        plannedDetails TEXT,
        tags TEXT,
        duration TEXT,
        language TEXT,
        checklist TEXT,
        thumbnailUrl TEXT,
        skipPerformanceUpdate INTEGER,
        postUrl TEXT
      )
    ''');
    
    await db.execute('''
      CREATE TABLE user_profiles (
        userId TEXT PRIMARY KEY,
        email TEXT,
        name TEXT,
        photoUrl TEXT,
        isPremiumMember INTEGER,
        updatedAt TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE business_info (
        id TEXT PRIMARY KEY,
        name TEXT,
        address TEXT,
        phone TEXT,
        email TEXT,
        logoPath TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE app_settings (
        key TEXT PRIMARY KEY,
        value TEXT
      )
    ''');
    
    await db.execute('CREATE INDEX idx_ideas_userId ON ideas(userId)');
    await db.execute('CREATE INDEX idx_ideas_updatedAt ON ideas(updatedAt)');
  }

  // --- Profile Methods ---

  Future<void> saveUserProfile(Map<String, dynamic> profile) async {
    final db = await database;
    final Map<String, dynamic> dbMap = Map<String, dynamic>.from(profile);
    
    // Convert boolean to integer for SQLite
    if (profile.containsKey('isPremiumMember')) {
      dbMap['isPremiumMember'] = profile['isPremiumMember'] == true ? 1 : 0;
    }
    
    await db.insert(
      'user_profiles',
      dbMap,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, dynamic>?> getUserProfile(String userId) async {
    final db = await database;
    final maps = await db.query(
      'user_profiles',
      where: 'userId = ?',
      whereArgs: [userId],
    );

    if (maps.isEmpty) return null;
    
    final Map<String, dynamic> profile = Map<String, dynamic>.from(maps.first);
    // Convert integer back to boolean
    profile['isPremiumMember'] = profile['isPremiumMember'] == 1;
    
    return profile;
  }

  Future<void> clearUserProfile(String userId) async {
    final db = await database;
    await db.delete(
      'user_profiles',
      where: 'userId = ?',
      whereArgs: [userId],
    );
  }

  // --- Business Info Methods ---

  Future<void> saveBusinessInfo(Map<String, dynamic> info) async {
    final db = await database;
    await db.insert(
      'business_info',
      {...info, 'id': 'default'},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, dynamic>?> getBusinessInfo() async {
    final db = await database;
    final maps = await db.query(
      'business_info',
      where: 'id = ?',
      whereArgs: ['default'],
    );

    if (maps.isEmpty) return null;
    return maps.first;
  }

  // --- App Settings Methods ---

  Future<void> setSetting(String key, String value) async {
    final db = await database;
    await db.insert(
      'app_settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String?> getSetting(String key) async {
    final db = await database;
    final maps = await db.query(
      'app_settings',
      where: 'key = ?',
      whereArgs: [key],
    );

    if (maps.isEmpty) return null;
    return maps.first['value'] as String?;
  }

  Future<void> removeSetting(String key) async {
    final db = await database;
    await db.delete(
      'app_settings',
      where: 'key = ?',
      whereArgs: [key],
    );
  }

  Future<void> clearAllSettings() async {
    final db = await database;
    await db.delete('app_settings');
  }

  // Convert Idea to Map for SQLite
  Map<String, dynamic> _toDbMap(Idea idea, String userId) {
    final map = idea.toMap();
    
    // Add userId for filtering
    map['userId'] = userId;
    
    // Convert boolean to integer
    map['isReused'] = idea.isReused ? 1 : 0;
    map['skipPerformanceUpdate'] = idea.skipPerformanceUpdate ? 1 : 0;
    
    // Convert lists and maps to JSON strings
    map['metricsHistory'] = idea.metricsHistory != null ? jsonEncode(idea.metricsHistory!.map((e) => e.toMap()).toList()) : null;
    map['plannedDetails'] = idea.plannedDetails != null ? jsonEncode(idea.plannedDetails!.toMap()) : null;
    map['tags'] = jsonEncode(idea.tags);
    map['checklist'] = jsonEncode(idea.checklist.map((e) => e.toMap()).toList());
    
    return map;
  }

  // Convert SQLite Map back to Idea
  Idea _fromDbMap(Map<String, dynamic> map) {
    final id = map['id'] as String;
    
    // Prepare map for Idea.fromMap
    final ideaMap = Map<String, dynamic>.from(map);
    
    // Convert integer back to boolean
    ideaMap['isReused'] = map['isReused'] == 1;
    ideaMap['skipPerformanceUpdate'] = map['skipPerformanceUpdate'] == 1;
    
    // Decode JSON strings back to lists/maps
    if (map['metricsHistory'] != null) {
      ideaMap['metricsHistory'] = jsonDecode(map['metricsHistory'] as String);
    }
    if (map['plannedDetails'] != null) {
      ideaMap['plannedDetails'] = jsonDecode(map['plannedDetails'] as String);
    }
    if (map['tags'] != null) {
      ideaMap['tags'] = jsonDecode(map['tags'] as String);
    }
    if (map['checklist'] != null) {
      ideaMap['checklist'] = jsonDecode(map['checklist'] as String);
    }
    
    return Idea.fromMap(ideaMap, id);
  }

  Future<void> saveIdea(Idea idea, String userId) async {
    final db = await database;
    await db.insert(
      'ideas',
      _toDbMap(idea, userId),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> saveIdeas(List<Idea> ideas, String userId) async {
    final db = await database;
    await db.transaction((txn) async {
      for (final idea in ideas) {
        await txn.insert(
          'ideas',
          _toDbMap(idea, userId),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  Future<List<Idea>> getIdeas(String userId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'ideas',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'updatedAt DESC',
    );

    return List.generate(maps.length, (i) {
      return _fromDbMap(maps[i]);
    });
  }

  Future<void> deleteIdea(String ideaId) async {
    final db = await database;
    await db.delete(
      'ideas',
      where: 'id = ?',
      whereArgs: [ideaId],
    );
  }

  Future<void> clearAllIdeas(String userId) async {
    final db = await database;
    await db.delete(
      'ideas',
      where: 'userId = ?',
      whereArgs: [userId],
    );
  }
}
