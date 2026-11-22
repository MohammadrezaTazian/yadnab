import 'package:dartz/dartz.dart';
import 'package:education_app/core/error/failures.dart';
import 'package:education_app/features/content_management/data/datasources/education_content_grid_remote_data_source.dart';
import 'package:education_app/features/content_management/data/models/education_content_grid_query_model.dart';
import 'package:education_app/features/content_management/data/models/education_content_grid_response_model.dart';

abstract class EducationContentGridRepository {
  Future<Either<Failure, EducationContentGridResponseModel>>
  getEducationContents(EducationContentGridQueryModel query);
}

class EducationContentGridRepositoryImpl
    implements EducationContentGridRepository {
  final EducationContentGridRemoteDataSource dataSource;

  EducationContentGridRepositoryImpl(this.dataSource);

  @override
  Future<Either<Failure, EducationContentGridResponseModel>>
  getEducationContents(EducationContentGridQueryModel query) async {
    try {
      final result = await dataSource.getEducationContents(query);
      return Right(result);
    } catch (e) {
      return Left(e is Failure ? e : ServerFailure(e.toString()));
    }
  }
}
