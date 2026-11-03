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
    on<SubmitDetailedAnswerEvent>(_onSubmitDetailedAnswer);
    on<SubmitEducationContentEvent>(_onSubmitEducationContent);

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
      blockType: old.blockType,
      displayOrder: old.displayOrder,
      textContent: event.textContent ?? old.textContent,
      fileKey: old.fileKey,
      mediaUrl: event.mediaUrl ?? old.mediaUrl,
    );

    emit(state.copyWith(blocks: blocks));
  }

  void _onUpdateContentImage(
    UpdateContentImageEvent event,
    Emitter<ContentManagementState> emit,
  ) {
    final images = state.images.map((image) {
      if (image.fileKey != event.fileKey) return image;

      return ContentImageInputModel(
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

    if (removed.blockType == 'image' && removed.fileKey != null) {
      final key = removed.fileKey;
      images.removeWhere((image) => image.fileKey == key);
      files.removeWhere((file) => file.fileKey == key);

      images = [
        for (var i = 0; i < images.length; i++)
          ContentImageInputModel(
            fileKey: images[i].fileKey,
            altText: images[i].altText,
            displayOrder: i,
            imageTypeId: images[i].imageTypeId,
          ),
      ];
    }

    final reordered = [
      for (var i = 0; i < blocks.length; i++)
        ContentBlockInputModel(
          blockType: blocks[i].blockType,
          displayOrder: i,
          textContent: blocks[i].textContent,
          fileKey: blocks[i].fileKey,
          mediaUrl: blocks[i].mediaUrl,
        ),
    ];

    emit(state.copyWith(blocks: reordered, images: images, files: files));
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
          blockType: blocks[i].blockType,
          displayOrder: i,
          textContent: blocks[i].textContent,
          fileKey: blocks[i].fileKey,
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
