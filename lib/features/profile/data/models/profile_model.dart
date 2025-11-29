import 'dart:convert';

import 'package:dartz/dartz.dart';

import '../../../../core/errors/error.dart';
import '../../domain/entities/profile_entity.dart';

class MyUserModel {
  final String? id;
  final String? name;
  final String? email;
  final String? phoneNumber;
  final String? profilePicUrl;
  final String? profilePicLocalPath; // NEW FIELD
  final List<String>? greenFlags;
  final List<String>? redFlags;
  final bool downloaded;

  const MyUserModel({
    this.id,
    this.name,
    this.email,
    this.phoneNumber,
    this.profilePicUrl,
    this.profilePicLocalPath, // NEW FIELD
    this.greenFlags,
    this.redFlags,
    this.downloaded = false,
  });

  // ---------- copyWith ----------
  MyUserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phoneNumber,
    String? profilePicUrl,
    String? profilePicLocalPath, // NEW FIELD
    List<String>? greenFlags,
    List<String>? redFlags,
    bool? downloaded,
  }) => MyUserModel(
    id: id ?? this.id,
    name: name ?? this.name,
    email: email ?? this.email,
    phoneNumber: phoneNumber ?? this.phoneNumber,
    profilePicUrl: profilePicUrl ?? this.profilePicUrl,
    profilePicLocalPath: profilePicLocalPath ?? this.profilePicLocalPath,
    // NEW
    greenFlags: greenFlags ?? this.greenFlags,
    redFlags: redFlags ?? this.redFlags,
    downloaded: downloaded ?? this.downloaded,
  );

  // ---------- validation ----------
  MyError? validate() {
    final errors = <String>[];

    if ((id?.trim().isEmpty ?? true)) errors.add('User ID is required');
    if ((name?.trim().isEmpty ?? true)) errors.add('Name is required');
    if ((email?.trim().isEmpty ?? true)) errors.add('Email is required');

    if (email != null && email!.isNotEmpty && !email!.contains('@')) {
      errors.add('Invalid email format');
    }

    if (errors.isNotEmpty) return MyError(errors.join('; '));
    return null;
  }

  // ---------- JSON (for local SQLite) ----------
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'phone_number': phoneNumber,
    'profile_pic_url': profilePicUrl,
    'profile_pic_local_path': profilePicLocalPath, // NEW
    'green_flags': _listToJson(greenFlags),
    'red_flags': _listToJson(redFlags),
    'downloaded': downloaded ? 'true' : 'false',
  };

  factory MyUserModel.fromJson(Map<String, dynamic> json) {
    return MyUserModel(
      id: json['id'] as String?,
      name: json['name'] as String?,
      email: json['email'] as String?,
      phoneNumber: json['phone_number'] as String?,
      profilePicUrl: json['profile_pic_url'] as String?,
      profilePicLocalPath: json['profile_pic_local_path'] as String?,
      // NEW
      greenFlags: _jsonToList(json['green_flags']),
      redFlags: _jsonToList(json['red_flags']),
      downloaded: (json['downloaded'] as String?) == 'true',
    );
  }

  // ---------- Firestore (different field names) ----------
  Map<String, dynamic> toFirestore() => {
    'name': name,
    'email': email,
    'phone_number': phoneNumber,
    'profile_pic_url': profilePicUrl,
    // NOTE: We don't store local path in Firestore (it's device-specific)
    'green_flags': greenFlags ?? [],
    'red_flags': redFlags ?? [],
    'updated_at': DateTime.now().toIso8601String(),
  };

  factory MyUserModel.fromFirestore(String id, Map<String, dynamic> doc) {
    return MyUserModel(
      id: id,
      name: doc['name'] as String?,
      email: doc['email'] as String?,
      phoneNumber: doc['phone_number'] as String?,
      profilePicUrl: doc['profile_pic_url'] as String?,
      profilePicLocalPath: null,
      // Local path not stored in Firestore
      greenFlags: (doc['green_flags'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList(),
      redFlags: (doc['red_flags'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList(),
      downloaded: true, // Firestore data is considered downloaded
    );
  }

  // ---------- toEntitySafe ----------
  Either<MyError, MyUserEntity> toEntitySafe() {
    final error = validate();
    if (error != null) return Left(error);

    return Right(
      MyUserEntity(
        id: id!,
        name: name!,
        email: email!,
        phoneNumber: phoneNumber,
        profilePicUrl: profilePicUrl,
        profilePicLocalPath: profilePicLocalPath,
        // NEW
        greenFlags: greenFlags ?? [],
        redFlags: redFlags ?? [],
        downloaded: downloaded,
      ),
    );
  }

  // ---------- fromEntity ----------
  factory MyUserModel.fromEntity(MyUserEntity e) => MyUserModel(
    id: e.id,
    name: e.name,
    email: e.email,
    phoneNumber: e.phoneNumber,
    profilePicUrl: e.profilePicUrl,
    profilePicLocalPath: e.profilePicLocalPath,
    // NEW
    greenFlags: e.greenFlags,
    redFlags: e.redFlags,
    downloaded: e.downloaded,
  );

  // ---------- helpers ----------
  static String _listToJson(List<String>? list) {
    if (list == null || list.isEmpty) return '[]';
    return jsonEncode(list);
  }

  static List<String>? _jsonToList(dynamic v) {
    if (v == null) return null;
    if (v is String) {
      if (v.trim().isEmpty || v == '[]') return [];
      try {
        final decoded = jsonDecode(v);
        if (decoded is List) {
          return decoded.map((e) => e.toString()).toList();
        }
      } catch (_) {}
    }
    if (v is List) {
      return v.map((e) => e.toString()).toList();
    }
    return null;
  }
}
