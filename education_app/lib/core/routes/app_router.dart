import 'package:education_app/features/content_management/presentation/pages/education_content_grid_page.dart';
import 'package:education_app/features/content_management/presentation/pages/question_grid_page.dart';
import 'package:education_app/features/content_management/presentation/pages/detailed_answer_grid_page.dart';
import 'package:education_app/features/quiz/presentation/bloc/question_bloc.dart';
import 'package:education_app/features/quiz/presentation/bloc/question_event.dart';
import 'package:education_app/features/quiz/presentation/bloc/question_state.dart';
import 'package:education_app/features/settings/presentation/pages/settings_page.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:education_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:education_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:education_app/features/auth/presentation/pages/login_page.dart';
import 'package:education_app/features/upload/presentation/pages/image_upload_page.dart';
import 'package:education_app/features/content_management/presentation/bloc/content_management_bloc.dart';
import 'package:education_app/features/content_management/presentation/bloc/content_management_event.dart';
import 'package:education_app/features/content_management/presentation/pages/content_management_page.dart';
import 'package:education_app/core/routes/app_routes.dart';
import 'package:education_app/shared/widgets/main_navigation.dart';
import 'package:education_app/features/topics/presentation/pages/topics_page.dart';
import 'package:education_app/features/education/presentation/pages/education_content_list_page.dart';
import 'package:education_app/features/education/presentation/pages/education_content_detail_page.dart';
import 'package:education_app/features/content_management/presentation/pages/education_content_grid_edit_page.dart';
import 'package:education_app/features/content_management/data/models/education_content_grid_item_model.dart';
import 'package:education_app/features/quiz/presentation/pages/quiz_list_page.dart';
import 'package:education_app/features/quiz/presentation/pages/question_detail_page.dart';
import 'package:education_app/features/content_management/presentation/pages/education_content_form_page.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:education_app/core/utils/url_helper.dart';
import 'package:education_app/injection_container.dart';
import 'package:education_app/shared/widgets/dio_network_svg_image.dart';
import 'package:education_app/features/education/presentation/bloc/education_content_bloc.dart';
import 'package:education_app/features/education/domain/entities/education_content.dart';
import 'package:education_app/features/education/data/models/education_content_model.dart';
import 'package:education_app/features/quiz/domain/entities/question.dart';
import 'package:education_app/features/content_management/presentation/pages/question_form_page.dart';
import 'package:education_app/features/content_management/presentation/pages/detailed_answer_form_page.dart';
import 'package:education_app/features/quiz/data/models/question_model.dart';
import 'dart:async';
import 'package:education_app/features/content_management/presentation/bloc/content_review/content_review_bloc.dart';

class AuthRouterRefresh extends ChangeNotifier {
  late final StreamSubscription<AuthState> _subscription;

