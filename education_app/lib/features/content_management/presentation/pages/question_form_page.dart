import 'dart:convert';
import 'package:axiomtext/axiomtext.dart';
import 'package:education_app/core/routes/app_routes.dart';
import 'package:education_app/shared/utils/latex_delimiter_helper.dart';
import 'package:education_app/shared/utils/axiom_text_search_utils.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/question_detail_model.dart';
import 'package:education_app/features/content_management/data/models/create_question_model.dart';
import 'package:education_app/features/content_management/presentation/bloc/content_management_bloc.dart';
import 'package:education_app/features/content_management/presentation/bloc/content_management_event.dart';
import 'package:education_app/features/content_management/presentation/bloc/content_management_state.dart';
import 'package:education_app/features/content_management/presentation/widgets/content_block_editor.dart';
import 'package:education_app/features/content_management/presentation/widgets/topic_selector.dart';
import 'package:go_router/go_router.dart';

class QuestionFormPage extends StatefulWidget {
  final int? questionId;
  final int? packageId;

  const QuestionFormPage({super.key, this.questionId, this.packageId})
    : assert((questionId == null) == (packageId == null));

  bool get isEditMode => questionId != null;

  @override
  State<QuestionFormPage> createState() => _QuestionFormPageState();
}

class _QuestionFormPageState extends State<QuestionFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _option1Controller = AxiomTextController();
  final _option2Controller = AxiomTextController();
  final _option3Controller = AxiomTextController();
  final _option4Controller = AxiomTextController();

  bool _option1Ready = false;
  bool _option2Ready = false;
  bool _option3Ready = false;
  bool _option4Ready = false;

  String? _option1PendingContent;
  String? _option2PendingContent;
  String? _option3PendingContent;
  String? _option4PendingContent;

  final _designerController = TextEditingController();
  final _yearController = TextEditingController();

  int _correctOption = 1;
  int? _selectedDifficultyLevelId;
  bool _isFormInitialized = false;
  void _goBack(BuildContext context) {
    if (widget.isEditMode) {
      context.go(AppRoutes.questionsGrid);
    } else {
      context.go(AppRoutes.contentManagement);
    }
  }

  @override
  void initState() {
    super.initState();

    if (widget.isEditMode) {
      context.read<ContentManagementBloc>().add(
        LoadQuestionForEditEvent(
          questionId: widget.questionId!,
          packageId: widget.packageId!,
        ),
      );
    }
  }

  Future<void> _populateForm(QuestionDetailModel question) async {
    _option1PendingContent = question.option1;
    _option2PendingContent = question.option2;
    _option3PendingContent = question.option3;
    _option4PendingContent = question.option4;

    _designerController.text = question.questionDesigner ?? '';
    _yearController.text = question.questionYear > 0
        ? question.questionYear.toString()
        : '';

    setState(() {
      _correctOption = question.correctOption;
      _selectedDifficultyLevelId = question.difficultyLevelId;
      _isFormInitialized = true;
    });
    if (_option1Controller.isReady) {
      await _onOptionEditorReady(
        controller: _option1Controller,
        optionNumber: 1,
      );
    }

    if (_option2Controller.isReady) {
      await _onOptionEditorReady(
        controller: _option2Controller,
        optionNumber: 2,
      );
    }

    if (_option3Controller.isReady) {
      await _onOptionEditorReady(
        controller: _option3Controller,
        optionNumber: 3,
      );
    }

    if (_option4Controller.isReady) {
      await _onOptionEditorReady(
        controller: _option4Controller,
        optionNumber: 4,
      );
    }
  }

  AxiomContent _decodeOptionContent(String raw) {
    if (raw.trim().isEmpty) {
      return AxiomContent.markdown('');
    }

    try {
      final decoded = jsonDecode(raw);

      if (decoded is Map &&
          decoded['_format'] == 'axiomtext' &&
          decoded['document'] is Map) {
        return AxiomContent.json(
          Map<String, dynamic>.from(decoded['document'] as Map),
        );
      }
    } catch (_) {
      // داده JSON معتبر نیست؛ به‌عنوان متن قدیمی بررسی می‌شود.
    }

    return AxiomContent.markdown(raw);
  }

  @override
  void dispose() {
    _option1Controller.dispose();
    _option2Controller.dispose();
    _option3Controller.dispose();
    _option4Controller.dispose();
    _designerController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  Future<void> _onOptionEditorReady({
    required AxiomTextController controller,
    required int optionNumber,
  }) async {
    String? pendingContent;

    setState(() {
      switch (optionNumber) {
        case 1:
          _option1Ready = true;
          pendingContent = _option1PendingContent;
          _option1PendingContent = null;
          break;
        case 2:
          _option2Ready = true;
          pendingContent = _option2PendingContent;
          _option2PendingContent = null;
          break;
        case 3:
          _option3Ready = true;
          pendingContent = _option3PendingContent;
          _option3PendingContent = null;
          break;
        case 4:
          _option4Ready = true;
          pendingContent = _option4PendingContent;
          _option4PendingContent = null;
          break;
      }
    });

    if (pendingContent != null && pendingContent!.isNotEmpty) {
      await controller.setContent(_decodeOptionContent(pendingContent!));
    }
  }

  Future<void> _clearForm() async {
    await Future.wait([
      _option1Controller.setContent(AxiomContent.markdown('')),
      _option2Controller.setContent(AxiomContent.markdown('')),
      _option3Controller.setContent(AxiomContent.markdown('')),
      _option4Controller.setContent(AxiomContent.markdown('')),
    ]);

    _designerController.clear();
    _yearController.clear();

    setState(() {
      _correctOption = 1;
      _selectedDifficultyLevelId = null;

      _option1PendingContent = null;
      _option2PendingContent = null;
      _option3PendingContent = null;
      _option4PendingContent = null;
    });

    _formKey.currentState?.reset();
  }

  String _buildQuestionText(ContentManagementState state) {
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
      return 'سؤال تصویری';
    }

    return textParts.join(' ');
  }

  Future<void> _submit(ContentManagementState state) async {
    if (state.status == ContentManagementStatus.submitting) {
      return;
    }
    if (!_option1Ready || !_option2Ready || !_option3Ready || !_option4Ready) {
      _showMessage('لطفاً صبر کنید تا ویرایشگر گزینه‌ها آماده شود.');
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (state.selectedTopicId == null) {
      _showMessage('لطفاً مبحث سؤال را انتخاب کنید.');
      return;
    }

    if (state.blocks.isEmpty) {
      _showMessage('لطفاً حداقل یک بلوک محتوایی اضافه کنید.');
      return;
    }
    final hasInvalidBlock = state.blocks.any((block) {
      if (block.blockType == 'text' || block.blockType == 'latex') {
        return !(block.textContent?.trim().isNotEmpty ?? false);
      }

      if (block.blockType == 'video') {
        return !(block.mediaUrl?.trim().isNotEmpty ?? false);
      }

      if (block.blockType == 'image') {
        // تصویر قبلی که قبلاً در سرور ذخیره شده است.
        if (block.contentImageId != null) {
          return !(block.imageUrl?.trim().isNotEmpty ?? false) ||
              !state.images.any(
                (image) => image.contentImageId == block.contentImageId,
              );
        }

        // تصویر جدید که باید همراه فرم آپلود شود.
        final fileKey = block.fileKey;

        return fileKey == null ||
            !state.images.any((image) => image.fileKey == fileKey) ||
            !state.files.any((file) => file.fileKey == fileKey);
      }
      return true;
    });

    if (hasInvalidBlock) {
      _showMessage('لطفاً تمام بلوک‌های محتوا را تکمیل یا حذف کنید.');
      return;
    }

    if (_selectedDifficultyLevelId == null) {
      _showMessage('لطفاً سطح دشواری سؤال را انتخاب کنید.');
      return;
    }

    final yearText = _yearController.text.trim();
    final year = yearText.isEmpty ? null : int.tryParse(yearText);

    if (yearText.isNotEmpty && year == null) {
      _showMessage('سال سؤال باید عددی باشد.');
      return;
    }
    List<String?> options;

    try {
      options = await Future.wait([
        _getStoredOption(_option1Controller),
        _getStoredOption(_option2Controller),
        _getStoredOption(_option3Controller),
        _getStoredOption(_option4Controller),
      ]);
    } catch (_) {
      if (!mounted) return;

      _showMessage('ذخیره محتوای گزینه‌ها با خطا مواجه شد.');
      return;
    }

    if (!mounted) return;

    if (options.any((option) => option == null)) {
      _showMessage('لطفاً متن هر چهار گزینه را وارد کنید.');
      return;
    }
    final model = CreateQuestionModel(
      topicId: state.selectedTopicId!,
      questionText: _buildQuestionText(state),
      option1: options[0]!,
      option2: options[1]!,
      option3: options[2]!,
      option4: options[3]!,
      correctOption: _correctOption,
      difficultyLevelId: _selectedDifficultyLevelId!,
      questionDesigner: _designerController.text.trim().isEmpty
          ? null
          : _designerController.text.trim(),
      questionYear: year,
      images: state.images,
      blocks: state.blocks,
    );

    final bloc = context.read<ContentManagementBloc>();

    if (widget.isEditMode) {
      bloc.add(
        UpdateQuestionEvent(
          questionId: widget.questionId!,
          model: model,
          files: state.files,
        ),
      );
    } else {
      bloc.add(SubmitQuestionEvent(model: model, files: state.files));
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<String?> _getStoredOption(AxiomTextController controller) async {
    final markdown = await controller.getMarkdown();

    if (markdown.trim().isEmpty) {
      return null;
    }

    final document = await controller.getJson();

    return jsonEncode({
      '_format': 'axiomtext',
      '_version': 1,
      'document': document,
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ContentManagementBloc, ContentManagementState>(
      listener: (context, state) async {
        if (widget.isEditMode &&
            !_isFormInitialized &&
            state.status == ContentManagementStatus.ready &&
            state.questionDetail != null &&
            state.editingContentId == widget.questionId) {
          await _populateForm(state.questionDetail!);

          if (!context.mounted) return;
        }
        if (state.status == ContentManagementStatus.success) {
          if (widget.isEditMode) {
            if (state.updatedContentId == widget.questionId) {
              _showMessage('سؤال با موفقیت به‌روزرسانی شد.');
              context.pop(true);
            }
          } else {
            final id = state.createdContentId;

            _showMessage(
              id == null
                  ? 'سؤال با موفقیت ثبت شد.'
                  : 'سؤال با موفقیت ثبت شد. شناسه: $id',
            );

            await _clearForm();

            if (!context.mounted) return;

            context.read<ContentManagementBloc>().add(
              ResetContentManagementEvent(),
            );
          }
        }

        if (state.status == ContentManagementStatus.error) {
          _showMessage(state.errorMessage ?? 'خطا در ثبت سؤال.');
        }
      },
      builder: (context, state) {
        final isSubmitting = state.status == ContentManagementStatus.submitting;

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
              title: Text(widget.isEditMode ? 'ویرایش سؤال' : 'ثبت سؤال'),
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

                      _buildSectionTitle('۲. محتوای سؤال', Icons.edit_note),
                      const SizedBox(height: 12),
                      const ContentBlockEditor(),

                      const SizedBox(height: 28),

                      _buildSectionTitle('۳. گزینه‌های سؤال', Icons.list_alt),
                      const SizedBox(height: 12),

                      _buildOptionField(
                        controller: _option1Controller,
                        label: 'گزینه ۱',
                        optionNumber: 1,
                      ),
                      const SizedBox(height: 12),

                      _buildOptionField(
                        controller: _option2Controller,
                        label: 'گزینه ۲',
                        optionNumber: 2,
                      ),
                      const SizedBox(height: 12),

                      _buildOptionField(
                        controller: _option3Controller,
                        label: 'گزینه ۳',
                        optionNumber: 3,
                      ),
                      const SizedBox(height: 12),

                      _buildOptionField(
                        controller: _option4Controller,
                        label: 'گزینه ۴',
                        optionNumber: 4,
                      ),
                      const SizedBox(height: 20),

                      _buildSectionTitle(
                        '۴. گزینه صحیح',
                        Icons.check_circle_outline,
                      ),
                      const SizedBox(height: 8),

                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: List.generate(4, (index) {
                          final optionNumber = index + 1;

                          return ChoiceChip(
                            label: Text('گزینه $optionNumber'),
                            selected: _correctOption == optionNumber,
                            onSelected: (selected) {
                              if (selected) {
                                setState(() {
                                  _correctOption = optionNumber;
                                });
                              }
                            },
                          );
                        }),
                      ),

                      const SizedBox(height: 28),

                      _buildSectionTitle('۵. مشخصات سؤال', Icons.info_outline),
                      const SizedBox(height: 12),

                      DropdownButtonFormField<int>(
                        key: ValueKey(
                          'difficulty-${state.difficultyLevels.length}-$_selectedDifficultyLevelId',
                        ),
                        initialValue: _selectedDifficultyLevelId,
                        decoration: const InputDecoration(
                          labelText: 'سطح دشواری',
                          border: OutlineInputBorder(),
                        ),
                        items: state.difficultyLevels.map((level) {
                          return DropdownMenuItem<int>(
                            value: level.id,
                            child: Text(level.name),
                          );
                        }).toList(),
                        onChanged: isSubmitting
                            ? null
                            : (value) {
                                setState(() {
                                  _selectedDifficultyLevelId = value;
                                });
                              },
                        validator: (value) {
                          if (value == null) {
                            return 'سطح دشواری را انتخاب کنید.';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 12),

                      TextFormField(
                        controller: _designerController,
                        decoration: const InputDecoration(
                          labelText: 'طراح سؤال (اختیاری)',
                          border: OutlineInputBorder(),
                        ),
                      ),

                      const SizedBox(height: 12),

                      TextFormField(
                        controller: _yearController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'سال سؤال (اختیاری)',
                          border: OutlineInputBorder(),
                        ),
                      ),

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
                              ? (widget.isEditMode
                                    ? 'در حال به‌روزرسانی سؤال...'
                                    : 'در حال ثبت سؤال...')
                              : (widget.isEditMode
                                    ? 'به‌روزرسانی سؤال'
                                    : 'ثبت سؤال'),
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

  Widget _buildOptionField({
    required AxiomTextController controller,
    required String label,
    required int optionNumber,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        AxiomTextEditor(
          controller: controller,
          initialContent: AxiomContent.markdown(''),
          placeholder: 'متن $label را وارد کنید...',
          locale: const Locale('fa'),
          toolbar: AxiomToolbarMode.native,
          theme: AxiomEditorTheme.fromTheme(
            Theme.of(context),
            fontFamily: 'Vazir',
          ),
          shrinkWrap: true,
          minHeight: 120,
          maxHeight: 400,
          onReady: (readyController) {
            _onOptionEditorReady(
              controller: readyController,
              optionNumber: optionNumber,
            );
          },
          onLinkTap: (_) {},
        ),
      ],
    );
  }
}
