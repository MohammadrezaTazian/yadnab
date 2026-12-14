import 'package:dartz/dartz.dart';
import 'package:education_app/core/error/failures.dart';
import 'package:education_app/features/content_management/data/datasources/content_review_remote_data_source.dart';

abstract class ContentReviewRepository {
  Future<Either<Failure, bool>> reviewContent({
    required String contentType,
    required int contentId,
    required int status,
    String? note,
  });
}

class ContentReviewRepositoryImpl implements ContentReviewRepository {
  final ContentReviewRemoteDataSource dataSource;

  ContentReviewRepositoryImpl(this.dataSource);

  @override
  Future<Either<Failure, bool>> reviewContent({
    required String contentType,
    required int contentId,
    required int status,
    String? note,
  }) async {
    try {
      await dataSource.reviewContent(
        contentType: contentType,
        contentId: contentId,
        status: status,
        note: note,
      );

      return const Right(true);
    } catch (e) {
      return Left(e is Failure ? e : ServerFailure(e.toString()));
    }
  }
}