  AuthRouterRefresh(AuthBloc authBloc) {
    _subscription = authBloc.stream.listen((_) {
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

class AppRouter {
  static final _rootNavigatorKey = GlobalKey<NavigatorState>(
    debugLabel: 'root',
  );

  static GoRouter? _router;
  static AuthRouterRefresh? _authRouterRefresh;

  static GoRouter createRouter(BuildContext context) {
    GoRouter.optionURLReflectsImperativeAPIs = true;
    if (_router != null) {
      return _router!;
    }

    final authBloc = context.read<AuthBloc>();
    _authRouterRefresh = AuthRouterRefresh(authBloc);

    _router = _createRouter(authBloc);

    return _router!;
  }

  static GoRouter get router {
    if (_router == null) {
      throw StateError(
        'AppRouter has not been initialized. '
        'Call AppRouter.createRouter(context) first.',
      );
    }

    return _router!;
  }

  static GoRouter _createRouter(AuthBloc authBloc) {
    return GoRouter(
      navigatorKey: _rootNavigatorKey,
      debugLogDiagnostics: true,
      initialLocation: '/splash',
      refreshListenable: _authRouterRefresh,

      redirect: (context, state) {
        final authState = authBloc.state;
        final location = state.matchedLocation;

        debugPrint(
          '>>> ROUTER REDIRECT | uri=${state.uri} | matched=$location | auth=${authState.runtimeType}',
        );

        final isSplash = location == '/splash';
        final isLogin = location == '/login';
        final isSettings = location == '/settings';

        // فقط وضعیت اولیه برنامه باید روی Splash بماند.
        // AuthLoading ممکن است هنگام SendOtp یا VerifyOtp نیز رخ دهد
        // و نباید باعث Navigation به Splash شود.
        if (authState is AuthInitial) {
          return isSplash ? null : '/splash';
        }

        if (authState is AuthLoading) {
          return null;
        }

        // کاربر احراز هویت شده نباید بتواند وارد Login یا Splash شود.
        if (authState is AuthAuthenticated) {
          if (isSplash || isLogin) {
            return '/home';
          }

          if ((location == AppRoutes.upload ||
                  location.startsWith(AppRoutes.contentManagement)) &&
              !authState.user.roles.contains('ContentManager')) {
            return AppRoutes.home;
          }

          return null;
        }

        // کاربر احراز هویت نشده فقط اجازه ورود به Login را دارد.
        if (authState is AuthUnauthenticated || authState is AuthError) {
          if (isLogin || isSettings) {
            return null;
          }

          return '/login';
        }

        return null;
      },

      routes: [
        // =================== Splash / Auth Gate ===================
        GoRoute(
          path: '/splash',
          builder: (context, state) => const AuthGateScreen(),
        ),

        // =================== Auth ===================
        GoRoute(path: '/login', builder: (context, state) => const LoginPage()),

        // =================== Main App (Home with bottom nav) ===================
        GoRoute(
          path: '/home',
          builder: (context, state) => const MainNavigationPage(),
        ),
        GoRoute(
          path: '/profile',
          builder: (context, state) => const MainNavigationPage(),
        ),
        // =================== Settings ===================
        GoRoute(
          path: '/settings',
          builder: (context, state) {
            final isAuthenticated = authBloc.state is AuthAuthenticated;

            return isAuthenticated
                ? const MainNavigationPage()
                : const SettingsPage();
          },
        ),

        // =================== Upload ===================
        GoRoute(
          path: '/upload',
          builder: (context, state) => const ImageUploadPage(),
        ),

        // =================== Content Management ===================
        ShellRoute(
          builder: (context, state, child) {
            return MultiBlocProvider(
              providers: [
                BlocProvider<ContentManagementBloc>(
                  create: (_) =>
                      getIt<ContentManagementBloc>()
                        ..add(LoadContentManagementDataEvent()),
                ),
                BlocProvider<ContentReviewBloc>(
                  create: (_) => getIt<ContentReviewBloc>(),
                ),
              ],
              child: child,
            );
          },
          routes: [
            GoRoute(
              path: AppRoutes.contentManagement,
              builder: (context, state) => const ContentManagementPage(),
            ),
            GoRoute(
              path: AppRoutes.createQuestion,
              builder: (context, state) => const QuestionFormPage(),
            ),
            GoRoute(
              path: AppRoutes.createDetailedAnswer,
              builder: (context, state) {
                final extra = state.extra is Map<String, dynamic>
                    ? state.extra as Map<String, dynamic>
                    : null;

                return DetailedAnswerFormPage(
                  questionId: (extra?['questionId'] as num?)?.toInt(),
                  detailedAnswerId: (extra?['detailedAnswerId'] as num?)
                      ?.toInt(),
                );
              },
            ),
            GoRoute(
              path: AppRoutes.createEducationContent,
              builder: (context, state) {
                final extra = state.extra is Map<String, dynamic>
                    ? state.extra as Map<String, dynamic>
                    : null;

                final rawContent = extra?['content'];

                return EducationContentFormPage(
                  initialContent: rawContent is EducationContent
                      ? rawContent
                      : null,
                  packageId: extra?['packageId'] as int?,
                  topicTitle: extra?['topicTitle'] as String?,
                  packageTitle: extra?['packageTitle'] as String?,
                );
              },
            ),
            GoRoute(
              path: AppRoutes.educationContentsGrid,
              builder: (context, state) => const EducationContentGridPage(),
            ),
            GoRoute(
              path: AppRoutes.questionsGrid,
              builder: (context, state) => const QuestionGridPage(),
            ),
            GoRoute(
              path: AppRoutes.detailedAnswersGrid,
              builder: (context, state) => const DetailedAnswerGridPage(),
            ),
            GoRoute(
              path: AppRoutes.educationContentGridEdit,
              builder: (context, state) {
                final item = state.extra as EducationContentGridItemModel;

                return EducationContentGridEditPage(item: item);
              },
            ),
            GoRoute(
              path: AppRoutes.questionGridEdit,
              builder: (context, state) {
                final questionId = int.parse(state.pathParameters['id']!);
                final packageId = state.extra as int;

                return QuestionFormPage(
                  questionId: questionId,
                  packageId: packageId,
                );
              },
            ),
          ],
        ),
        // =================== Topics ===================
        GoRoute(
          path: '/topics',
          builder: (context, state) {
            final extra = state.extra is Map<String, dynamic>
                ? state.extra as Map<String, dynamic>
                : null;

            final packageIdStr = state.uri.queryParameters['packageId'];

            final packageId =
                extra?['packageId'] as int? ??
                (packageIdStr != null ? int.tryParse(packageIdStr) : null) ??
                0;

            final title =
                extra?['title'] as String? ??
                state.uri.queryParameters['title'] ??
                'سر فصل‌ها';

            return TopicsPage(packageId: packageId, title: title);
          },
        ),

        // =================== Education Content List ===================
        GoRoute(
          path: '/education-content',
          builder: (context, state) {
            final extra = state.extra is Map<String, dynamic>
                ? state.extra as Map<String, dynamic>
                : null;

            final topicIdStr = state.uri.queryParameters['topicId'];

            final topicId =
                extra?['topicId'] as int? ??
                (topicIdStr != null ? int.tryParse(topicIdStr) : null) ??
                0;

            final topicTitle =
                extra?['topicTitle'] as String? ??
                state.uri.queryParameters['topicTitle'] ??
                'محتوای آموزشی';

            final packageIdStr = state.uri.queryParameters['packageId'];

            final packageId =
                extra?['packageId'] as int? ??
                (packageIdStr != null ? int.tryParse(packageIdStr) : null);

            final packageTitle =
                extra?['packageTitle'] as String? ??
                state.uri.queryParameters['packageTitle'];

            return EducationContentListPage(
              topicId: topicId,
              topicTitle: topicTitle,
              packageId: packageId,
              packageTitle: packageTitle,
            );
          },
        ),

        // =================== Education Content Detail ===================
        GoRoute(
          path: '/education-content-detail',
          builder: (context, state) {
            final extra = state.extra is Map<String, dynamic>
                ? state.extra as Map<String, dynamic>
                : null;
            final refreshKey = extra?['refreshKey'] as Key?;
            final rawContent = extra?['content'];

            EducationContent? content;

            if (rawContent is EducationContent) {
              content = rawContent;
            } else if (rawContent is Map) {
              try {
                content = EducationContentModel.fromJson(
                  Map<String, dynamic>.from(rawContent),
                );
              } catch (e) {
                debugPrint('Error parsing EducationContent from extra: $e');
              }
            }

            final contentIdStr = state.uri.queryParameters['contentId'];
            final contentId = contentIdStr != null
                ? int.tryParse(contentIdStr)
                : null;

            final topicIdStr = state.uri.queryParameters['topicId'];
            final topicId = topicIdStr != null
                ? int.tryParse(topicIdStr)
                : null;

            final topicTitle =
                extra?['topicTitle'] as String? ??
                state.uri.queryParameters['topicTitle'];

            final packageIdStr = state.uri.queryParameters['packageId'];
            final packageId =
                extra?['packageId'] as int? ??
                (packageIdStr != null ? int.tryParse(packageIdStr) : null);

            final packageTitle =
                extra?['packageTitle'] as String? ??
                state.uri.queryParameters['packageTitle'];

            debugPrint(
              'EducationContentDetail route: '
              'contentId=$contentId, topicId=$topicId',
            );

            if (content != null) {
              return BlocProvider<EducationContentBloc>(
                create: (_) => sl<EducationContentBloc>(),
                child: EducationContentDetailPage(
                  key: refreshKey,
                  content: content,
                  topicId: topicId,
                  topicTitle: topicTitle,
                  packageId: packageId,
                  packageTitle: packageTitle,
                ),
              );
            }

            if (contentId != null && contentId > 0) {
              return BlocProvider<EducationContentBloc>(
                create: (_) => sl<EducationContentBloc>(),
                child: EducationContentDetailPage(
                  key: refreshKey,
                  contentId: contentId,
                  topicId: topicId,
                  topicTitle: topicTitle,
                  packageId: packageId,
                  packageTitle: packageTitle,
                ),
              );
            }

            return Scaffold(
              appBar: AppBar(title: const Text('محتوای آموزشی')),
              body: const Center(child: Text('اطلاعات محتوا در دسترس نیست.')),
            );
          },
        ),
        // =================== Quiz List ===================
        GoRoute(
          path: '/quiz-list',
          builder: (context, state) {
            final extra = state.extra is Map<String, dynamic>
                ? state.extra as Map<String, dynamic>
                : null;

            final topicIdStr = state.uri.queryParameters['topicId'];

            final topicId =
                extra?['topicId'] as int? ??
                (topicIdStr != null ? int.tryParse(topicIdStr) : null) ??
                0;

            final topicTitle =
                extra?['topicTitle'] as String? ??
                state.uri.queryParameters['topicTitle'] ??
                'لیست آزمون';

            final packageIdStr = state.uri.queryParameters['packageId'];

            final packageId =
                extra?['packageId'] as int? ??
                (packageIdStr != null ? int.tryParse(packageIdStr) : null);

            final packageTitle =
                extra?['packageTitle'] as String? ??
                state.uri.queryParameters['packageTitle'];

            return QuizListPage(
              topicId: topicId,
              topicTitle: topicTitle,
              packageId: packageId,
              packageTitle: packageTitle,
            );
          },
        ),

        // =================== Question Detail ===================
        GoRoute(
          path: '/question-detail',
          builder: (context, state) {
            final extra = state.extra is Map<String, dynamic>
                ? state.extra as Map<String, dynamic>
                : null;

            // Essential state comes from the URL.
            final questionIdStr = state.uri.queryParameters['questionId'];
            final topicIdStr = state.uri.queryParameters['topicId'];

            final questionId = questionIdStr != null
                ? int.tryParse(questionIdStr)
                : null;

            final topicId = topicIdStr != null
                ? int.tryParse(topicIdStr)
                : null;

            // Optional optimization: use the Question object from extra
            // when navigating normally. On refresh, extra is unavailable
            // and QuestionDetailPage loads the question by ID.
            final rawQuestion = extra?['question'];

            Question? question;

            if (rawQuestion is Question) {
              question = rawQuestion;
            } else if (rawQuestion is Map) {
              try {
                question = QuestionModel.fromJson(
                  Map<String, dynamic>.from(rawQuestion),
                );
              } catch (e) {
                debugPrint('Error parsing Question from extra: $e');
              }
            }

            final rawIndex = extra?['index'];

            final index = (rawIndex is num)
                ? rawIndex.toInt()
                : (rawIndex != null ? int.tryParse('$rawIndex') ?? 1 : 1);

            final topicTitle =
                extra?['topicTitle'] as String? ??
                state.uri.queryParameters['topicTitle'];

            final packageIdStr = state.uri.queryParameters['packageId'];

            final packageId =
                extra?['packageId'] as int? ??
                (packageIdStr != null ? int.tryParse(packageIdStr) : null);

            final packageTitle =
                extra?['packageTitle'] as String? ??
                state.uri.queryParameters['packageTitle'];

            // questionId and topicId are required for a refresh-safe URL.
            if (questionId == null || topicId == null || topicId <= 0) {
              return Scaffold(
                appBar: AppBar(title: const Text('سوال')),
                body: const Center(
                  child: Text('شناسه سوال یا سرفصل معتبر نیست.'),
                ),
              );
            }

            return BlocProvider(
              create: (_) => getIt<QuestionBloc>(),
              child: QuestionDetailPage(
                question: question,
                questionId: questionId,
                index: index,
                topicId: topicId,
                topicTitle: topicTitle,
                packageId: packageId,
                packageTitle: packageTitle,
              ),
            );
          },
        ),

        // =================== Image Viewer ===================
        GoRoute(
          path: '/image-viewer',
          builder: (context, state) {
            final extra = state.extra is Map<String, dynamic>
                ? state.extra as Map<String, dynamic>
                : null;

            final questionIdStr = state.uri.queryParameters['questionId'];

            final topicIdStr = state.uri.queryParameters['topicId'];

            final questionId = questionIdStr != null
                ? int.tryParse(questionIdStr)
                : null;

            final topicId = topicIdStr != null
                ? int.tryParse(topicIdStr)
                : null;

            final imageType =
                state.uri.queryParameters['imageType'] ?? 'question';

            final answerIdStr = state.uri.queryParameters['answerId'];
            final rawAnswerId = extra?['answerId'];

            final answerId = rawAnswerId is num
                ? rawAnswerId.toInt()
                : (rawAnswerId != null
                      ? int.tryParse('$rawAnswerId')
                      : (answerIdStr != null
                            ? int.tryParse(answerIdStr)
                            : null));

            final imageUrl =
                extra?['imageUrl'] as String? ??
                state.uri.queryParameters['imageUrl'] ??
                '';

            final title =
                extra?['title'] as String? ??
                state.uri.queryParameters['title'] ??
                'تصویر';

            final rawQuestion = extra?['question'];

            Question? question;

            if (rawQuestion is Question) {
              question = rawQuestion;
            } else if (rawQuestion is Map) {
              try {
                question = QuestionModel.fromJson(
                  Map<String, dynamic>.from(rawQuestion),
                );
              } catch (e) {
                debugPrint(
                  'Error parsing Question from image viewer extra: $e',
                );
              }
            }

            final rawIndex = extra?['index'];

            final index = (rawIndex is num)
                ? rawIndex.toInt()
                : (rawIndex != null ? int.tryParse('$rawIndex') ?? 1 : 1);

            final topicTitle =
                extra?['topicTitle'] as String? ??
                state.uri.queryParameters['topicTitle'];

            final packageIdStr = state.uri.queryParameters['packageId'];

            final packageId =
                extra?['packageId'] as int? ??
                (packageIdStr != null ? int.tryParse(packageIdStr) : null);

            final packageTitle =
                extra?['packageTitle'] as String? ??
                state.uri.queryParameters['packageTitle'];

            return _ImageViewerPage(
              imageUrl: imageUrl,
              title: title,
              question: question,
              questionId: questionId,
              topicId: topicId,
              imageType: imageType,
              answerId: answerId,
              index: index,
              topicTitle: topicTitle,
              packageId: packageId,
              packageTitle: packageTitle,
            );
          },
        ),
      ],

      errorBuilder: (context, state) => const MainNavigationPage(),
    );
  }
}

class AuthGateScreen extends StatelessWidget {
  const AuthGateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}

class _ImageViewerPage extends StatefulWidget {
  final String imageUrl;
  final String title;

  final Question? question;
  final int? questionId;
  final int? topicId;
  final String imageType;
  final int? answerId;

  final int? index;
  final String? topicTitle;
  final int? packageId;
  final String? packageTitle;

  const _ImageViewerPage({
    required this.imageUrl,
    required this.title,
    this.question,
    this.questionId,
    this.topicId,
    required this.imageType,
    this.answerId,
    this.index,
    this.topicTitle,
    this.packageId,
    this.packageTitle,
  });

  @override
  State<_ImageViewerPage> createState() => _ImageViewerPageState();
}

class _ImageViewerPageState extends State<_ImageViewerPage> {
  Question? _question;
  String _imageUrl = '';
  bool _loadRequested = false;

  @override
  void initState() {
    super.initState();

    _question = widget.question;
    _imageUrl = widget.imageUrl;

    if (_question != null && _imageUrl.isEmpty) {
      _imageUrl = _resolveImage(_question!);
    }
  }

  String _resolveImage(Question question) {
    if (widget.imageType == 'question') {
      return question.fullPageImage ?? '';
    }

    if (widget.imageType == 'answer') {
      final answerId = widget.answerId;

      if (answerId == null) return '';

      for (final answer in question.detailedAnswers) {
        if (answer.id == answerId) {
          return answer.fullPageImage ?? '';
        }
      }
    }

    return '';
  }

  void _goBackToQuestionDetail(BuildContext context) {
    if (widget.questionId == null ||
        widget.topicId == null ||
        widget.topicId! <= 0) {
      context.go('/home');
      return;
    }

    final uri = Uri(
      path: '/question-detail',
      queryParameters: {
        'questionId': '${widget.questionId}',
        'topicId': '${widget.topicId}',
      },
    ).toString();

    context.go(
      uri,
      extra: {
        'question': _question,
        'index': widget.index,
        'topicId': widget.topicId,
        'topicTitle': widget.topicTitle,
        'packageId': widget.packageId,
        'packageTitle': widget.packageTitle,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: defaultTargetPlatform != TargetPlatform.android,
      onPopInvokedWithResult: (didPop, result) {
        debugPrint(
          'IMAGE VIEWER BACK: didPop=$didPop, platform=$defaultTargetPlatform',
        );

        if (!didPop && defaultTargetPlatform == TargetPlatform.android) {
          _goBackToQuestionDetail(context);
        }
      },
      child: _buildImageViewerContent(context),
    );
  }

  Widget _buildImageViewerContent(BuildContext context) {
    if (_question == null &&
        _imageUrl.isEmpty &&
        !_loadRequested &&
        widget.questionId != null &&
        widget.topicId != null &&
        widget.topicId! > 0) {
      _loadRequested = true;

      return BlocProvider(
        create: (_) => getIt<QuestionBloc>()
          ..add(
            GetQuestionByIdEvent(
              topicId: widget.topicId!,
              questionId: widget.questionId!,
            ),
          ),
        child: BlocConsumer<QuestionBloc, QuestionState>(
          listener: (context, state) {
            if (state is QuestionDetailLoaded) {
              setState(() {
                _question = state.question;
                _imageUrl = _resolveImage(state.question);
              });
            }
          },
          builder: (context, state) {
            if (state is QuestionDetailLoading || state is QuestionInitial) {
              return _buildLoadingScaffold();
            }

            if (state is QuestionDetailError) {
              return _buildErrorScaffold(state.message);
            }

            return _buildScaffold(context);
          },
        ),
      );
    }

    return _buildScaffold(context);
  }

  Widget _buildLoadingScaffold() {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            _goBackToQuestionDetail(context);
          },
        ),
        title: Text(widget.title, style: const TextStyle(color: Colors.white)),
      ),
      body: const Center(child: CircularProgressIndicator(color: Colors.white)),
    );
  }

  Widget _buildErrorScaffold(String message) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            _goBackToQuestionDetail(context);
          },
        ),
        title: const Text('خطا', style: TextStyle(color: Colors.white)),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            message,
            style: const TextStyle(color: Colors.white),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  Widget _buildScaffold(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            _goBackToQuestionDetail(context);
          },
        ),
        title: Text(widget.title, style: const TextStyle(color: Colors.white)),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return ClipRect(
            child: InteractiveViewer(
              constrained: false,
              panEnabled: true,
              scaleEnabled: true,
              minScale: 0.5,
              maxScale: 5.0,
              child: SizedBox(
                width: constraints.maxWidth,
                height: constraints.maxHeight,
                child: _buildImage(context, _imageUrl),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildImage(BuildContext context, String path) {
    if (path.isEmpty) {
      return const Icon(Icons.broken_image, color: Colors.white, size: 60);
    }

    final resolved = path.startsWith('assets/')
        ? path
        : UrlHelper.resolve(path);

    final isSvg = resolved.toLowerCase().endsWith('.svg');
    final isNetwork = resolved.toLowerCase().startsWith('http');

    if (isNetwork) {
      if (isSvg) {
        return DioNetworkSvgImage(
          imageUrl: resolved,
          height: MediaQuery.of(context).size.height * 0.75,
        );
      }

      return Image.network(
        resolved,
        fit: BoxFit.contain,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;

          return const Center(
            child: CircularProgressIndicator(color: Colors.white),
          );
        },
        errorBuilder: (context, error, stack) =>
            const Icon(Icons.broken_image, color: Colors.white, size: 60),
      );
    }

    if (isSvg) {
      return SvgPicture.asset(
        path,
        height: MediaQuery.of(context).size.height * 0.75,
      );
    }

    return Image.asset(path, fit: BoxFit.contain);
  }
}
