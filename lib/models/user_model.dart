
import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String? photoUrl;
  final String role;
  final DateTime? createdAt;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.photoUrl,
    this.role = 'student',
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'photoUrl': photoUrl,
      'role': role,
      'createdAt': createdAt == null
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(createdAt!),
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    DateTime? date;

    final value = map['createdAt'];

    if (value is Timestamp) {
      date = value.toDate();
    } else if (value is DateTime) {
      date = value;
    }

    return UserModel(
      uid: map['uid']?.toString() ?? '',
      name: map['name']?.toString() ?? 'Student',
      email: map['email']?.toString() ?? '',
      photoUrl: map['photoUrl']?.toString(),
      role: map['role']?.toString() ?? 'student',
      createdAt: date,
    );
  }
}
