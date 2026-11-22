class AppRoutes {
  static const String login = '/login';
  static const String home = '/home';
  static const String profile = '/profile';
  static const String settings = '/settings';
  static const String gradeSelection = '/grade-selection';
  static const String upload = '/upload';

  // Content Management
  static const String contentManagement = '/content-management';
  static const String createQuestion = '/content-management/question';
  static const String createDetailedAnswer =
      '/content-management/detailed-answer';
  static const String createEducationContent =
      '/content-management/education-content';
  static const String educationContentGridEdit = '$educationContentsGrid/:id';
  static const String questionGridEdit = '$questionsGrid/:id';

  // Content Management Grids
  static const String educationContentsGrid =
      '/content-management/education-contents';
  static const String questionsGrid = '/content-management/questions';
  static const String detailedAnswersGrid =
      '/content-management/detailed-answers';

  // مسیرهای صفحات داخلی جهت ثبت در تاریخچه مرورگر (Browser History)
  static const String topics = '/topics';
  static const String quizList = '/quiz-list';
  static const String questionDetail = '/question-detail';
  static const String educationContent = '/education-content';
  static const String educationContentDetail = '/education-content-detail';
  static const String imageViewer = '/image-viewer';
}
