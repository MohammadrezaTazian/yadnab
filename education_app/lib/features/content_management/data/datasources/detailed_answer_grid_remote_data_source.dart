import 'package:dio/dio.dart';
import 'package:education_app/core/constants/api_constants.dart';
import 'package:education_app/core/error/failures.dart';
import 'package:education_app/features/content_management/data/models/detailed_answer_grid_query_model.dart';
import 'package:education_app/features/content_management/data/models/detailed_answer_grid_response_model.dart';

abstract class DetailedAnswerGridRemoteDataSource {
  Future<DetailedAnswerGridResponseModel> getDetailedAnswers(
    DetailedAnswerGridQueryModel query,
  );
}

class DetailedAnswerGridRemoteDataSourceImpl
    implements DetailedAnswerGridRemoteDataSource {
  final Dio client;

  DetailedAnswerGridRemoteDataSourceImpl({required this.client});

  @override
  Future<DetailedAnswerGridResponseModel> getDetailedAnswers(
    DetailedAnswerGridQueryModel query,
  ) async {
    try {
      final response = await client.get(
        ApiConstants.detailedAnswersGrid,
        queryParameters: query.toQueryParameters(),
      );

      final data = Map<String, dynamic>.from(response.data as Map);

      return DetailedAnswerGridResponseModel.fromJson(data);
    } on DioException catch (e) {
      throw ServerFailure(_getErrorMessage(e));
    } on ServerFailure {
      rethrow;
    } catch (e) {
      throw ServerFailure('Error loading detailed answers: $e');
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
