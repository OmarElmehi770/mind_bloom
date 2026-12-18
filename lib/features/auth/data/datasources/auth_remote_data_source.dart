import 'package:uuid/uuid.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/mock/mock_database.dart';
import '../../../../core/mock/mock_latency.dart';
import '../models/user_model.dart';

/// Remote auth API contract (to be backed by Dio later).
abstract interface class AuthRemoteDataSource {
  Future<AuthResponseModel> login(String email, String password);
  Future<AuthResponseModel> register(String fullName, String email, String password);
  Future<UserModel> me(String token);
  Future<void> sendPasswordReset(String email);
  Future<void> logout(String token);
}

/// Mock implementation backed by [MockDatabase].
class MockAuthRemoteDataSource implements AuthRemoteDataSource {
  MockAuthRemoteDataSource(this._db, this._latency, {this.uuid = const Uuid()});

  final MockDatabase _db;
  final MockLatency _latency;
  final Uuid uuid;

  static const _table = 'users';

  @override
  Future<AuthResponseModel> login(String email, String password) async {
    await _latency();
    final matches = _db.where(_table, (u) => u['email'] == email);
    if (matches.isEmpty || matches.first['password'] != password) {
      throw const AuthException('That email and password don\'t match our records.');
    }
    return _respond(matches.first);
  }

  @override
  Future<AuthResponseModel> register(String fullName, String email, String password) async {
    await _latency();
    if (_db.where(_table, (u) => u['email'] == email).isNotEmpty) {
      throw const AuthException('An account with this email already exists. Try logging in.');
    }
    final row = await _db.insert(_table, {
      'id': 'u_${uuid.v4()}',
      'fullName': fullName,
      'email': email,
      // Mock-only: the real backend hashes passwords (NFR-04).
      'password': password,
      'phone': null,
      'createdAt': DateTime.now().toUtc().toIso8601String(),
    });
    return _respond(row);
  }

  @override
  Future<UserModel> me(String token) async {
    final userId = _userIdFromToken(token);
    final row = userId == null ? null : _db.findById(_table, userId);
    if (row == null) throw const AuthException('Your session has expired. Please log in again.');
    return UserModel.fromJson(row);
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    await _latency();
    // Always succeed to avoid leaking which emails are registered.
  }

  @override
  Future<void> logout(String token) async {
    await _latency();
  }

  AuthResponseModel _respond(JsonMap row) => AuthResponseModel(
        token: 'mock.${row['id']}.${uuid.v4()}',
        user: UserModel.fromJson(row),
      );

  String? _userIdFromToken(String token) {
    final parts = token.split('.');
    return parts.length == 3 && parts.first == 'mock' ? parts[1] : null;
  }
}
