import 'package:education_app/core/routes/app_routes.dart';
import 'package:education_app/shared/utils/latex_delimiter_helper.dart';
import 'package:education_app/shared/utils/axiom_text_search_utils.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:education_app/features/content_management/data/models/create_education_content_model.dart';
import 'package:education_app/features/content_management/presentation/bloc/content_management_bloc.dart';
import 'package:education_app/features/content_management/presentation/bloc/content_management_event.dart';
import 'package:education_app/features/content_management/presentation/bloc/content_management_state.dart';
import 'package:education_app/features/content_management/presentation/widgets/content_block_editor.dart';
import 'package:education_app/features/content_management/presentation/widgets/topic_selector.dart';
import 'package:education_app/features/education/domain/entities/education_content.dart';

class EducationContentFormPage extends StatefulWidget {
  final EducationContent? initialContent;
  final int? packageId;
  final String? topicTitle;
  final String? packageTitle;
  final bool returnToGrid;

  const EducationContentFormPage({
    super.key,
    this.initialContent,
    this.packageId,
    this.topicTitle,
    this.packageTitle,
    this.returnToGrid = false,
  });

  @override
  State<EducationContentFormPage> createState() =>
      _EducationContentFormPageState();
}

class _EducationContentFormPageState extends State<EducationContentFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _teacherController = TextEditingController();
  void _goBack(BuildContext context) {
    if (widget.returnToGrid) {
      context.go(AppRoutes.educationContentsGrid);
    } else {
      context.go(AppRoutes.contentManagement);
    }
  }

  @override
  void initState() {
    super.initState();

    final content = widget.initialContent;

    if (content == null) {
      return;
    }

    // مقداردهی اولیه اطلاعات درس
    _titleController.text = content.title;
    _teacherController.text = content.teacherName ?? '';

    // مقداردهی اولیه بلوک‌ها و تصاویر از طریق BLoC
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final packageId = widget.packageId;

      if (packageId == null) {
        _showMessage('اطلاعات بسته آموزشی برای ویرایش مشخص نیست.');
        return;
      }

      context.read<ContentManagementBloc>().add(
        InitializeEducationContentEditEvent(
          content: content,
          packageId: packageId,
        ),
      );
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _teacherController.dispose();
    super.dispose();
  }

  String? _buildContentText(ContentManagementState state) {
    final textParts = state.blocks
        .where(
          (block) =>
              (block.blockType == 'text' || block.blockType == 'latex') &&
              (block.textContent?.trim().isNotEmpty ?? false),
        )
        .map((block) {
          final content = block.textContent!.trim();

          if (block.blockType.trim().toLowerCase() == 'latex') {
            return wrapLatexForDisplay(content);
          }

          return AxiomTextSearchUtils.extractPlainText(content);
        })
        .where((text) => text.isNotEmpty)
        .toList();

    if (textParts.isEmpty) {
      return null;
    }

    return textParts.join(' ');
  }

  bool _hasInvalidBlock(ContentManagementState state) {
    final imageBlocks = state.blocks
        .where((block) => block.blockType == 'image')
        .toList();

    final newImageFileKeys = <String>{};
    final existingImageIds = <int>{};

    for (final block in state.blocks) {
      if (block.blockType == 'text' || block.blockType == 'latex') {
        if (!(block.textContent?.trim().isNotEmpty ?? false)) {
          return true;
        }
      } else if (block.blockType == 'video') {
        if (!(block.mediaUrl?.trim().isNotEmpty ?? false)) {
          return true;
        }
      } else if (block.blockType == 'image') {
        final fileKey = block.fileKey;
        final contentImageId = block.contentImageId;

        if (fileKey != null && fileKey.trim().isNotEmpty) {
          if (!newImageFileKeys.add(fileKey)) {
            return true;
          }

          final hasMetadata = state.images.any(
            (image) => image.fileKey == fileKey,
          );
          final hasFile = state.files.any((file) => file.fileKey == fileKey);

          if (!hasMetadata || !hasFile) {
            return true;
          }
        } else if (contentImageId != null) {
          if (!existingImageIds.add(contentImageId)) {
            return true;
          }

          final hasMetadata = state.images.any(
            (image) => image.contentImageId == contentImageId,
          );

          if (!hasMetadata) {
            return true;
          }
        } else {
          return true;
        }
      } else {
        return true;
      }
    }

    final metadataFileKeys = state.images
        .map((image) => image.fileKey)
        .whereType<String>()
        .toSet();

    final metadataImageIds = state.images
        .map((image) => image.contentImageId)
        .whereType<int>()
        .toSet();

    final uploadedFileKeys = state.files.map((file) => file.fileKey).toSet();

    return state.images.length != imageBlocks.length ||
        state.files.length != newImageFileKeys.length ||
        metadataFileKeys.length != newImageFileKeys.length ||
        metadataImageIds.length != existingImageIds.length ||
        !metadataFileKeys.containsAll(newImageFileKeys) ||
        !metadataImageIds.containsAll(existingImageIds) ||
        !uploadedFileKeys.containsAll(newImageFileKeys);
  }

  void _submit(ContentManagementState state) {
    if (state.status == ContentManagementStatus.submitting) {
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (state.selectedTopicId == null) {
      _showMessage('لطفاً مبحث درس را انتخاب کنید.');
      return;
    }

    if (state.blocks.isEmpty) {
      _showMessage('لطفاً حداقل یک بلوک محتوایی اضافه کنید.');
      return;
    }

    if (_hasInvalidBlock(state)) {
      _showMessage('لطفاً تمام بلوک‌های محتوا را تکمیل یا حذف کنید.');
      return;
    }

    final teacherName = _teacherController.text.trim();

    final model = CreateEducationContentModel(
      topicId: state.selectedTopicId!,
      title: _titleController.text.trim(),
      contentText: _buildContentText(state),
      teacherName: teacherName.isEmpty ? null : teacherName,
      images: state.images,
      blocks: state.blocks,
    );

    final bloc = context.read<ContentManagementBloc>();

    if (state.isEditMode) {
      final contentId = state.editingContentId;

      if (contentId == null) {
        _showMessage('شناسه محتوای آموزشی برای ویرایش مشخص نیست.');
        return;
      }

      bloc.add(
        UpdateEducationContentEvent(
          educationContentId: contentId,
          model: model,
          files: state.files,
        ),
      );
    } else {
      bloc.add(SubmitEducationContentEvent(model: model, files: state.files));
    }
  }

  void _clearForm() {
    _titleController.clear();
    _teacherController.clear();
    _formKey.currentState?.reset();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ContentManagementBloc, ContentManagementState>(
      listener: (context, state) {
        if (state.status == ContentManagementStatus.success) {
          if (state.updatedContentId != null) {
            if (widget.returnToGrid) {
              context.pop(true);
              return;
            }
            final content = widget.initialContent;

            if (content == null) {
              _showMessage('اطلاعات محتوای آموزشی برای بازگشت مشخص نیست.');
              return;
            }

            final queryParameters = <String, String>{
              'contentId': state.updatedContentId.toString(),
              'topicId': content.topicId.toString(),
            };

            context.go(
              Uri(
                path: AppRoutes.educationContentDetail,
                queryParameters: queryParameters,
              ).toString(),
              extra: {
                'packageId': widget.packageId,
                'topicTitle': widget.topicTitle,
                'packageTitle': widget.packageTitle,
                'refreshKey': UniqueKey(),
              },
            );

            return;
          }

          final id = state.createdContentId;

          _showMessage(
            id == null
                ? 'محتوای آموزشی با موفقیت ثبت شد.'
                : 'محتوای آموزشی با موفقیت ثبت شد. شناسه: $id',
          );

          _clearForm();

          context.read<ContentManagementBloc>().add(
            ResetContentManagementEvent(),
          );
        }

        if (state.status == ContentManagementStatus.error) {
          _showMessage(
            state.errorMessage ?? 'خطا در ثبت یا ویرایش محتوای آموزشی.',
          );
        }
      },
      builder: (context, state) {
        final isSubmitting = state.status == ContentManagementStatus.submitting;
        final isEditMode = state.isEditMode;

        return PopScope(
          canPop: defaultTargetPlatform != TargetPlatform.android,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop && defaultTargetPlatform == TargetPlatform.android) {
              _goBack(context);
            }
          },
          child: Scaffold(
            appBar: AppBar(
              centerTitle: true,
              title: Text(
                isEditMode ? 'ویرایش محتوای آموزشی' : 'ثبت محتوای آموزشی',
              ),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => _goBack(context),
              ),
            ),
            body: SafeArea(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildSectionTitle(
                        '۱. انتخاب مبحث',
                        Icons.account_tree_outlined,
                      ),
                      const SizedBox(height: 12),

                      const TopicSelector(),

                      const SizedBox(height: 28),

                      _buildSectionTitle('۲. اطلاعات درس', Icons.info_outline),
                      const SizedBox(height: 12),

                      TextFormField(
                        controller: _titleController,
                        textDirection: TextDirection.rtl,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'عنوان درس',
                          hintText: 'عنوان محتوای آموزشی را وارد کنید',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.title),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'عنوان درس را وارد کنید.';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 12),

                      TextFormField(
                        controller: _teacherController,
                        textDirection: TextDirection.rtl,
                        decoration: const InputDecoration(
                          labelText: 'نام مدرس (اختیاری)',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                      ),

                      const SizedBox(height: 28),

                      _buildSectionTitle('۳. محتوای درس', Icons.edit_note),
                      const SizedBox(height: 12),

                      const ContentBlockEditor(),

                      const SizedBox(height: 32),

                      FilledButton.icon(
                        onPressed: isSubmitting ? null : () => _submit(state),
                        icon: isSubmitting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.save_outlined),
                        label: Text(
                          isSubmitting
                              ? (isEditMode
                                    ? 'در حال ذخیره تغییرات...'
                                    : 'در حال ثبت محتوای آموزشی...')
                              : (isEditMode
                                    ? 'ذخیره تغییرات'
                                    : 'ثبت محتوای آموزشی'),
                        ),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon),
        const SizedBox(width: 8),
        Text(title, style: Theme.of(context).textTheme.titleMedium),
      ],
    );
  }
}
