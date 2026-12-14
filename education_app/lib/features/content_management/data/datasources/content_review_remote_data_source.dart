import 'package:dio/dio.dart';
import 'package:education_app/core/constants/api_constants.dart';
import 'package:education_app/core/error/failures.dart';

abstract class ContentReviewRemoteDataSource {
  Future<void> reviewContent({
    required String contentType,
    required int contentId,
    required int status,
    String? note,
  });
}

class ContentReviewRemoteDataSourceImpl
    implements ContentReviewRemoteDataSource {
  final Dio client;

  ContentReviewRemoteDataSourceImpl({required this.client});

  @override
  Future<void> reviewContent({
    required String contentType,
    required int contentId,
    required int status,
    String? note,
  }) async {
    try {
      await client.put(
        ApiConstants.reviewContent(contentType, contentId),
        data: {
          'status': status,
          'note': note,
        },
      );
    } on DioException catch (e) {
      throw ServerFailure(_getErrorMessage(e));
    } on ServerFailure {
      rethrow;
    } catch (e) {
      throw ServerFailure('Error reviewing content: $e');
    }
  }

  String _getErrorMessage(DioException exception) {
    final responseData = exception.response?.data;

    if (responseData is Map) {
      final message =
          responseData['message'] ??
          responseData['title'] ??
          responseData['detail'];

      if (message is String && message.trim().isNotEmpty) {
        return message;
      }

      final errors = responseData['errors'];

      if (errors is Map) {
        final messages = errors.values
            .expand((value) => value is List ? value : [value])
            .whereType<String>()
            .toList();

        if (messages.isNotEmpty) {
          return messages.join('\n');
        }
      }
    }

    if (responseData is String && responseData.trim().isNotEmpty) {
      return responseData;
    }

    return exception.message ?? 'Server communication error';
  }
}
