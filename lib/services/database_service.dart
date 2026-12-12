
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_model.dart';

class DatabaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  Future<void> saveUser(UserModel user) async {
    await _users.doc(user.uid).set(
      {
        ...user.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<UserModel?> getUser(String uid) async {
    final document = await _users.doc(uid).get();

    if (!document.exists || document.data() == null) {
      return null;
    }

    return UserModel.fromMap(document.data()!);
  }

  Future<void> updateUserProfile({
    required String uid,
    String? name,
    String? photoUrl,
  }) async {
    final Map<String, dynamic> updates = {
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (name != null) {
      if (name.trim().isEmpty) {
        throw ArgumentError('Name cannot be empty.');
      }
      updates['name'] = name.trim();
    }

    if (photoUrl != null) {
      updates['photoUrl'] = photoUrl;
    }

    await _users.doc(uid).update(updates);
  }

  Future<void> clearProfilePhoto(String uid) async {
    await _users.doc(uid).update({
      'photoUrl': FieldValue.delete(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  CollectionReference<Map<String, dynamic>> _chatMessages(String uid) =>
      _users.doc(uid).collection('chatMessages');

  Future<void> saveChatMessage({
    required String uid,
    required String role,
    required String message,
  }) async {
    if (message.trim().isEmpty) return;

    await _chatMessages(uid).add({
      'role': role,
      'message': message.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> chatMessagesStream(
      String uid) {
    return _chatMessages(uid).orderBy('createdAt').snapshots();
  }

  Future<void> clearChatHistory(String uid) async {
    final messages = await _chatMessages(uid).get();
    final batch = _firestore.batch();

    for (final document in messages.docs) {
      batch.delete(document.reference);
    }

    await batch.commit();
  }

  CollectionReference<Map<String, dynamic>> _notes(String uid) =>
      _users.doc(uid).collection('notes');

  Future<String> saveNote({
    required String uid,
    required String title,
    required String content,
  }) async {
    final document = await _notes(uid).add({
      'title': title.trim(),
      'content': content.trim(),
      'isBookmarked': true,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return document.id;
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> notesStream(String uid) {
    return _notes(uid)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<void> updateNote({
    required String uid,
    required String noteId,
    required String title,
    required String content,
  }) async {
    await _notes(uid).doc(noteId).update({
      'title': title.trim(),
      'content': content.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteNote({
    required String uid,
    required String noteId,
  }) async {
    await _notes(uid).doc(noteId).delete();
  }

  Future<void> toggleBookmark({
    required String uid,
    required String noteId,
    required bool isBookmarked,
  }) async {
    await _notes(uid).doc(noteId).update({
      'isBookmarked': isBookmarked,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  CollectionReference<Map<String, dynamic>> _quizResults(String uid) =>
      _users.doc(uid).collection('quizResults');

  Future<void> saveQuizResult({
    required String uid,
    required String topic,
    required int score,
    required int total,
    required double percentage,
  }) async {
    await _quizResults(uid).add({
      'topic': topic,
      'score': score,
      'total': total,
      'percentage': percentage,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> quizResultsStream(
      String uid) {
    return _quizResults(uid)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  CollectionReference<Map<String, dynamic>> _tasks(String uid) =>
      _users.doc(uid).collection('tasks');

  Future<String> saveTask({
    required String uid,
    required String title,
    required DateTime dueAt,
  }) async {
    final document = await _tasks(uid).add({
      'title': title.trim(),
      'isCompleted': false,
      'dueAt': Timestamp.fromDate(dueAt),
      'createdAt': FieldValue.serverTimestamp(),
    });

    return document.id;
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> tasksStream(String uid) {
    return _tasks(uid).orderBy('dueAt').snapshots();
  }

  Future<void> updateTaskStatus({
    required String uid,
    required String taskId,
    required bool isCompleted,
  }) async {
    await _tasks(uid).doc(taskId).update({
      'isCompleted': isCompleted,
    });
  }

  Future<void> deleteTask({
    required String uid,
    required String taskId,
  }) async {
    await _tasks(uid).doc(taskId).delete();
  }
}
