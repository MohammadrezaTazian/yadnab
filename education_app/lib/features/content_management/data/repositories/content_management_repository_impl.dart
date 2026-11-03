import 'package:dartz/dartz.dart';
import 'package:education_app/core/error/failures.dart';
import 'package:education_app/features/content_management/data/datasources/content_management_remote_data_source.dart';
import 'package:education_app/features/content_management/data/models/content_file_upload.dart';
import 'package:education_app/features/content_management/data/models/difficulty_level_model.dart';
import 'package:education_app/features/content_management/data/models/entity_search_result_model.dart';

abstract class ContentManagementRepository {
  Future<Either<Failure, List<DifficultyLevelModel>>> getDifficultyLevels();

  Future<Either<Failure, List<EntitySearchResultModel>>> searchEntities(
    int entityTypeId,
    String? searchText,
  );

  Future<Either<Failure, int>> createQuestion(
    Map<String, dynamic> data,
    List<ContentFileUpload> files,
  );

  Future<Either<Failure, int>> createDetailedAnswer(
    int questionId,
    Map<String, dynamic> data,
    List<ContentFileUpload> files,
  );

  Future<Either<Failure, int>> createEducationContent(
    Map<String, dynamic> data,
    List<ContentFileUpload> files,
  );
}

class ContentManagementRepositoryImpl implements ContentManagementRepository {
  final ContentManagementRemoteDataSource dataSource;

  ContentManagementRepositoryImpl(this.dataSource);

  @override
  Future<Either<Failure, List<DifficultyLevelModel>>>
  getDifficultyLevels() async {
    try {
      return Right(await dataSource.getDifficultyLevels());
    } catch (e) {
      return Left(e is Failure ? e : ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<EntitySearchResultModel>>> searchEntities(
    int entityTypeId,
    String? searchText,
  ) async {
    try {
      return Right(await dataSource.searchEntities(entityTypeId, searchText));
    } catch (e) {
      return Left(e is Failure ? e : ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, int>> createQuestion(
    Map<String, dynamic> data,
    List<ContentFileUpload> files,
  ) async {
    try {
      return Right(await dataSource.createQuestion(data, files));
    } catch (e) {
      return Left(e is Failure ? e : ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, int>> createDetailedAnswer(
    int questionId,
    Map<String, dynamic> data,
    List<ContentFileUpload> files,
  ) async {
    try {
      return Right(
        await dataSource.createDetailedAnswer(questionId, data, files),
      );
    } catch (e) {
      return Left(e is Failure ? e : ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, int>> createEducationContent(
    Map<String, dynamic> data,
    List<ContentFileUpload> files,
  ) async {
    try {
      return Right(await dataSource.createEducationContent(data, files));
    } catch (e) {
      return Left(e is Failure ? e : ServerFailure(e.toString()));
    }
  }
}
