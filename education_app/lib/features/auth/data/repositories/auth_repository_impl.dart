import 'dart:convert';

import 'package:education_app/core/constants/storage_constants.dart';
import 'package:education_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:education_app/features/auth/domain/entities/user.dart';
import 'package:education_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:education_app/shared/storage/shared_preferences_service.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final SharedPreferencesService prefsService;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.prefsService,
  });

  @override
  Future<String> sendOtp(String phoneNumber) async {
    return remoteDataSource.sendOtp(phoneNumber);
  }

  @override
  Future<User> verifyOtp(String phoneNumber, String otp) async {
    final userModel = await remoteDataSource.verifyOtp(phoneNumber, otp);

    await prefsService.setString(
      StorageConstants.accessToken,
      userModel.accessToken,
    );
    await prefsService.setString(
      StorageConstants.refreshToken,
      userModel.refreshToken,
    );
    await prefsService.setInt(StorageConstants.userId, userModel.id);
    await prefsService.setString(
      StorageConstants.phoneNumber,
      userModel.phoneNumber,
    );

    return userModel;
  }

  @override
  Future<User> refreshToken(String refreshToken) async {
    final userModel = await remoteDataSource.refreshToken(refreshToken);

    await _saveTokens(userModel.accessToken, userModel.refreshToken);
    await prefsService.setInt(StorageConstants.userId, userModel.id);
    await prefsService.setString(
      StorageConstants.phoneNumber,
      userModel.phoneNumber,
    );

    return userModel;
  }

  Future<void> _saveTokens(String accessToken, String refreshToken) async {
    await prefsService.setString(StorageConstants.accessToken, accessToken);
    await prefsService.setString(StorageConstants.refreshToken, refreshToken);
  }

  @override
  Future<void> logout() async {
    await prefsService.remove(StorageConstants.accessToken);
    await prefsService.remove(StorageConstants.refreshToken);
    await prefsService.remove(StorageConstants.userId);
    await prefsService.remove(StorageConstants.phoneNumber);
  }

  bool _isAccessTokenExpired(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return true;

      final normalized = base64Url.normalize(parts[1]);
      final payload = json.decode(
        utf8.decode(base64Url.decode(normalized)),
      );

      if (payload is! Map<String, dynamic>) return true;

      final exp = payload['exp'];
      if (exp is! num) return true;

      final expiry = DateTime.fromMillisecondsSinceEpoch(
        exp.toInt() * 1000,
      );

      return !expiry.isAfter(DateTime.now());
    } catch (_) {
      return true;
    }
  }

  @override
  Future<User?> checkAuthStatus() async {
    var accessToken = prefsService.getString(StorageConstants.accessToken);
    final storedRefreshToken =
        prefsService.getString(StorageConstants.refreshToken);

    if (accessToken == null || accessToken.isEmpty ||
        _isAccessTokenExpired(accessToken)) {
      if (storedRefreshToken == null || storedRefreshToken.isEmpty) {
        await logout();
        return null;
      }

      try {
        final refreshedUser =
            await remoteDataSource.refreshToken(storedRefreshToken);

        if (refreshedUser.accessToken.isEmpty ||
            refreshedUser.refreshToken.isEmpty) {
          return null;
        }

        await _saveTokens(
          refreshedUser.accessToken,
          refreshedUser.refreshToken,
        );
        await prefsService.setInt(
          StorageConstants.userId,
          refreshedUser.id,
        );
        await prefsService.setString(
          StorageConstants.phoneNumber,
          refreshedUser.phoneNumber,
        );

        accessToken = refreshedUser.accessToken;
      } catch (_) {
        // خطای شبکه نباید باعث حذف توکن‌های ذخیره‌شده شود.
        return null;
      }
    }

    try {
      final session = await remoteDataSource.getSession();

      if (session['authenticated'] != true) {
        await logout();
        return null;
      }

      final rawUserId = session['userId'];
      final userId = rawUserId is int
          ? rawUserId
          : int.tryParse(rawUserId?.toString() ?? '');

      if (userId == null) {
        await logout();
        return null;
      }

      final rawRoles = session['roles'];
      final roles = rawRoles is List
          ? rawRoles.map((role) => role.toString()).toList()
          : <String>[];

      final sessionPhone = session['phoneNumber']?.toString();
      final storedPhone =
          prefsService.getString(StorageConstants.phoneNumber);

      final phoneNumber =
          (sessionPhone != null && sessionPhone.isNotEmpty)
              ? sessionPhone
              : (storedPhone ?? '');

      await prefsService.setInt(StorageConstants.userId, userId);
      await prefsService.setString(
        StorageConstants.phoneNumber,
        phoneNumber,
      );

      return User(
        id: userId,
        phoneNumber: phoneNumber,
        roles: roles,
      );
    } catch (_) {
      // خطای موقت Session نباید اطلاعات ورود را پاک کند.
      return null;
    }
  }
}
