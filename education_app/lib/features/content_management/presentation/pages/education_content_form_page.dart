
import 'package:education_app/core/routes/app_routes.dart';
import 'package:education_app/shared/utils/latex_delimiter_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:education_app/features/content_management/data/models/create_education_content_model.dart';
import 'package:education_app/features/content_management/presentation/bloc/content_management_bloc.dart';
import 'package:education_app/features/content_management/presentation/bloc/content_management_event.dart';
import 'package:education_app/features/content_management/presentation/bloc/content_management_state.dart';
import 'package:education_app/features/content_management/presentation/widgets/content_block_editor.dart';
import 'package:education_app/features/content_management/presentation/widgets/topic_selector.dart';

class EducationContentFormPage extends StatefulWidget {
  const EducationContentFormPage({super.key});

  @override
  State<EducationContentFormPage> createState() =>
      _EducationContentFormPageState();
}

class _EducationContentFormPageState
    extends State<EducationContentFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _teacherController = TextEditingController();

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

          return content;
        })
        .toList();

    if (textParts.isEmpty) {
      return null;
    }

    return textParts.join('\n');
  }

  bool _hasInvalidBlock(ContentManagementState state) {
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

        if (fileKey == null ||
            fileKey.trim().isEmpty ||
            !state.images.any((image) => image.fileKey == fileKey) ||
            !state.files.any((file) => file.fileKey == fileKey)) {
          return true;
        }
      } else {
        return true;
      }
    }

    final imageBlockKeys = state.blocks
        .where((block) => block.blockType == 'image')
        .map((block) => block.fileKey)
        .whereType<String>()
        .toSet();

    final imageMetadataKeys = state.images
        .map((image) => image.fileKey)
        .toSet();

    final uploadedFileKeys = state.files
        .map((file) => file.fileKey)
        .toSet();

    final imageBlockCount = state.blocks
        .where((block) => block.blockType == 'image')
        .length;

    return imageBlockKeys.length != imageBlockCount ||
        imageBlockKeys.length != state.images.length ||
        imageBlockKeys.length != state.files.length ||
        !imageBlockKeys.containsAll(imageMetadataKeys) ||
        !imageBlockKeys.containsAll(uploadedFileKeys);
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

    context.read<ContentManagementBloc>().add(
      SubmitEducationContentEvent(
        model: model,
        files: state.files,
      ),
    );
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
            state.errorMessage ?? 'خطا در ثبت محتوای آموزشی.',
          );
        }
      },
      builder: (context, state) {
        final isSubmitting =
            state.status == ContentManagementStatus.submitting;

        return Scaffold(
          appBar: AppBar(
            centerTitle: true,
            title: const Text('ثبت محتوای آموزشی'),
            leading: BackButton(
              onPressed: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(AppRoutes.contentManagement);
                }
              },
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

                    _buildSectionTitle(
                      '۲. اطلاعات درس',
                      Icons.info_outline,
                    ),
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

                    _buildSectionTitle(
                      '۳. محتوای درس',
                      Icons.edit_note,
                    ),
                    const SizedBox(height: 12),

                    const ContentBlockEditor(),

                    const SizedBox(height: 32),

                    FilledButton.icon(
                      onPressed: isSubmitting
                          ? null
                          : () => _submit(state),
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
                            ? 'در حال ثبت محتوای آموزشی...'
                            : 'ثبت محتوای آموزشی',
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
        );
      },
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ],
    );
  }
}