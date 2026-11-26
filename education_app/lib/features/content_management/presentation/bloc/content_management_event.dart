import 'package:education_app/features/education/domain/entities/education_content.dart';
import 'package:equatable/equatable.dart';
import 'package:image_picker/image_picker.dart';

import 'package:education_app/features/content_management/data/models/content_file_upload.dart';
import 'package:education_app/features/content_management/data/models/create_question_model.dart';
import 'package:education_app/features/content_management/data/models/create_detailed_answer_model.dart';
import 'package:education_app/features/content_management/data/models/create_education_content_model.dart';
import 'package:education_app/features/content_management/data/models/entity_search_result_model.dart';

abstract class ContentManagementEvent extends Equatable {
  const ContentManagementEvent();

  @override
  List<Object?> get props => [];
}

class LoadContentManagementDataEvent extends ContentManagementEvent {}

class SelectContentPackageEvent extends ContentManagementEvent {
  final int packageId;

  const SelectContentPackageEvent(this.packageId);

  @override
  List<Object?> get props => [packageId];
}

class SelectContentTopicEvent extends ContentManagementEvent {
  final int topicId;

  const SelectContentTopicEvent(this.topicId);

  @override
  List<Object?> get props => [topicId];
}

class SearchContentEntitiesEvent extends ContentManagementEvent {
  final int entityTypeId;
  final String? searchText;

  const SearchContentEntitiesEvent(this.entityTypeId, {this.searchText});

  @override
  List<Object?> get props => [entityTypeId, searchText];
}

class SelectContentEntityEvent extends ContentManagementEvent {
  final EntitySearchResultModel entity;

  const SelectContentEntityEvent(this.entity);

  @override
  List<Object?> get props => [entity];
}

class SubmitQuestionEvent extends ContentManagementEvent {
  final CreateQuestionModel model;
  final List<ContentFileUpload> files;

  const SubmitQuestionEvent({required this.model, this.files = const []});

  @override
  List<Object?> get props => [model, files];
}

class UpdateQuestionEvent extends ContentManagementEvent {
  final int questionId;
  final CreateQuestionModel model;
  final List<ContentFileUpload> files;

  const UpdateQuestionEvent({
    required this.questionId,
    required this.model,
    this.files = const [],
  });

  @override
  List<Object?> get props => [questionId, model, files];
}

class LoadQuestionForEditEvent extends ContentManagementEvent {
  final int questionId;
  final int packageId;

  const LoadQuestionForEditEvent({
    required this.questionId,
    required this.packageId,
  });

  @override
  List<Object?> get props => [questionId, packageId];
}

class SubmitDetailedAnswerEvent extends ContentManagementEvent {
  final int questionId;
  final CreateDetailedAnswerModel model;
  final List<ContentFileUpload> files;

  const SubmitDetailedAnswerEvent({
    required this.questionId,
    required this.model,
    this.files = const [],
  });

  @override
  List<Object?> get props => [questionId, model, files];
}

class LoadDetailedAnswerForEditEvent extends ContentManagementEvent {
  final int questionId;
  final int detailedAnswerId;

  const LoadDetailedAnswerForEditEvent({
    required this.questionId,
    required this.detailedAnswerId,
  });

  @override
  List<Object?> get props => [questionId, detailedAnswerId];
}

class UpdateDetailedAnswerEvent extends ContentManagementEvent {
  final int detailedAnswerId;
  final CreateDetailedAnswerModel model;
  final List<ContentFileUpload> files;

  const UpdateDetailedAnswerEvent({
    required this.detailedAnswerId,
    required this.model,
    this.files = const [],
  });

  @override
  List<Object?> get props => [detailedAnswerId, model, files];
}

class SubmitEducationContentEvent extends ContentManagementEvent {
  final CreateEducationContentModel model;
  final List<ContentFileUpload> files;

  const SubmitEducationContentEvent({
    required this.model,
    this.files = const [],
  });

  @override
  List<Object?> get props => [model, files];
}

class InitializeEducationContentEditEvent extends ContentManagementEvent {
  final EducationContent content;
  final int packageId;

  const InitializeEducationContentEditEvent({
    required this.content,
    required this.packageId,
  });

  @override
  List<Object?> get props => [content, packageId];
}

class UpdateEducationContentEvent extends ContentManagementEvent {
  final int educationContentId;
  final CreateEducationContentModel model;
  final List<ContentFileUpload> files;

  const UpdateEducationContentEvent({
    required this.educationContentId,
    required this.model,
    this.files = const [],
  });

  @override
  List<Object?> get props => [educationContentId, model, files];
}

class AddTextBlockEvent extends ContentManagementEvent {
  final String text;

  const AddTextBlockEvent(this.text);

  @override
  List<Object?> get props => [text];
}

class AddLatexBlockEvent extends ContentManagementEvent {
  final String latex;

  const AddLatexBlockEvent(this.latex);

  @override
  List<Object?> get props => [latex];
}

class AddVideoBlockEvent extends ContentManagementEvent {
  final String url;

  const AddVideoBlockEvent(this.url);

  @override
  List<Object?> get props => [url];
}

class AddImageBlockEvent extends ContentManagementEvent {
  final XFile image;
  final String? altText;
  final int imageTypeId;

  const AddImageBlockEvent({
    required this.image,
    this.altText,
    this.imageTypeId = 6,
  });

  @override
  List<Object?> get props => [image, altText, imageTypeId];
}

class UpdateContentBlockEvent extends ContentManagementEvent {
  final int index;
  final String? textContent;
  final String? mediaUrl;

  const UpdateContentBlockEvent({
    required this.index,
    this.textContent,
    this.mediaUrl,
  });

  @override
  List<Object?> get props => [index, textContent, mediaUrl];
}

class UpdateContentImageEvent extends ContentManagementEvent {
  final String? fileKey;
  final int? contentImageId;
  final String? altText;
  final int imageTypeId;

  const UpdateContentImageEvent({
    this.fileKey,
    this.contentImageId,
    this.altText,
    required this.imageTypeId,
  });

  @override
  List<Object?> get props => [fileKey, contentImageId, altText, imageTypeId];
}

class RemoveContentBlockEvent extends ContentManagementEvent {
  final int index;

  const RemoveContentBlockEvent(this.index);

  @override
  List<Object?> get props => [index];
}

class MoveContentBlockEvent extends ContentManagementEvent {
  final int oldIndex;
  final int newIndex;

  const MoveContentBlockEvent(this.oldIndex, this.newIndex);

  @override
  List<Object?> get props => [oldIndex, newIndex];
}

class ClearContentEditorEvent extends ContentManagementEvent {}

class ResetContentManagementEvent extends ContentManagementEvent {}
