import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/app_user.dart';

/// Maps between Firestore's `users/{uid}` document shape and the domain
/// [AppUser] entity. See docs/ERD.md for the authoritative field list.
class AppUserModel extends AppUser {
  const AppUserModel({
    required super.uid,
    required super.fullName,
    required super.email,
    required super.authProvider,
    required super.createdAt,
    super.phoneNumber,
    super.photoUrl,
    super.onboardingCompleted,
  });

  factory AppUserModel.fromFirestore(Map<String, dynamic> data, String uid) {
    return AppUserModel(
      uid: uid,
      fullName: data['fullName'] as String? ?? '',
      email: data['email'] as String? ?? '',
      phoneNumber: data['phoneNumber'] as String?,
      photoUrl: data['photoUrl'] as String?,
      authProvider: AuthProvider.values.firstWhere(
        (e) => e.name == data['authProvider'],
        orElse: () => AuthProvider.email,
      ),
      onboardingCompleted: data['onboardingCompleted'] as bool? ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'fullName': fullName,
      'email': email,
      'phoneNumber': phoneNumber,
      'photoUrl': photoUrl,
      'authProvider': authProvider.name,
      'onboardingCompleted': onboardingCompleted,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory AppUserModel.fromEntity(AppUser user) => AppUserModel(
    uid: user.uid,
    fullName: user.fullName,
    email: user.email,
    phoneNumber: user.phoneNumber,
    photoUrl: user.photoUrl,
    authProvider: user.authProvider,
    onboardingCompleted: user.onboardingCompleted,
    createdAt: user.createdAt,
  );
}
