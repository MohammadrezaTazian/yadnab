import 'package:dartz/dartz.dart';
import 'package:education_app/core/error/failures.dart';
import 'package:education_app/features/content_management/data/datasources/detailed_answer_grid_remote_data_source.dart';
import 'package:education_app/features/content_management/data/models/detailed_answer_grid_query_model.dart';
import 'package:education_app/features/content_management/data/models/detailed_answer_grid_response_model.dart';

abstract class DetailedAnswerGridRepository {
  Future<Either<Failure, DetailedAnswerGridResponseModel>> getDetailedAnswers(
    DetailedAnswerGridQueryModel query,
  );
}

class DetailedAnswerGridRepositoryImpl implements DetailedAnswerGridRepository {
  final DetailedAnswerGridRemoteDataSource dataSource;

  DetailedAnswerGridRepositoryImpl(this.dataSource);

  @override
  Future<Either<Failure, DetailedAnswerGridResponseModel>> getDetailedAnswers(
    DetailedAnswerGridQueryModel query,
  ) async {
    try {
      final result = await dataSource.getDetailedAnswers(query);
      return Right(result);
    } catch (e) {
      return Left(e is Failure ? e : ServerFailure(e.toString()));
    }
  }
}
