import 'package:firebase_database/firebase_database.dart';
import '../models/idea_model.dart';
import 'auth_service.dart';

class IdeaService {
  final FirebaseDatabase _database = FirebaseDatabase.instance;
  final AuthService _authService = AuthService();

  String? get _userId => _authService.currentUser?.uid;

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
    } catch (e) {
      throw Exception('Failed to save idea: $e');
    }
  }

  // Get all ideas (combined)
  Stream<List<Idea>> getIdeasStream() {
    return _userRef.onValue.map((event) {
      final Object? value = event.snapshot.value;
      if (value == null || value is! Map) return [];

      final dataMap = Map<String, dynamic>.from(value);
      final List<Idea> allIdeas = [];

      // Parse original ideas
      if (dataMap.containsKey('ideas')) {
        final ideasMap = Map<dynamic, dynamic>.from(dataMap['ideas'] as Map);
        ideasMap.forEach((key, val) {
          if (val is Map) {
            allIdeas.add(Idea.fromMap(val, key.toString()));
          }
        });
      }

      // Parse reused ideas
      if (dataMap.containsKey('reused_ideas')) {
        final reusedMap = Map<dynamic, dynamic>.from(
          dataMap['reused_ideas'] as Map,
        );
        reusedMap.forEach((key, val) {
          if (val is Map) {
            allIdeas.add(Idea.fromMap(val, key.toString()));
          }
        });
      }

      return allIdeas..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    });
  }

  // Delete an idea
  Future<void> deleteIdea(String ideaId) async {
    try {
      // Clean up from both possible locations
      await _ideasRef.child(ideaId).remove();
      await _reusedIdeasRef.child(ideaId).remove();
    } catch (e) {
      throw Exception('Failed to delete idea: $e');
    }
  }

  // Generate a new ID
  String generateNewId() {
    return _ideasRef.push().key ??
        DateTime.now().millisecondsSinceEpoch.toString();
  }
}
