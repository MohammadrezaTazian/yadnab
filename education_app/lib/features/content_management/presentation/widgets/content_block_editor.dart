import 'dart:convert';
import 'dart:typed_data';
import 'package:axiomtext/axiomtext.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:education_app/shared/utils/latex_delimiter_helper.dart';
import 'package:image_picker/image_picker.dart';

import 'package:education_app/features/content_blocks/domain/entities/content_image.dart';
import 'package:education_app/features/content_blocks/presentation/widgets/content_image_viewer.dart';
import 'package:education_app/features/content_management/data/models/content_block_input_model.dart';
import 'package:education_app/features/content_management/data/models/content_file_upload.dart';
import 'package:education_app/features/content_management/data/models/content_image_input_model.dart';
import 'package:education_app/features/content_management/presentation/bloc/content_management_bloc.dart';
import 'package:education_app/features/content_management/presentation/bloc/content_management_event.dart';
import 'package:education_app/features/content_management/presentation/bloc/content_management_state.dart';

class ContentBlockEditor extends StatelessWidget {
  const ContentBlockEditor({super.key});

  Future<void> _pickImage(BuildContext context) async {
    final picker = ImagePicker();

    final image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 90,
    );

    if (image == null || !context.mounted) return;

    context.read<ContentManagementBloc>().add(AddImageBlockEvent(image: image));
  }

  Future<void> _addVideo(BuildContext context) async {
    final controller = TextEditingController();

    final url = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('افزودن ویدئو'),
          content: TextField(
            controller: controller,
            autofocus: true,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(
              labelText: 'آدرس ویدئو',
              hintText: 'https://...',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('انصراف'),
            ),
            FilledButton(
              onPressed: () {
                final value = controller.text.trim();
                if (value.isNotEmpty) {
                  Navigator.pop(dialogContext, value);
                }
              },
              child: const Text('افزودن'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (url == null || !context.mounted) return;

    context.read<ContentManagementBloc>().add(AddVideoBlockEvent(url));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ContentManagementBloc, ContentManagementState>(
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildToolbar(context),
            const SizedBox(height: 16),
            if (state.blocks.isEmpty)
              _buildEmptyState(context)
            else
              ReorderableListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                buildDefaultDragHandles: false,
                itemCount: state.blocks.length,
                onReorderItem: (oldIndex, newIndex) {
                  context.read<ContentManagementBloc>().add(
                    MoveContentBlockEvent(oldIndex, newIndex),
                  );
                },
                itemBuilder: (context, index) {
                  final block = state.blocks[index];

                  return _ContentBlockCard(
                    key: ValueKey(block.localId),
                    index: index,
                    block: block,
                    images: state.images,
                    files: state.files,
                  );
                },
              ),
          ],
        );
      },
    );
  }

  Widget _buildToolbar(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        OutlinedButton.icon(
          onPressed: () {
            context.read<ContentManagementBloc>().add(
              const AddTextBlockEvent(''),
            );
          },
          icon: const Icon(Icons.text_fields),
          label: const Text('متن'),
        ),
        OutlinedButton.icon(
          onPressed: () {
            context.read<ContentManagementBloc>().add(
              const AddLatexBlockEvent(''),
            );
          },
          icon: const Icon(Icons.functions),
          label: const Text('فرمول'),
        ),
        OutlinedButton.icon(
          onPressed: () => _pickImage(context),
          icon: const Icon(Icons.image_outlined),
          label: const Text('تصویر'),
        ),
        OutlinedButton.icon(
          onPressed: () => _addVideo(context),
          icon: const Icon(Icons.video_library_outlined),
          label: const Text('ویدئو'),
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: const Column(
        children: [
          Icon(Icons.post_add, size: 40),
          SizedBox(height: 12),
          Text('هنوز محتوایی اضافه نشده است.', textAlign: TextAlign.center),
          SizedBox(height: 4),
          Text(
            'برای شروع، یکی از انواع محتوا را انتخاب کنید.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _ContentBlockCard extends StatelessWidget {
  final int index;
  final ContentBlockInputModel block;
  final List<ContentImageInputModel> images;
  final List<ContentFileUpload> files;

  const _ContentBlockCard({
    super.key,
    required this.index,
    required this.block,
    required this.images,
    required this.files,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                ReorderableDragStartListener(
                  index: index,
                  child: const Padding(
                    padding: EdgeInsets.all(8),
                    child: Icon(Icons.drag_indicator),
                  ),
                ),
                Expanded(
                  child: Text(
                    _blockTitle(block.blockType),
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                IconButton(
                  tooltip: 'حذف بلوک',
                  onPressed: () {
                    context.read<ContentManagementBloc>().add(
                      RemoveContentBlockEvent(index),
                    );
                  },
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            const Divider(height: 16),
            _buildContent(context),
          ],
        ),
      ),
    );
  }

  String _blockTitle(String type) {
    switch (type) {
      case 'text':
        return 'متن';
      case 'latex':
        return 'فرمول ریاضی';
      case 'image':
        return 'تصویر';
      case 'video':
        return 'ویدئو';
      default:
        return 'محتوا';
    }
  }

  Widget _buildContent(BuildContext context) {
    switch (block.blockType) {
      case 'text':
        return _TextBlockEditor(
          index: index,
          initialText: block.textContent ?? '',
        );

      case 'latex':
        return _LatexBlockEditor(
          index: index,
          initialLatex: block.textContent ?? '',
        );

      case 'image':
        return _ImageBlockEditor(block: block, images: images, files: files);

      case 'video':
        return _VideoBlockEditor(
          index: index,
          initialUrl: block.mediaUrl ?? '',
        );

      default:
        return const Text('نوع این بلوک پشتیبانی نمی‌شود.');
    }
  }
}

class _TextBlockEditor extends StatefulWidget {
  final int index;
  final String initialText;

  const _TextBlockEditor({required this.index, required this.initialText});

  @override
  State<_TextBlockEditor> createState() => _TextBlockEditorState();
}

class _TextBlockEditorState extends State<_TextBlockEditor> {
  late final AxiomTextController _controller;
  late final AxiomContent _initialContent;

  bool _isReady = false;
  String? _lastSavedContent;

  @override
  void initState() {
    super.initState();
    _controller = AxiomTextController();
    _initialContent = _decodeInitialContent(widget.initialText);
  }

  @override
  void didUpdateWidget(covariant _TextBlockEditor oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.initialText == widget.initialText) return;

    // این تغییر نتیجه ذخیره همین ویرایشگر است؛
    // نیازی به بارگذاری مجدد سند نیست.
    if (widget.initialText == _lastSavedContent) {
      _lastSavedContent = null;
      return;
    }

    // تغییر از بیرون ویرایشگر انجام شده است.
    _updateEditorContent(widget.initialText);
  }

  Future<void> _updateEditorContent(String raw) async {
    try {
      await _controller.ready;

      if (!mounted) return;

      await _controller.setContent(_decodeInitialContent(raw));
    } catch (error) {
      debugPrint('Failed to update AxiomText content: $error');
    }
  }

  AxiomContent _decodeInitialContent(String raw) {
    try {
      final decoded = jsonDecode(raw);

      if (decoded is Map &&
          decoded['_format'] == 'axiomtext' &&
          decoded['_version'] == 1 &&
          decoded['document'] is Map) {
        final document = Map<String, dynamic>.from(decoded['document'] as Map);

        return AxiomContent.json(document);
      }
    } on FormatException {
      // Legacy content is loaded as Markdown.
    } on TypeError {
      // Invalid wrapper is preserved as legacy text.
    }

    return AxiomContent.markdown(raw);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_isReady) return;

    try {
      final text = await _controller.getText();

      if (text.trim().isEmpty) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('لطفاً متن را وارد کنید.'),
            duration: Duration(seconds: 2),
          ),
        );
        return;
      }

      final document = await _controller.getJson();

      final value = jsonEncode({
        '_format': 'axiomtext',
        '_version': 1,
        'document': document,
      });

      if (!mounted) return;

      context.read<ContentManagementBloc>().add(
        UpdateContentBlockEvent(index: widget.index, textContent: value),
      );
      _lastSavedContent = value;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('متن ذخیره شد.'),
          duration: Duration(seconds: 1),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ذخیره متن با خطا مواجه شد.'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AxiomTextEditor(
          controller: _controller,
          initialContent: _initialContent,
          placeholder: 'متن محتوای آموزشی را وارد کنید...',
          locale: const Locale('fa'),
          toolbar: AxiomToolbarMode.native,
          theme: AxiomEditorTheme.fromTheme(
            Theme.of(context),
            fontFamily: 'Vazir',
          ),
          shrinkWrap: true,
          minHeight: 240,
          maxHeight: 600,
          onReady: (_) {
            if (mounted) {
              setState(() => _isReady = true);
            }
          },
          onLinkTap: (_) {},
        ),
        const SizedBox(height: 8),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: FilledButton.tonalIcon(
            onPressed: _isReady ? _save : null,
            icon: const Icon(Icons.save_outlined),
            label: const Text('ذخیره متن'),
          ),
        ),
      ],
    );
  }
}

