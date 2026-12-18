import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:techhub_app/core/network/auth_models.dart';

part 'auth_user.freezed.dart';

/// Domain entity representing the authenticated TechHub+ user.
@freezed
abstract class AuthUser with _$AuthUser {
  const factory AuthUser({
    required String id,
    required String email,
    required String fullName,
    required String role,
    required bool isActive,
    required bool isPremium,
    DateTime? lastLoginAt,
    required DateTime createdAt,
  }) = _AuthUser;

  factory AuthUser.fromDto(UserPublicDto dto) => AuthUser(
    id: dto.id,
    email: dto.email,
    fullName: dto.fullName,
    role: dto.role,
    isActive: dto.isActive,
    isPremium: dto.isPremium,
    lastLoginAt: dto.lastLoginAt,
    createdAt: dto.createdAt,
  );
}
