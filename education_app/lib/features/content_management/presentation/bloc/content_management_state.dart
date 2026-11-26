import 'package:equatable/equatable.dart';

import 'package:education_app/features/home/data/models/package_model.dart';
import 'package:education_app/features/content_management/data/models/content_block_input_model.dart';
import 'package:education_app/features/content_management/data/models/content_file_upload.dart';
import 'package:education_app/features/content_management/data/models/content_image_input_model.dart';
import 'package:education_app/features/content_management/data/models/difficulty_level_model.dart';
import 'package:education_app/features/content_management/data/models/entity_search_result_model.dart';
import 'package:education_app/features/content_management/data/models/question_detail_model.dart';

enum ContentManagementStatus {
  initial,
  loading,
  ready,
  searching,
  submitting,
  success,
  error,
}

class ContentManagementState extends Equatable {
  final ContentManagementStatus status;
  final List<PackageModel> packages;
  final List<DifficultyLevelModel> difficultyLevels;
  final List<EntitySearchResultModel> searchResults;

  final int? selectedPackageId;
  final int? selectedTopicId;
  final EntitySearchResultModel? selectedEntity;

  final List<ContentBlockInputModel> blocks;
  final List<ContentImageInputModel> images;
  final List<ContentFileUpload> files;

  final int? createdContentId;
  final int? editingContentId;
  final int? updatedContentId;

  final int? editingDetailedAnswerId;
  final int? editingDetailedAnswerQuestionId;

  bool get isEditMode => editingContentId != null;
  bool get isDetailedAnswerEditMode => editingDetailedAnswerId != null;
  final String? errorMessage;
  final String? successMessage;
  final QuestionDetailModel? questionDetail;

  const ContentManagementState({
    this.status = ContentManagementStatus.initial,
    this.packages = const [],
    this.difficultyLevels = const [],
    this.searchResults = const [],
    this.selectedPackageId,
    this.selectedTopicId,
    this.selectedEntity,
    this.blocks = const [],
    this.images = const [],
    this.files = const [],
    this.createdContentId,
    this.editingContentId,
    this.updatedContentId,
    this.editingDetailedAnswerId,
    this.editingDetailedAnswerQuestionId,
    this.errorMessage,
    this.successMessage,
    this.questionDetail,
  });

  ContentManagementState copyWith({
    ContentManagementStatus? status,
    List<PackageModel>? packages,
    List<DifficultyLevelModel>? difficultyLevels,
    List<EntitySearchResultModel>? searchResults,
    int? selectedPackageId,
    int? selectedTopicId,
    EntitySearchResultModel? selectedEntity,
    List<ContentBlockInputModel>? blocks,
    List<ContentImageInputModel>? images,
    List<ContentFileUpload>? files,
    int? createdContentId,
    int? editingContentId,
    int? updatedContentId,
    int? editingDetailedAnswerId,
    int? editingDetailedAnswerQuestionId,
    bool clearEditingDetailedAnswer = false,
    bool clearEditingContentId = false,
    bool clearUpdatedContentId = false,
    String? errorMessage,
    String? successMessage,
    bool clearSelectedPackage = false,
    bool clearSelectedTopic = false,
    bool clearSelectedEntity = false,
    bool clearCreatedContentId = false,
    QuestionDetailModel? questionDetail,
    bool clearQuestionDetail = false,
  }) {
    return ContentManagementState(
      status: status ?? this.status,
      packages: packages ?? this.packages,
      difficultyLevels: difficultyLevels ?? this.difficultyLevels,
      searchResults: searchResults ?? this.searchResults,
      selectedPackageId: clearSelectedPackage
          ? null
          : selectedPackageId ?? this.selectedPackageId,
      selectedTopicId: clearSelectedTopic
          ? null
          : selectedTopicId ?? this.selectedTopicId,
      selectedEntity: clearSelectedEntity
          ? null
          : selectedEntity ?? this.selectedEntity,
      blocks: blocks ?? this.blocks,
      images: images ?? this.images,
      files: files ?? this.files,
      createdContentId: clearCreatedContentId
          ? null
          : createdContentId ?? this.createdContentId,
      editingContentId: clearEditingContentId
          ? null
          : editingContentId ?? this.editingContentId,
      updatedContentId: clearUpdatedContentId
          ? null
          : updatedContentId ?? this.updatedContentId,
      editingDetailedAnswerId: clearEditingDetailedAnswer
          ? null
          : editingDetailedAnswerId ?? this.editingDetailedAnswerId,
      editingDetailedAnswerQuestionId: clearEditingDetailedAnswer
          ? null
          : editingDetailedAnswerQuestionId ??
                this.editingDetailedAnswerQuestionId,
      errorMessage: errorMessage,
      successMessage: successMessage,
      questionDetail: clearQuestionDetail
          ? null
          : questionDetail ?? this.questionDetail,
    );
  }

  @override
  List<Object?> get props => [
    status,
    packages,
    difficultyLevels,
    searchResults,
    selectedPackageId,
    selectedTopicId,
    selectedEntity,
    blocks,
    images,
    files,
    createdContentId,
    editingContentId,
    updatedContentId,
    editingDetailedAnswerId,
    editingDetailedAnswerQuestionId,
    errorMessage,
    successMessage,
    questionDetail,
  ];
}
