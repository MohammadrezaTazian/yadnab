import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:education_app/core/constants/api_constants.dart';
import 'package:education_app/core/error/failures.dart';
import 'package:education_app/features/content_management/data/models/content_file_upload.dart';
import 'package:education_app/features/content_management/data/models/difficulty_level_model.dart';
import 'package:education_app/features/content_management/data/models/entity_search_result_model.dart';
import 'package:education_app/features/content_management/data/models/question_detail_model.dart';

abstract class ContentManagementRemoteDataSource {
  Future<List<DifficultyLevelModel>> getDifficultyLevels();

  Future<List<EntitySearchResultModel>> searchEntities(
    int entityTypeId,
    String? searchText,
  );
  Future<QuestionDetailModel> getQuestionById(int questionId);
  Future<int> createQuestion(
    Map<String, dynamic> data,
    List<ContentFileUpload> files,
  );

  Future<int> createDetailedAnswer(
    int questionId,
    Map<String, dynamic> data,
    List<ContentFileUpload> files,
  );

  Future<int> createEducationContent(
    Map<String, dynamic> data,
    List<ContentFileUpload> files,
  );

  Future<void> updateQuestion(
    int questionId,
    Map<String, dynamic> data,
    List<ContentFileUpload> files,
  );

  Future<void> updateDetailedAnswer(
    int detailedAnswerId,
    Map<String, dynamic> data,
    List<ContentFileUpload> files,
  );

  Future<void> updateEducationContent(
    int educationContentId,
    Map<String, dynamic> data,
    List<ContentFileUpload> files,
  );
}

class ContentManagementRemoteDataSourceImpl
    implements ContentManagementRemoteDataSource {
  final Dio client;

  ContentManagementRemoteDataSourceImpl({required this.client});

  @override
  Future<List<DifficultyLevelModel>> getDifficultyLevels() async {
    try {
      final response = await client.get(ApiConstants.difficultyLevels);
      final data = response.data as List<dynamic>;

      return data
          .map(
            (item) =>
                DifficultyLevelModel.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    } on DioException catch (e) {
      throw ServerFailure(_getErrorMessage(e));
    } catch (e) {
      throw ServerFailure('خطا در دریافت سطح دشواری: $e');
    }
  }

  @override
  Future<List<EntitySearchResultModel>> searchEntities(
    int entityTypeId,
    String? searchText,
  ) async {
    try {
      final response = await client.get(
        ApiConstants.contentSearch,
        queryParameters: {
          'entityTypeId': entityTypeId,
          'searchText': searchText,
        },
      );

      final data = response.data as List<dynamic>;
      return data
          .map(
            (item) =>
                EntitySearchResultModel.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    } on DioException catch (e) {
      throw ServerFailure(_getErrorMessage(e));
    } catch (e) {
      throw ServerFailure('خطا در جست‌وجوی محتوا: $e');
    }
  }

  @override
  Future<QuestionDetailModel> getQuestionById(int questionId) async {
    try {
      final response = await client.get(
        ApiConstants.getQuestionById(questionId),
      );

      final data = Map<String, dynamic>.from(response.data as Map);

      return QuestionDetailModel.fromJson(data);
    } on DioException catch (e) {
      throw ServerFailure(_getErrorMessage(e));
    } catch (e) {
      throw ServerFailure('خطا در دریافت اطلاعات سؤال: $e');
    }
  }

  @override
  Future<int> createQuestion(
    Map<String, dynamic> data,
    List<ContentFileUpload> files,
  ) {
    return _submit(ApiConstants.createQuestion, data, files);
  }

  @override
  Future<int> createDetailedAnswer(
    int questionId,
    Map<String, dynamic> data,
    List<ContentFileUpload> files,
  ) {
    return _submit(ApiConstants.createDetailedAnswer(questionId), data, files);
  }

  @override
  Future<int> createEducationContent(
    Map<String, dynamic> data,
    List<ContentFileUpload> files,
  ) {
    return _submit(ApiConstants.createEducationContent, data, files);
  }

  @override
  Future<void> updateQuestion(
    int questionId,
    Map<String, dynamic> data,
    List<ContentFileUpload> files,
  ) {
    return _update(ApiConstants.updateQuestion(questionId), data, files);
  }

  @override
  Future<void> updateDetailedAnswer(
    int detailedAnswerId,
    Map<String, dynamic> data,
    List<ContentFileUpload> files,
  ) {
    return _update(
      ApiConstants.updateDetailedAnswer(detailedAnswerId),
      data,
      files,
    );
  }

  @override
  Future<void> updateEducationContent(
    int educationContentId,
    Map<String, dynamic> data,
    List<ContentFileUpload> files,
  ) {
    return _update(
      ApiConstants.updateEducationContent(educationContentId),
      data,
      files,
    );
  }

  Future<int> _submit(
    String endpoint,
    Map<String, dynamic> data,
    List<ContentFileUpload> files,
  ) async {
    try {
      _validateFiles(files);

      final formData = FormData();
      formData.fields.add(MapEntry('Data', jsonEncode(data)));

      for (final item in files) {
        final bytes = await item.file.readAsBytes();

        formData.files.add(
          MapEntry(
            'Files',
            MultipartFile.fromBytes(bytes, filename: item.file.name),
          ),
        );

        formData.fields.add(MapEntry('FileKeys', item.fileKey));
      }

      final response = await client.post(
        endpoint,
        data: formData,
        options: Options(contentType: Headers.multipartFormDataContentType),
      );

      final responseData = response.data as Map<String, dynamic>;
      final id = responseData['id'];

      if (id is num) {
        return id.toInt();
      }

      throw const ServerFailure('پاسخ سرور شناسه محتوای ایجادشده را ندارد.');
    } on DioException catch (e) {
      throw ServerFailure(_getErrorMessage(e));
    } on ServerFailure {
      rethrow;
    } catch (e) {
      throw ServerFailure('خطا در ثبت محتوا: $e');
    }
  }

  Future<void> _update(
    String endpoint,
    Map<String, dynamic> data,
    List<ContentFileUpload> files,
  ) async {
    try {
      _validateFiles(files);

      final formData = FormData();
      formData.fields.add(MapEntry('Data', jsonEncode(data)));

      for (final item in files) {
        final bytes = await item.file.readAsBytes();

        formData.files.add(
          MapEntry(
            'Files',
            MultipartFile.fromBytes(bytes, filename: item.file.name),
          ),
        );

        formData.fields.add(MapEntry('FileKeys', item.fileKey));
      }

      await client.put(
        endpoint,
        data: formData,
        options: Options(contentType: Headers.multipartFormDataContentType),
      );
    } on DioException catch (e) {
      throw ServerFailure(_getErrorMessage(e));
    } on ServerFailure {
      rethrow;
    } catch (e) {
      throw ServerFailure('خطا در ویرایش محتوا: $e');
    }
  }

  void _validateFiles(List<ContentFileUpload> files) {
    final keys = files.map((item) => item.fileKey).toList();

    if (keys.any((key) => key.trim().isEmpty)) {
      throw const ServerFailure('FileKey تصویر نمی‌تواند خالی باشد.');
    }

    if (keys.toSet().length != keys.length) {
      throw const ServerFailure('FileKey تصاویر باید یکتا باشند.');
    }
  }

  String _getErrorMessage(DioException exception) {
    final responseData = exception.response?.data;

    if (responseData is Map<String, dynamic>) {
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

    return exception.message ?? 'خطا در ارتباط با سرور';
  }
}
