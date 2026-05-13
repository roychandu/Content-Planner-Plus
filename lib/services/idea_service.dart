import 'dart:convert';

import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/idea_model.dart';
import 'auth_service.dart';

class IdeaService {
  final FirebaseDatabase _database = FirebaseDatabase.instance;
  final AuthService _authService = AuthService();
  static const String _ideasCacheKeyPrefix = 'cached_ideas_';

  String? get _userId => _authService.currentUser?.uid;
  String? get _cacheKey {
    final userId = _userId;
    if (userId == null) return null;
    return '$_ideasCacheKeyPrefix$userId';
  }

  DatabaseReference get _userRef {
    if (_userId == null) throw Exception('User not logged in');
    return _database.ref('users/$_userId');
  }

  DatabaseReference get _ideasRef => _userRef.child('ideas');
  DatabaseReference get _reusedIdeasRef => _userRef.child('reused_ideas');

  // Create or Update an Idea
  Future<void> saveIdea(Idea idea) async {
    try {
      if (idea.isReused) {
        await _reusedIdeasRef.child(idea.id).set(idea.toMap());
      } else {
        await _ideasRef.child(idea.id).set(idea.toMap());
      }
      await _tryUpsertCachedIdea(idea);
    } catch (e) {
      throw Exception('Failed to save idea: $e');
    }
  }

  // Get all ideas (combined)
  Stream<List<Idea>> getIdeasStream() async* {
    final cachedIdeas = await getCachedIdeas();
    yield cachedIdeas;

    await _keepIdeasSynced();

    try {
      await for (final event in _userRef.onValue) {
        final allIdeas = _parseIdeasFromUserData(event.snapshot.value);
        await _cacheIdeas(allIdeas);
        yield allIdeas;
      }
    } catch (e) {
      final fallbackIdeas = await getCachedIdeas();
      if (fallbackIdeas.isNotEmpty) {
        yield fallbackIdeas;
        return;
      }
      rethrow;
    }
  }

  // Delete an idea
  Future<void> deleteIdea(String ideaId) async {
    try {
      // Clean up from both possible locations
      await _ideasRef.child(ideaId).remove();
      await _reusedIdeasRef.child(ideaId).remove();
      await _tryRemoveCachedIdea(ideaId);
    } catch (e) {
      throw Exception('Failed to delete idea: $e');
    }
  }

  // Generate a new ID
  String generateNewId() {
    return _ideasRef.push().key ??
        DateTime.now().millisecondsSinceEpoch.toString();
  }

  Future<List<Idea>> getCachedIdeas() async {
    final cacheKey = _cacheKey;
    if (cacheKey == null) return [];

    final prefs = await SharedPreferences.getInstance();
    final cachedPayload = prefs.getString(cacheKey);
    if (cachedPayload == null || cachedPayload.isEmpty) return [];

    try {
      final decoded = jsonDecode(cachedPayload);
      if (decoded is! List) return [];

      final ideas = <Idea>[];
      for (final item in decoded) {
        if (item is! Map) continue;
        final map = Map<dynamic, dynamic>.from(item);
        final id = map['id']?.toString();
        if (id == null || id.isEmpty) continue;
        ideas.add(Idea.fromMap(map, id));
      }
      return _sortIdeas(ideas);
    } catch (_) {
      await prefs.remove(cacheKey);
      return [];
    }
  }

  Future<void> _keepIdeasSynced() async {
    if (kIsWeb) return;

    try {
      await _ideasRef.keepSynced(true);
      await _reusedIdeasRef.keepSynced(true);
    } catch (_) {}
  }

  Future<void> _cacheIdeas(List<Idea> ideas) async {
    final cacheKey = _cacheKey;
    if (cacheKey == null) return;

    final prefs = await SharedPreferences.getInstance();
    final payload = jsonEncode(
      _sortIdeas(ideas).map((idea) {
        return idea.toMap();
      }).toList(),
    );
    await prefs.setString(cacheKey, payload);
  }

  Future<void> _upsertCachedIdea(Idea idea) async {
    final ideas = await getCachedIdeas();
    final existingIndex = ideas.indexWhere((cached) => cached.id == idea.id);

    if (existingIndex == -1) {
      ideas.add(idea);
    } else {
      ideas[existingIndex] = idea;
    }

    await _cacheIdeas(ideas);
  }

  Future<void> _tryUpsertCachedIdea(Idea idea) async {
    try {
      await _upsertCachedIdea(idea);
    } catch (_) {
      return;
    }
  }

  Future<void> _removeCachedIdea(String ideaId) async {
    final ideas = await getCachedIdeas();
    ideas.removeWhere((idea) => idea.id == ideaId);
    await _cacheIdeas(ideas);
  }

  Future<void> _tryRemoveCachedIdea(String ideaId) async {
    try {
      await _removeCachedIdea(ideaId);
    } catch (_) {
      return;
    }
  }

  List<Idea> _parseIdeasFromUserData(Object? value) {
    if (value == null || value is! Map) return [];

    final dataMap = Map<dynamic, dynamic>.from(value);
    final allIdeas = <Idea>[];

    allIdeas.addAll(_parseIdeaBucket(dataMap['ideas']));
    allIdeas.addAll(_parseIdeaBucket(dataMap['reused_ideas']));

    return _sortIdeas(allIdeas);
  }

  List<Idea> _parseIdeaBucket(Object? value) {
    if (value == null || value is! Map) return [];

    final ideasMap = Map<dynamic, dynamic>.from(value);
    final ideas = <Idea>[];

    ideasMap.forEach((key, val) {
      if (val is Map) {
        ideas.add(Idea.fromMap(val, key.toString()));
      }
    });

    return ideas;
  }

  List<Idea> _sortIdeas(List<Idea> ideas) {
    return List<Idea>.from(ideas)
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }
}
