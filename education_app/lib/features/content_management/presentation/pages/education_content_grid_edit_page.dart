import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:education_app/features/content_management/data/models/education_content_grid_item_model.dart';
import 'package:education_app/features/content_management/presentation/pages/education_content_form_page.dart';
import 'package:education_app/features/education/presentation/bloc/education_content_bloc.dart';
import 'package:education_app/features/education/presentation/bloc/education_content_event.dart';
import 'package:education_app/features/education/presentation/bloc/education_content_state.dart';
import 'package:education_app/injection_container.dart';

class EducationContentGridEditPage extends StatelessWidget {
  final EducationContentGridItemModel item;

  const EducationContentGridEditPage({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          getIt<EducationContentBloc>()
            ..add(GetEducationContentByIdEvent(item.educationContentId)),
      child: BlocBuilder<EducationContentBloc, EducationContentState>(
        builder: (context, state) {
          if (state is EducationContentDetailLoaded) {
            return EducationContentFormPage(
              key: ValueKey(state.content.id),
              initialContent: state.content,
              packageId: item.packageId,
              topicTitle: item.topicTitle,
              packageTitle: item.packageName,
              returnToGrid: true,
            );
          }

          if (state is EducationContentError) {
            return Scaffold(
              appBar: AppBar(title: const Text('ویرایش محتوای آموزشی')),
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(state.message, textAlign: TextAlign.center),
                ),
              ),
            );
          }

          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        },
      ),
    );
  }
}
