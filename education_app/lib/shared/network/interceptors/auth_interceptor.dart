import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:education_app/core/constants/api_constants.dart';
import 'package:education_app/core/constants/storage_constants.dart';
import 'package:education_app/shared/storage/shared_preferences_service.dart';
import 'package:education_app/injection_container.dart';

import '../browser_credentials.dart'
    if (dart.library.js_interop) '../browser_credentials_web.dart';

class AuthInterceptor extends Interceptor {
  void Function()? onSessionExpired;

  bool _isRefreshing = false;
  bool _sessionExpired = false;

  final List<_RetryRequest> _pendingRequests = [];

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final prefs = getIt<SharedPreferencesService>();
    final token = prefs.getString(StorageConstants.accessToken);

    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode != 401) {
      handler.next(err);
      return;
    }

    final isRefreshRequest = err.requestOptions.path.contains(
      ApiConstants.refreshToken,
    );

    if (isRefreshRequest) {
      await _doLogout();
      handler.next(err);
      return;
    }

    if (_isRefreshing) {
      _pendingRequests.add(_RetryRequest(err, handler));
      return;
    }

    _isRefreshing = true;
    _sessionExpired = false;

    String? retryToken;

    try {
      final prefs = getIt<SharedPreferencesService>();
      final storedRefreshToken = prefs.getString(StorageConstants.refreshToken);

      if (storedRefreshToken == null || storedRefreshToken.isEmpty) {
        _sessionExpired = true;
        await _doLogout();
        handler.next(err);
        return;
      }

      final refreshDio = Dio(
        BaseOptions(
          baseUrl: ApiConstants.baseUrl,
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );

      Response<dynamic> refreshResponse;

      try {
        enableBrowserCredentials(refreshDio);

        refreshResponse = await refreshDio.post(
          ApiConstants.refreshToken,
          data: jsonEncode(storedRefreshToken),
        );
      } catch (refreshError) {
        if (_isInvalidRefreshError(refreshError)) {
          _sessionExpired = true;
          await _doLogout();
        }

        handler.next(err);
        return;
      } finally {
        refreshDio.close(force: true);
      }

      final responseData = refreshResponse.data;

      if (responseData is! Map) {
        handler.next(err);
        return;
      }

      final data = Map<String, dynamic>.from(responseData);

      final newAccessToken = data['accessToken']?.toString();
      final newRefreshToken = data['refreshToken']?.toString();

      if (newAccessToken == null ||
          newAccessToken.isEmpty ||
          newRefreshToken == null ||
          newRefreshToken.isEmpty) {
        handler.next(err);
        return;
      }

      await prefs.setString(StorageConstants.accessToken, newAccessToken);

      await prefs.setString(StorageConstants.refreshToken, newRefreshToken);

      retryToken = newAccessToken;

      try {
        final retryResponse = await _retryRequest(
          err.requestOptions,
          newAccessToken,
        );

        handler.resolve(retryResponse);
      } catch (retryError) {
        final dioError = _toDioException(retryError, err.requestOptions);

        if (dioError.response?.statusCode == 401) {
          _sessionExpired = true;
          await _doLogout();
        }

        handler.reject(dioError);
      }
    } catch (_) {
      handler.next(err);
    } finally {
      try {
        await _completePendingRequests(retryToken);
      } finally {
        _isRefreshing = false;
      }
    }
  }

  bool _isInvalidRefreshError(Object error) {
    if (error is! DioException) return false;

    final statusCode = error.response?.statusCode;

    return statusCode == 400 || statusCode == 401 || statusCode == 403;
  }

  Future<void> _completePendingRequests(String? token) async {
    while (_pendingRequests.isNotEmpty) {
      final pendingBatch = List<_RetryRequest>.from(_pendingRequests);
      _pendingRequests.clear();

      for (final pending in pendingBatch) {
        if (token == null || _sessionExpired) {
          pending.handler.next(pending.error);
          continue;
        }

        try {
          final response = await _retryRequest(
            pending.error.requestOptions,
            token,
          );

          pending.handler.resolve(response);
        } catch (error) {
          final dioError = _toDioException(error, pending.error.requestOptions);

          if (dioError.response?.statusCode == 401 && !_sessionExpired) {
            _sessionExpired = true;
            await _doLogout();
          }

          pending.handler.reject(dioError);
        }
      }
    }
  }

  DioException _toDioException(Object error, RequestOptions options) {
    if (error is DioException) return error;

    return DioException(requestOptions: options, error: error);
  }

  Future<Response<dynamic>> _retryRequest(
    RequestOptions options,
    String token,
  ) async {
    final retryDio = Dio(
      BaseOptions(
        baseUrl: options.baseUrl,
        connectTimeout: options.connectTimeout,
        sendTimeout: options.sendTimeout,
        receiveTimeout: options.receiveTimeout,
      ),
    );

    try {
      enableBrowserCredentials(retryDio);

      return await retryDio.request<dynamic>(
        options.path,
        data: options.data,
        queryParameters: options.queryParameters,
        cancelToken: options.cancelToken,
        options: Options(
          method: options.method,
          headers: {...options.headers, 'Authorization': 'Bearer $token'},
          responseType: options.responseType,
          contentType: options.contentType,
          receiveDataWhenStatusError: options.receiveDataWhenStatusError,
          followRedirects: options.followRedirects,
          validateStatus: options.validateStatus,
          receiveTimeout: options.receiveTimeout,
          sendTimeout: options.sendTimeout,
          extra: options.extra,
        ),
      );
    } finally {
      retryDio.close(force: true);
    }
  }

  Future<void> _doLogout() async {
    final prefs = getIt<SharedPreferencesService>();

    await prefs.remove(StorageConstants.accessToken);
    await prefs.remove(StorageConstants.refreshToken);
    await prefs.remove(StorageConstants.userId);
    await prefs.remove(StorageConstants.phoneNumber);

    onSessionExpired?.call();
  }
}

class _RetryRequest {
  final DioException error;
  final ErrorInterceptorHandler handler;

  _RetryRequest(this.error, this.handler);
}
