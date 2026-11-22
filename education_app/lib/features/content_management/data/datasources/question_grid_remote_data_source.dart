import 'package:dio/dio.dart';
import 'package:education_app/core/constants/api_constants.dart';
import 'package:education_app/core/error/failures.dart';
import 'package:education_app/features/content_management/data/models/question_grid_query_model.dart';
import 'package:education_app/features/content_management/data/models/question_grid_response_model.dart';

abstract class QuestionGridRemoteDataSource {
  Future<QuestionGridResponseModel> getQuestions(QuestionGridQueryModel query);
}

class QuestionGridRemoteDataSourceImpl implements QuestionGridRemoteDataSource {
  final Dio client;

  QuestionGridRemoteDataSourceImpl({required this.client});

  @override
  Future<QuestionGridResponseModel> getQuestions(
    QuestionGridQueryModel query,
  ) async {
    try {
      final response = await client.get(
        ApiConstants.questionsGrid,
        queryParameters: query.toQueryParameters(),
      );

      final data = Map<String, dynamic>.from(response.data as Map);

      return QuestionGridResponseModel.fromJson(data);
    } on DioException catch (e) {
      throw ServerFailure(_getErrorMessage(e));
    } on ServerFailure {
      rethrow;
    } catch (e) {
      throw ServerFailure('Error loading questions: $e');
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
