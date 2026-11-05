import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:education_app/core/routes/app_routes.dart';
import 'package:education_app/shared/utils/latex_delimiter_helper.dart';

import 'package:education_app/features/content_management/data/models/create_detailed_answer_model.dart';
import 'package:education_app/features/content_management/data/models/entity_search_result_model.dart';import 'package:education_app/features/content_management/presentation/bloc/content_management_bloc.dart';
import 'package:education_app/features/content_management/presentation/bloc/content_management_event.dart';
import 'package:education_app/features/content_management/presentation/bloc/content_management_state.dart';
import 'package:education_app/features/content_management/presentation/widgets/content_block_editor.dart';

class DetailedAnswerFormPage extends StatefulWidget {
  const DetailedAnswerFormPage({super.key});

  @override
  State<DetailedAnswerFormPage> createState() =>
      _DetailedAnswerFormPageState();
}

class _DetailedAnswerFormPageState extends State<DetailedAnswerFormPage> {
  static const int _questionEntityTypeId = 1;

  final _formKey = GlobalKey<FormState>();
  final _searchController = TextEditingController();
  final _authorController = TextEditingController();
  final _yearController = TextEditingController();

  bool _hasSearched = false;
  bool _isChangingQuestion = false;

  @override
  void dispose() {
    _searchController.dispose();
    _authorController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  void _searchQuestions() {
    final searchText = _searchController.text.trim();

    if (searchText.isEmpty) {
      _showMessage('لطفاً عبارت جست‌وجوی سؤال را وارد کنید.');
      return;
    }

    setState(() {
      _hasSearched = true;
    });

    context.read<ContentManagementBloc>().add(
      SearchContentEntitiesEvent(
        _questionEntityTypeId,
        searchText: searchText,
      ),
    );
  }

  void _selectQuestion(EntitySearchResultModel entity) {
    context.read<ContentManagementBloc>().add(
      SelectContentEntityEvent(entity),
    );

    setState(() {
      _isChangingQuestion = false;
      _hasSearched = false;
    });
  }

  String? _buildAnswerText(ContentManagementState state) {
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

    return imageBlockKeys.length !=
            state.blocks.where((block) => block.blockType == 'image').length ||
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

    if (state.selectedEntity == null || _isChangingQuestion) {
      _showMessage('لطفاً سؤال موردنظر را انتخاب کنید.');
      return;
    }

    if (state.blocks.isEmpty) {
      _showMessage('لطفاً حداقل یک بلوک محتوایی برای پاسخ اضافه کنید.');
      return;
    }

    if (_hasInvalidBlock(state)) {
      _showMessage('لطفاً تمام بلوک‌های محتوا را تکمیل یا حذف کنید.');
      return;
    }

    final yearText = _yearController.text.trim();
    final year = yearText.isEmpty ? null : int.tryParse(yearText);

    if (yearText.isNotEmpty && year == null) {
      _showMessage('سال پاسخ باید عددی باشد.');
      return;
    }

    final model = CreateDetailedAnswerModel(
      questionId: state.selectedEntity!.id,
      answerText: _buildAnswerText(state),
      answerAuthor: _authorController.text.trim().isEmpty
          ? null
          : _authorController.text.trim(),
      answerYear: year,
      images: state.images,
      blocks: state.blocks,
    );

    context.read<ContentManagementBloc>().add(
      SubmitDetailedAnswerEvent(
        questionId: state.selectedEntity!.id,
        model: model,
        files: state.files,
      ),
    );
  }

  void _clearForm() {
    _searchController.clear();
    _authorController.clear();
    _yearController.clear();

    setState(() {
      _hasSearched = false;
      _isChangingQuestion = false;
    });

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
                ? 'پاسخ تشریحی با موفقیت ثبت شد.'
                : 'پاسخ تشریحی با موفقیت ثبت شد. شناسه: $id',
          );

          _clearForm();

          context.read<ContentManagementBloc>().add(
            ResetContentManagementEvent(),
          );
        }

