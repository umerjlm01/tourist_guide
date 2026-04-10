import 'package:dartz/dartz.dart';
import '../../../core/error/failures.dart';
import '../../../domain/entities/user.dart';
import '../../../domain/repositories/auth_repository.dart';
import '../datasources/local/hive_local_datasource.dart';
import '../models/user_model.dart';

/// Mock implementation of [AuthRepository].
///
/// Simulates authentication with hardcoded credentials.
/// Replace with a real Dio-based implementation to connect to a live auth API.
class AuthRepositoryImpl implements AuthRepository {
  final AuthLocalDataSource _localDataSource;

  AuthRepositoryImpl({required AuthLocalDataSource localDataSource})
      : _localDataSource = localDataSource;

  // Simulated user database
  static const _mockUsers = [
    {
      'id': 'user_001',
      'name': 'Demo User',
      'email': 'demo@tourist.app',
      'password': 'Password1',
    },
  ];

  @override
  Future<Either<Failure, UserEntity>> login({
    required String email,
    required String password,
  }) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 800));

    final user = _mockUsers.where((u) =>
        u['email'] == email.trim().toLowerCase() &&
        u['password'] == password);

    if (user.isEmpty) {
      return const Left(
        AuthFailure(message: 'Invalid email or password. Try demo@tourist.app / Password1'),
      );
    }

    final userData = user.first;
    final mockToken = 'mock_jwt_token_${userData['id']}';

    await _localDataSource.saveAuthData(
      token: mockToken,
      userId: userData['id']!,
      userName: userData['name']!,
      userEmail: userData['email']!,
    );

    return Right(
      UserModel(
        id: userData['id']!,
        name: userData['name']!,
        email: userData['email']!,
        createdAt: DateTime(2024, 1, 1),
      ),
    );
  }

  @override
  Future<Either<Failure, UserEntity>> signup({
    required String name,
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 1000));

    // Check if email is already registered
    final exists = _mockUsers.any((u) => u['email'] == email.trim().toLowerCase());
    if (exists) {
      return const Left(AuthFailure(message: 'Email already registered'));
    }

    final newUser = UserModel(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      email: email.trim().toLowerCase(),
      createdAt: DateTime.now(),
    );

    await _localDataSource.saveAuthData(
      token: 'mock_jwt_token_${newUser.id}',
      userId: newUser.id,
      userName: newUser.name,
      userEmail: newUser.email,
    );

    return Right(newUser);
  }

  @override
  Future<Either<Failure, Unit>> logout() async {
    await _localDataSource.clearAuthData();
    return const Right(unit);
  }

  @override
  Future<Either<Failure, UserEntity?>> getCurrentUser() async {
    if (!_localDataSource.isAuthenticated()) return const Right(null);
    final data = _localDataSource.getUserData();
    if (data['id'] == null) return const Right(null);
    return Right(
      UserModel(
        id: data['id']!,
        name: data['name'] ?? 'User',
        email: data['email'] ?? '',
        createdAt: DateTime(2024, 1, 1),
      ),
    );
  }

  @override
  Future<bool> isAuthenticated() async {
    return _localDataSource.isAuthenticated();
  }
}
