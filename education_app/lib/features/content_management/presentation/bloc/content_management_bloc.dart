import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:education_app/core/services/api_service.dart';
import 'package:education_app/features/content_management/data/models/content_block_input_model.dart';
import 'package:education_app/features/content_management/data/models/content_file_upload.dart';
import 'package:education_app/features/content_management/data/models/content_image_input_model.dart';
import 'package:education_app/features/content_management/data/repositories/content_management_repository_impl.dart';

import 'content_management_event.dart';
import 'content_management_state.dart';

class ContentManagementBloc
    extends Bloc<ContentManagementEvent, ContentManagementState> {
  final ApiService apiService;
  final ContentManagementRepository repository;

  ContentManagementBloc({required this.apiService, required this.repository})
    : super(const ContentManagementState()) {
    on<LoadContentManagementDataEvent>(_onLoadData);
    on<SelectContentPackageEvent>(_onSelectPackage);
    on<SelectContentTopicEvent>(_onSelectTopic);
    on<SearchContentEntitiesEvent>(_onSearchEntities);
    on<SelectContentEntityEvent>(_onSelectEntity);

    on<SubmitQuestionEvent>(_onSubmitQuestion);
    on<UpdateQuestionEvent>(_onUpdateQuestion);
    on<LoadQuestionForEditEvent>(_onLoadQuestionForEdit);
    on<SubmitDetailedAnswerEvent>(_onSubmitDetailedAnswer);
    on<LoadDetailedAnswerForEditEvent>(_onLoadDetailedAnswerForEdit);
    on<UpdateDetailedAnswerEvent>(_onUpdateDetailedAnswer);
    on<SubmitEducationContentEvent>(_onSubmitEducationContent);
    on<InitializeEducationContentEditEvent>(_onInitializeEducationContentEdit);
    on<UpdateEducationContentEvent>(_onUpdateEducationContent);

    on<AddTextBlockEvent>(_onAddTextBlock);
    on<AddLatexBlockEvent>(_onAddLatexBlock);
    on<AddVideoBlockEvent>(_onAddVideoBlock);
    on<AddImageBlockEvent>(_onAddImageBlock);
    on<UpdateContentBlockEvent>(_onUpdateContentBlock);
    on<UpdateContentImageEvent>(_onUpdateContentImage);
    on<RemoveContentBlockEvent>(_onRemoveContentBlock);
    on<MoveContentBlockEvent>(_onMoveContentBlock);
    on<ClearContentEditorEvent>(_onClearEditor);
    on<ResetContentManagementEvent>(_onReset);
  }

  Future<void> _onLoadData(
    LoadContentManagementDataEvent event,
    Emitter<ContentManagementState> emit,
  ) async {
    emit(state.copyWith(status: ContentManagementStatus.loading));

    try {
      final packages = await apiService.getPackages();
      final levelsResult = await repository.getDifficultyLevels();

      levelsResult.fold(
        (failure) => emit(
          state.copyWith(
            status: ContentManagementStatus.error,
            packages: packages,
            errorMessage: failure.message,
          ),
        ),
        (levels) => emit(
          state.copyWith(
            status: ContentManagementStatus.ready,
            packages: packages,
            difficultyLevels: levels,
          ),
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: ContentManagementStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  void _onSelectPackage(
    SelectContentPackageEvent event,
    Emitter<ContentManagementState> emit,
  ) {
    emit(
      state.copyWith(
        status: ContentManagementStatus.ready,
        selectedPackageId: event.packageId,
        clearSelectedTopic: true,
        clearSelectedEntity: true,
        searchResults: const [],
      ),
    );
  }

  void _onSelectTopic(
    SelectContentTopicEvent event,
    Emitter<ContentManagementState> emit,
  ) {
    emit(
      state.copyWith(
        status: ContentManagementStatus.ready,
        selectedTopicId: event.topicId,
      ),
    );
  }

  Future<void> _onSearchEntities(
    SearchContentEntitiesEvent event,
    Emitter<ContentManagementState> emit,
  ) async {
    emit(
      state.copyWith(
        status: ContentManagementStatus.searching,
        searchResults: const [],
      ),
    );

    final result = await repository.searchEntities(
      event.entityTypeId,
      event.searchText,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: ContentManagementStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (items) => emit(
        state.copyWith(
          status: ContentManagementStatus.ready,
          searchResults: items,
        ),
      ),
    );
  }

  void _onSelectEntity(
    SelectContentEntityEvent event,
    Emitter<ContentManagementState> emit,
  ) {
    emit(
      state.copyWith(
        status: ContentManagementStatus.ready,
        selectedEntity: event.entity,
        searchResults: const [],
      ),
    );
  }

  Future<void> _onSubmitQuestion(
    SubmitQuestionEvent event,
    Emitter<ContentManagementState> emit,
  ) async {
    emit(state.copyWith(status: ContentManagementStatus.submitting));

    final result = await repository.createQuestion(
      event.model.toJson(),
      event.files,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: ContentManagementStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (id) => emit(
        state.copyWith(
          status: ContentManagementStatus.success,
          createdContentId: id,
          successMessage: 'سؤال با موفقیت ثبت شد.',
        ),
      ),
    );
  }

  Future<void> _onUpdateQuestion(
    UpdateQuestionEvent event,
    Emitter<ContentManagementState> emit,
  ) async {
    emit(
      state.copyWith(
        status: ContentManagementStatus.submitting,
        clearUpdatedContentId: true,
      ),
    );

    final result = await repository.updateQuestion(
      event.questionId,
      event.model.toJson(),
      event.files,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: ContentManagementStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (_) => emit(
        state.copyWith(
          status: ContentManagementStatus.success,
          updatedContentId: event.questionId,
          successMessage: 'سؤال با موفقیت به‌روزرسانی شد.',
        ),
      ),
    );
  }

  Future<void> _onLoadQuestionForEdit(
    LoadQuestionForEditEvent event,
    Emitter<ContentManagementState> emit,
  ) async {
    emit(
      state.copyWith(
        status: ContentManagementStatus.loading,
        clearQuestionDetail: true,
        clearEditingContentId: true,
        clearUpdatedContentId: true,
        clearCreatedContentId: true,
        selectedPackageId: event.packageId,
        clearSelectedTopic: true,
        clearSelectedEntity: true,
        blocks: const [],
        images: const [],
        files: const [],
        searchResults: const [],
      ),
    );

    final result = await repository.getQuestionById(event.questionId);

    result.fold(
      (failure) {
        emit(
          state.copyWith(
            status: ContentManagementStatus.error,
            errorMessage: failure.message,
          ),
        );
      },
      (question) {
        final orderedBlocks = [...question.blocks]
          ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));

        final blocks = orderedBlocks.map((block) {
          String? imageUrl;

          if (block.blockType == 'image' && block.contentImageId != null) {
            final matchingImages = question.questionImages
                .where((image) => image.id == block.contentImageId)
                .toList();

            if (matchingImages.isNotEmpty) {
              imageUrl = matchingImages.first.imageUrl;
            }
          }

          return ContentBlockInputModel(
            blockType: block.blockType,
            displayOrder: block.displayOrder,
            textContent: block.textContent,
            contentImageId: block.contentImageId,
            imageUrl: imageUrl,
            mediaUrl: block.mediaUrl,
          );
        }).toList();

        final orderedImages = [...question.questionImages]
          ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));

        final images = orderedImages.map((image) {
          return ContentImageInputModel(
            contentImageId: image.id,
            altText: image.altText,
            displayOrder: image.displayOrder,
            imageTypeId: image.imageTypeId,
          );
        }).toList();

        emit(
          state.copyWith(
            status: ContentManagementStatus.ready,
            questionDetail: question,
            editingContentId: question.id,
            selectedTopicId: question.topicId,
            blocks: blocks,
            images: images,
            files: const [],
            searchResults: const [],
            clearUpdatedContentId: true,
            clearCreatedContentId: true,
            selectedPackageId: event.packageId,
            clearSelectedEntity: true,
          ),
        );
      },
    );
  }

  Future<void> _onLoadDetailedAnswerForEdit(
    LoadDetailedAnswerForEditEvent event,
    Emitter<ContentManagementState> emit,
  ) async {
    emit(
      state.copyWith(
        status: ContentManagementStatus.loading,
        clearQuestionDetail: true,
        clearEditingContentId: true,
        clearEditingDetailedAnswer: true,
        clearUpdatedContentId: true,
        clearCreatedContentId: true,
        clearSelectedTopic: true,
        clearSelectedEntity: true,
        blocks: const [],
        images: const [],
        files: const [],
        searchResults: const [],
      ),
    );

    final result = await repository.getQuestionById(event.questionId);

    result.fold(
      (failure) {
        emit(
          state.copyWith(
            status: ContentManagementStatus.error,
            errorMessage: failure.message,
          ),
        );
      },
      (question) {
        final matchingAnswers = question.detailedAnswers
            .where((answer) => answer.id == event.detailedAnswerId)
            .toList();

        if (matchingAnswers.isEmpty) {
          emit(
            state.copyWith(
              status: ContentManagementStatus.error,
              errorMessage: 'پاسخ تشریحی موردنظر برای این سؤال پیدا نشد.',
            ),
          );
          return;
        }

        final answer = matchingAnswers.first;

        final orderedBlocks = [...answer.blocks]
          ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));

        final blocks = orderedBlocks.map((block) {
          String? imageUrl;

          if (block.blockType == 'image' && block.contentImageId != null) {
            final matchingImages = answer.answerImages
                .where((image) => image.id == block.contentImageId)
                .toList();

            if (matchingImages.isNotEmpty) {
              imageUrl = matchingImages.first.imageUrl;
            }
          }

          return ContentBlockInputModel(
            blockType: block.blockType,
            displayOrder: block.displayOrder,
            textContent: block.textContent,
            contentImageId: block.contentImageId,
            imageUrl: imageUrl,
            mediaUrl: block.mediaUrl,
          );
        }).toList();

        final orderedImages = [...answer.answerImages]
          ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));

        final images = orderedImages.map((image) {
          return ContentImageInputModel(
            contentImageId: image.id,
            altText: image.altText,
            displayOrder: image.displayOrder,
            imageTypeId: image.imageTypeId,
          );
        }).toList();

        emit(
          state.copyWith(
            status: ContentManagementStatus.ready,
            questionDetail: question,
            selectedTopicId: question.topicId,
            blocks: blocks,
            images: images,
            files: const [],
            editingDetailedAnswerId: answer.id,
            editingDetailedAnswerQuestionId: question.id,
            clearSelectedEntity: true,
            clearUpdatedContentId: true,
            clearCreatedContentId: true,
          ),
        );
      },
    );
  }

  Future<void> _onSubmitDetailedAnswer(
    SubmitDetailedAnswerEvent event,
    Emitter<ContentManagementState> emit,
  ) async {
    emit(state.copyWith(status: ContentManagementStatus.submitting));

    final result = await repository.createDetailedAnswer(
      event.questionId,
      event.model.toJson(),
      event.files,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: ContentManagementStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (id) => emit(
        state.copyWith(
          status: ContentManagementStatus.success,
          createdContentId: id,
          successMessage: 'پاسخ تشریحی با موفقیت ثبت شد.',
        ),
      ),
    );
  }

  Future<void> _onUpdateDetailedAnswer(
    UpdateDetailedAnswerEvent event,
    Emitter<ContentManagementState> emit,
  ) async {
    emit(state.copyWith(status: ContentManagementStatus.submitting));

    final data = event.model.toJson()..remove('questionId');

    final result = await repository.updateDetailedAnswer(
      event.detailedAnswerId,
      data,
      event.files,
    );

    result.fold(
      (failure) {
        emit(
          state.copyWith(
            status: ContentManagementStatus.error,
            errorMessage: failure.message,
          ),
        );
      },
      (_) {
        emit(
          state.copyWith(
            status: ContentManagementStatus.success,
            successMessage: 'پاسخ تشریحی با موفقیت به‌روزرسانی شد.',
          ),
        );
      },
    );
  }

  Future<void> _onSubmitEducationContent(
    SubmitEducationContentEvent event,
    Emitter<ContentManagementState> emit,
  ) async {
    emit(state.copyWith(status: ContentManagementStatus.submitting));

    final result = await repository.createEducationContent(
      event.model.toJson(),
      event.files,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: ContentManagementStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (id) => emit(
        state.copyWith(
          status: ContentManagementStatus.success,
          createdContentId: id,
          successMessage: 'محتوای درسی با موفقیت ثبت شد.',
        ),
      ),
    );
  }

  void _onInitializeEducationContentEdit(
    InitializeEducationContentEditEvent event,
    Emitter<ContentManagementState> emit,
  ) {
    final content = event.content;

    final orderedBlocks = [...content.blocks]
      ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));

    final blocks = orderedBlocks.map((block) {
      String? imageUrl;

      if (block.blockType == 'image' && block.contentImageId != null) {
        final matchingImages = content.images
            .where((image) => image.id == block.contentImageId)
            .toList();

        if (matchingImages.isNotEmpty) {
          imageUrl = matchingImages.first.imageUrl;
        }
      }

      return ContentBlockInputModel(
        blockType: block.blockType,
        displayOrder: block.displayOrder,
        textContent: block.textContent,
        contentImageId: block.contentImageId,
        imageUrl: imageUrl,
        mediaUrl: block.mediaUrl,
      );
    }).toList();

    final orderedImages = [...content.images]
      ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));

    final images = orderedImages.map((image) {
      return ContentImageInputModel(
        contentImageId: image.id,
        altText: image.altText,
        displayOrder: image.displayOrder,
        imageTypeId: image.imageTypeId,
      );
    }).toList();

    emit(
      state.copyWith(
        status: ContentManagementStatus.ready,
        selectedPackageId: event.packageId,
        selectedTopicId: content.topicId,
        editingContentId: content.id,
        clearUpdatedContentId: true,
        clearCreatedContentId: true,
        blocks: blocks,
        images: images,
        files: const [],
        searchResults: const [],
        clearSelectedEntity: true,
      ),
    );
  }

  Future<void> _onUpdateEducationContent(
    UpdateEducationContentEvent event,
    Emitter<ContentManagementState> emit,
  ) async {
    emit(
      state.copyWith(
        status: ContentManagementStatus.submitting,
        clearUpdatedContentId: true,
      ),
    );

    final result = await repository.updateEducationContent(
      event.educationContentId,
      event.model.toJson(),
      event.files,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: ContentManagementStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (_) => emit(
        state.copyWith(
          status: ContentManagementStatus.success,
          updatedContentId: event.educationContentId,
          successMessage: 'محتوای آموزشی با موفقیت به‌روزرسانی شد.',
        ),
      ),
    );
  }

  void _onAddTextBlock(
    AddTextBlockEvent event,
    Emitter<ContentManagementState> emit,
  ) {
    final value = event.text.trim();

    _appendBlock(
      emit,
      ContentBlockInputModel(
        blockType: 'text',
        displayOrder: state.blocks.length,
        textContent: value,
      ),
    );
  }

  void _onAddLatexBlock(
    AddLatexBlockEvent event,
    Emitter<ContentManagementState> emit,
  ) {
    final value = event.latex.trim();

    _appendBlock(
      emit,
      ContentBlockInputModel(
        blockType: 'latex',
        displayOrder: state.blocks.length,
        textContent: value,
      ),
    );
  }

  void _onAddVideoBlock(
    AddVideoBlockEvent event,
    Emitter<ContentManagementState> emit,
  ) {
    final value = event.url.trim();
    if (value.isEmpty) return;

    _appendBlock(
      emit,
      ContentBlockInputModel(
        blockType: 'video',
        displayOrder: state.blocks.length,
        mediaUrl: value,
      ),
    );
  }

  void _onAddImageBlock(
    AddImageBlockEvent event,
    Emitter<ContentManagementState> emit,
  ) {
    final fileKey = _generateFileKey();

    final image = ContentImageInputModel(
      fileKey: fileKey,
      altText: event.altText,
      displayOrder: state.images.length,
      imageTypeId: event.imageTypeId,
    );

    final block = ContentBlockInputModel(
      blockType: 'image',
      displayOrder: state.blocks.length,
      fileKey: fileKey,
    );

    emit(
      state.copyWith(
        status: ContentManagementStatus.ready,
        images: [...state.images, image],
        blocks: [...state.blocks, block],
        files: [
          ...state.files,
          ContentFileUpload(fileKey: fileKey, file: event.image),
        ],
      ),
    );
  }

  void _onUpdateContentBlock(
    UpdateContentBlockEvent event,
    Emitter<ContentManagementState> emit,
  ) {
    if (event.index < 0 || event.index >= state.blocks.length) return;

    final blocks = [...state.blocks];
    final old = blocks[event.index];

    blocks[event.index] = ContentBlockInputModel(
      localId: old.localId,
      blockType: old.blockType,
      displayOrder: old.displayOrder,
      textContent: event.textContent ?? old.textContent,
      fileKey: old.fileKey,
      contentImageId: old.contentImageId,
      imageUrl: old.imageUrl,
      mediaUrl: event.mediaUrl ?? old.mediaUrl,
    );

    emit(state.copyWith(blocks: blocks));
  }

  void _onUpdateContentImage(
    UpdateContentImageEvent event,
    Emitter<ContentManagementState> emit,
  ) {
    if (event.fileKey == null && event.contentImageId == null) return;

    final images = state.images.map((image) {
      final matchesFileKey =
          event.fileKey != null && image.fileKey == event.fileKey;

      final matchesImageId =
          event.contentImageId != null &&
          image.contentImageId == event.contentImageId;

      if (!matchesFileKey && !matchesImageId) return image;

      return ContentImageInputModel(
        contentImageId: image.contentImageId,
        fileKey: image.fileKey,
        altText: event.altText,
        displayOrder: image.displayOrder,
        imageTypeId: event.imageTypeId,
      );
    }).toList();

    emit(state.copyWith(images: images));
  }

  void _onRemoveContentBlock(
    RemoveContentBlockEvent event,
    Emitter<ContentManagementState> emit,
  ) {
    if (event.index < 0 || event.index >= state.blocks.length) return;

    final blocks = [...state.blocks];
    final removed = blocks.removeAt(event.index);

    var images = [...state.images];
    var files = [...state.files];

    if (removed.blockType == 'image') {
      if (removed.fileKey != null) {
        final key = removed.fileKey;

        images.removeWhere((image) => image.fileKey == key);
        files.removeWhere((file) => file.fileKey == key);
      } else if (removed.contentImageId != null) {
        final imageId = removed.contentImageId;

        images.removeWhere((image) => image.contentImageId == imageId);
      }
    }

    final reorderedImages = [
      for (var i = 0; i < images.length; i++)
        ContentImageInputModel(
          contentImageId: images[i].contentImageId,
          fileKey: images[i].fileKey,
          altText: images[i].altText,
          displayOrder: i,
          imageTypeId: images[i].imageTypeId,
        ),
    ];

    final reorderedBlocks = [
      for (var i = 0; i < blocks.length; i++)
        ContentBlockInputModel(
          localId: blocks[i].localId,
          blockType: blocks[i].blockType,
          displayOrder: i,
          textContent: blocks[i].textContent,
          fileKey: blocks[i].fileKey,
          contentImageId: blocks[i].contentImageId,
          imageUrl: blocks[i].imageUrl,
          mediaUrl: blocks[i].mediaUrl,
        ),
    ];

    emit(
      state.copyWith(
        blocks: reorderedBlocks,
        images: reorderedImages,
        files: files,
      ),
    );
  }

  void _onMoveContentBlock(
    MoveContentBlockEvent event,
    Emitter<ContentManagementState> emit,
  ) {
    final oldIndex = event.oldIndex;
    final newIndex = event.newIndex;

    if (oldIndex < 0 ||
        oldIndex >= state.blocks.length ||
        newIndex < 0 ||
        newIndex >= state.blocks.length ||
        oldIndex == newIndex) {
      return;
    }

    final blocks = [...state.blocks];
    final item = blocks.removeAt(oldIndex);
    blocks.insert(newIndex, item);

    final reordered = [
      for (var i = 0; i < blocks.length; i++)
        ContentBlockInputModel(
          localId: blocks[i].localId,
          blockType: blocks[i].blockType,
          displayOrder: i,
          textContent: blocks[i].textContent,
          fileKey: blocks[i].fileKey,
          contentImageId: blocks[i].contentImageId,
          imageUrl: blocks[i].imageUrl,
          mediaUrl: blocks[i].mediaUrl,
        ),
    ];

    emit(state.copyWith(blocks: reordered));
  }

  void _appendBlock(
    Emitter<ContentManagementState> emit,
    ContentBlockInputModel block,
  ) {
    emit(
      state.copyWith(
        status: ContentManagementStatus.ready,
        blocks: [...state.blocks, block],
      ),
    );
  }

  void _onClearEditor(
    ClearContentEditorEvent event,
    Emitter<ContentManagementState> emit,
  ) {
    emit(state.copyWith(blocks: const [], images: const [], files: const []));
  }

  void _onReset(
    ResetContentManagementEvent event,
    Emitter<ContentManagementState> emit,
  ) {
    emit(
      ContentManagementState(
        packages: state.packages,
        difficultyLevels: state.difficultyLevels,
        status: ContentManagementStatus.ready,
      ),
    );
  }

  String _generateFileKey() {
    final random = Random.secure().nextInt(0x100000000);
    return '${DateTime.now().microsecondsSinceEpoch}_$random';
  }
}