class _LatexBlockEditor extends StatefulWidget {
  final int index;
  final String initialLatex;

  const _LatexBlockEditor({required this.index, required this.initialLatex});

  @override
  State<_LatexBlockEditor> createState() => _LatexBlockEditorState();
}

class _LatexBlockEditorState extends State<_LatexBlockEditor> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialLatex);
  }

  @override
  void didUpdateWidget(covariant _LatexBlockEditor oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.initialLatex != widget.initialLatex) {
      _controller.text = widget.initialLatex;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final value = _controller.text.trim();

    if (value.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('لطفاً فرمول را وارد کنید.'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    context.read<ContentManagementBloc>().add(
      UpdateContentBlockEvent(index: widget.index, textContent: value),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('فرمول ذخیره شد.'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  Widget _buildPreview(BuildContext context) {
    final value = _controller.text.trim();

    if (value.isEmpty) {
      return const Text(
        'پیش‌نمایش فرمول پس از وارد کردن عبارت نمایش داده می‌شود.',
      );
    }

    return Math.tex(
      unwrapLatexDelimiters(value),
      mathStyle: MathStyle.display,
      textStyle: Theme.of(context).textTheme.titleMedium,
      onErrorFallback: (error) {
        return Text(
          'فرمول قابل نمایش نیست: $error',
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _controller,
          minLines: 2,
          maxLines: 5,
          textDirection: TextDirection.ltr,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            hintText: r'مثال: \frac{a}{b} = c',
            border: OutlineInputBorder(),
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: 12),
        Text('پیش‌نمایش:', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(child: _buildPreview(context)),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: FilledButton.tonalIcon(
            onPressed: _save,
            icon: const Icon(Icons.save_outlined),
            label: const Text('ذخیره فرمول'),
          ),
        ),
      ],
    );
  }
}

class _ImageBlockEditor extends StatefulWidget {
  final ContentBlockInputModel block;
  final List<ContentImageInputModel> images;
  final List<ContentFileUpload> files;

  const _ImageBlockEditor({
    required this.block,
    required this.images,
    required this.files,
  });

  @override
  State<_ImageBlockEditor> createState() => _ImageBlockEditorState();
}

class _ImageBlockEditorState extends State<_ImageBlockEditor> {
  late final TextEditingController _altTextController;

  ContentImageInputModel? get _imageMetadata {
    final fileKey = widget.block.fileKey;
    final contentImageId = widget.block.contentImageId;

    for (final image in widget.images) {
      if (fileKey != null && image.fileKey == fileKey) {
        return image;
      }

      if (contentImageId != null && image.contentImageId == contentImageId) {
        return image;
      }
    }

    return null;
  }

  ContentFileUpload? get _file {
    final fileKey = widget.block.fileKey;

    if (fileKey == null) return null;

    for (final file in widget.files) {
      if (file.fileKey == fileKey) return file;
    }

    return null;
  }

  bool get _isExistingImage =>
      widget.block.contentImageId != null &&
      widget.block.imageUrl != null &&
      widget.block.imageUrl!.isNotEmpty;

  @override
  void initState() {
    super.initState();

    _altTextController = TextEditingController(
      text: _imageMetadata?.altText ?? '',
    );
  }

  @override
  void didUpdateWidget(covariant _ImageBlockEditor oldWidget) {
    super.didUpdateWidget(oldWidget);

    final newAltText = _imageMetadata?.altText ?? '';

    if (_altTextController.text != newAltText) {
      _altTextController.text = newAltText;
    }
  }

  @override
  void dispose() {
    _altTextController.dispose();
    super.dispose();
  }

  void _saveMetadata(int imageTypeId) {
    final metadata = _imageMetadata;

    if (metadata == null) return;

    final fileKey = metadata.fileKey;
    final contentImageId = metadata.contentImageId;

    if ((fileKey == null || fileKey.isEmpty) && contentImageId == null) {
      return;
    }

    context.read<ContentManagementBloc>().add(
      UpdateContentImageEvent(
        fileKey: fileKey,
        contentImageId: contentImageId,
        altText: _altTextController.text.trim().isEmpty
            ? null
            : _altTextController.text.trim(),
        imageTypeId: imageTypeId,
      ),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('مشخصات تصویر ذخیره شد.'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  Widget _buildImagePreview(ContentFileUpload? file) {
    if (file != null) {
      return FutureBuilder<Uint8List>(
        future: file.file.readAsBytes(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const SizedBox(
              height: 160,
              child: Center(child: CircularProgressIndicator()),
            );
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return const SizedBox(
              height: 100,
              child: Center(child: Text('نمایش تصویر امکان‌پذیر نیست.')),
            );
          }

          return ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.memory(
              snapshot.data!,
              fit: BoxFit.contain,
              width: double.infinity,
              height: 220,
            ),
          );
        },
      );
    }

    if (_isExistingImage) {
      return ContentImageViewer(
        image: ContentImage(
          id: widget.block.contentImageId!,
          imageUrl: widget.block.imageUrl!,
          displayOrder: widget.block.displayOrder,
          altText: _imageMetadata?.altText,
          imageTypeId: _imageMetadata?.imageTypeId ?? 6,
        ),
        height: 220,
      );
    }

    return const SizedBox(
      height: 100,
      child: Center(
        child: Text(
          'اطلاعات تصویر پیدا نشد. لطفاً این بلوک را حذف و تصویر را دوباره اضافه کنید.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final metadata = _imageMetadata;
    final file = _file;

    if (metadata == null || (file == null && !_isExistingImage)) {
      return const Text(
        'اطلاعات تصویر پیدا نشد. لطفاً این بلوک را حذف و تصویر را دوباره اضافه کنید.',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildImagePreview(file),
        const SizedBox(height: 12),
        TextField(
          controller: _altTextController,
          textDirection: TextDirection.rtl,
          decoration: const InputDecoration(
            labelText: 'توضیح تصویر (Alt Text)',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<int>(
          initialValue: metadata.imageTypeId,
          decoration: const InputDecoration(
            labelText: 'نوع تصویر',
            border: OutlineInputBorder(),
          ),
          items: const [
            DropdownMenuItem(value: 1, child: Text('تصویر کامل')),
            DropdownMenuItem(value: 2, child: Text('شکل')),
            DropdownMenuItem(value: 3, child: Text('نمودار')),
            DropdownMenuItem(value: 4, child: Text('جدول')),
            DropdownMenuItem(value: 5, child: Text('فرمول')),
            DropdownMenuItem(value: 6, child: Text('سایر')),
          ],
          onChanged: (value) {
            if (value != null) {
              _saveMetadata(value);
            }
          },
        ),
        const SizedBox(height: 8),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: FilledButton.tonalIcon(
            onPressed: () => _saveMetadata(metadata.imageTypeId),
            icon: const Icon(Icons.save_outlined),
            label: const Text('ذخیره مشخصات تصویر'),
          ),
        ),
      ],
    );
  }
}

class _VideoBlockEditor extends StatefulWidget {
  final int index;
  final String initialUrl;

  const _VideoBlockEditor({required this.index, required this.initialUrl});

  @override
  State<_VideoBlockEditor> createState() => _VideoBlockEditorState();
}

class _VideoBlockEditorState extends State<_VideoBlockEditor> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialUrl);
  }

  @override
  void didUpdateWidget(covariant _VideoBlockEditor oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.initialUrl != widget.initialUrl) {
      _controller.text = widget.initialUrl;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final value = _controller.text.trim();

    if (value.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('لطفاً آدرس ویدئو را وارد کنید.'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    context.read<ContentManagementBloc>().add(
      UpdateContentBlockEvent(index: widget.index, mediaUrl: value),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('آدرس ویدئو ذخیره شد.'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _controller,
          keyboardType: TextInputType.url,
          textDirection: TextDirection.ltr,
          decoration: const InputDecoration(
            labelText: 'آدرس ویدئو',
            hintText: 'https://...',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: FilledButton.tonalIcon(
            onPressed: _save,
            icon: const Icon(Icons.save_outlined),
            label: const Text('ذخیره آدرس'),
          ),
        ),
      ],
    );
  }
}