        if (state.status == ContentManagementStatus.error) {
          _showMessage(
            state.errorMessage ?? 'خطا در انجام عملیات.',
          );
        }
      },
      builder: (context, state) {
        final isSubmitting =
            state.status == ContentManagementStatus.submitting;

        final isSearching =
            state.status == ContentManagementStatus.searching;

        final selectedQuestion = state.selectedEntity;

        return Scaffold(
          appBar: AppBar(
            centerTitle: true,
            title: const Text('ثبت پاسخ تشریحی'),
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
                      '۱. انتخاب سؤال',
                      Icons.help_outline,
                    ),
                    const SizedBox(height: 12),

                    if (selectedQuestion != null) ...[
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Row(
                                children: [
                                  Icon(Icons.check_circle_outline),
                                  SizedBox(width: 8),
                                  Text(
                                    'سؤال انتخاب‌شده',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(selectedQuestion.title),
                              const SizedBox(height: 12),
                              OutlinedButton.icon(
                                onPressed: isSubmitting
                                    ? null
                                    : () {
                                        setState(() {
                                          _isChangingQuestion = true;
                                          _hasSearched = false;
                                          _searchController.clear();
                                        });
                                      },
                                icon: const Icon(Icons.swap_horiz),
                                label: const Text('تغییر سؤال'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],

                    if (selectedQuestion == null ||
                        _isChangingQuestion) ...[
                      if (_isChangingQuestion) ...[
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton(
                            onPressed: () {
                              setState(() {
                                _isChangingQuestion = false;
                                _hasSearched = false;
                              });
                            },
                            child: const Text('انصراف از تغییر سؤال'),
                          ),
                        ),
                      ],
                      TextField(
                        controller: _searchController,
                        textInputAction: TextInputAction.search,
                        onSubmitted: (_) => _searchQuestions(),
                        decoration: InputDecoration(
                          labelText: 'جست‌وجوی سؤال',
                          hintText: 'عنوان یا بخشی از متن سؤال را وارد کنید',
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: IconButton(
                            onPressed: isSearching || isSubmitting
                                ? null
                                : _searchQuestions,
                            icon: const Icon(Icons.search),
                            tooltip: 'جست‌وجو',
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      if (isSearching)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: CircularProgressIndicator(),
                          ),
                        ),

                      if (!isSearching &&
                          _hasSearched &&
                          state.searchResults.isEmpty &&
                          state.status != ContentManagementStatus.error)
                        const Padding(
                          padding: EdgeInsets.all(12),
                          child: Text(
                            'سؤالی با این عبارت پیدا نشد.',
                            textAlign: TextAlign.center,
                          ),
                        ),

                      if (!isSearching && state.searchResults.isNotEmpty)
                        Card(
                          child: Column(
                            children: state.searchResults.map((entity) {
                              return ListTile(
                                leading: const Icon(
                                  Icons.help_outline,
                                ),
                                title: Text(entity.title),
                                trailing: const Icon(
                                  Icons.arrow_forward_ios,
                                  size: 16,
                                ),
                                onTap: isSubmitting
                                    ? null
                                    : () => _selectQuestion(entity),
                              );
                            }).toList(),
                          ),
                        ),
                    ],

                    const SizedBox(height: 28),

                    _buildSectionTitle(
                      '۲. محتوای پاسخ',
                      Icons.edit_note,
                    ),
                    const SizedBox(height: 12),

                    const ContentBlockEditor(),

                    const SizedBox(height: 28),

                    _buildSectionTitle(
                      '۳. مشخصات پاسخ',
                      Icons.info_outline,
                    ),
                    const SizedBox(height: 12),

                    TextFormField(
                      controller: _authorController,
                      textDirection: TextDirection.rtl,
                      decoration: const InputDecoration(
                        labelText: 'نویسنده پاسخ (اختیاری)',
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 12),

                    TextFormField(
                      controller: _yearController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'سال پاسخ (اختیاری)',
                        border: OutlineInputBorder(),
                      ),
                    ),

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
                            ? 'در حال ثبت پاسخ...'
                            : 'ثبت پاسخ تشریحی',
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