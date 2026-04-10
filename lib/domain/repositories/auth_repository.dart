import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/user.dart';

/// Abstract contract for authentication repository.
abstract class AuthRepository {
  /// Logs in with email and password. Returns the authenticated [UserEntity].
  Future<Either<Failure, UserEntity>> login({
    required String email,
    required String password,
  });

  /// Creates a new account. Returns the created [UserEntity].
  Future<Either<Failure, UserEntity>> signup({
    required String name,
    required String email,
    required String password,
  });

  /// Logs out the current user and clears persisted tokens.
  Future<Either<Failure, Unit>> logout();

  /// Returns the currently logged-in user, or null if not authenticated.
  Future<Either<Failure, UserEntity?>> getCurrentUser();

  /// Returns true if a valid auth token is stored locally.
  Future<bool> isAuthenticated();
}
