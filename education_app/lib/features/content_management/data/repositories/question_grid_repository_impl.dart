import 'package:dartz/dartz.dart';
import 'package:education_app/core/error/failures.dart';
import 'package:education_app/features/content_management/data/datasources/question_grid_remote_data_source.dart';
import 'package:education_app/features/content_management/data/models/question_grid_query_model.dart';
import 'package:education_app/features/content_management/data/models/question_grid_response_model.dart';

abstract class QuestionGridRepository {
  Future<Either<Failure, QuestionGridResponseModel>> getQuestions(
    QuestionGridQueryModel query,
  );
}

class QuestionGridRepositoryImpl implements QuestionGridRepository {
  final QuestionGridRemoteDataSource dataSource;

  QuestionGridRepositoryImpl(this.dataSource);

  @override
  Future<Either<Failure, QuestionGridResponseModel>> getQuestions(
    QuestionGridQueryModel query,
  ) async {
    try {
      final result = await dataSource.getQuestions(query);
      return Right(result);
    } catch (e) {
      return Left(e is Failure ? e : ServerFailure(e.toString()));
    }
  }
}
