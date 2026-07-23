import 'package:equatable/equatable.dart';

enum AuthProvider { email, google }

/// Domain-level user — deliberately independent of `firebase_auth`'s `User`
/// so the rest of the app never imports Firebase types directly.
class AppUser extends Equatable {
  const AppUser({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.authProvider,
    required this.createdAt,
    this.phoneNumber,
    this.photoUrl,
    this.onboardingCompleted = false,
  });

  final String uid;
  final String fullName;
  final String email;
  final String? phoneNumber;
  final String? photoUrl;
  final AuthProvider authProvider;
  final bool onboardingCompleted;
  final DateTime createdAt;

  AppUser copyWith({
    String? fullName,
    String? phoneNumber,
    String? photoUrl,
    bool? onboardingCompleted,
  }) {
    return AppUser(
      uid: uid,
      fullName: fullName ?? this.fullName,
      email: email,
      authProvider: authProvider,
      createdAt: createdAt,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      photoUrl: photoUrl ?? this.photoUrl,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    );
  }

  @override
  List<Object?> get props => [
    uid,
    fullName,
    email,
    phoneNumber,
    photoUrl,
    authProvider,
    onboardingCompleted,
    createdAt,
  ];
}
