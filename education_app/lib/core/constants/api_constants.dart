import 'package:education_app/core/config/config_service.dart';

class ApiConstants {
  static String get baseUrl => ConfigService().apiBaseUrl;

  // Auth endpoints
  static const String sendOtp = '/Auth/send-otp';
  static const String login = '/Auth/login';
  static const String refreshToken = '/Auth/refresh-token';
  static const String session = '/Auth/session';

  // Packages endpoints
  static const String packages = '/Packages';

  // Settings endpoints
  static const String settings = '/Settings';
  static const String theme = '/Settings/theme';
  static const String language = '/Settings/language';
  static const String fontSize = '/Settings/fontsize';

  // User endpoints
  static const String userProfile = '/User/profile';
  static const String updateProfile = '/User/profile';
  static const String educationalLevels =
      '/User/educationallevels'; // previously grades
  // Content management endpoints
  static const String contentSearch = '/ContentManagement/search';
  static const String difficultyLevels = '/ContentManagement/difficulty-levels';
  static const String createQuestion = '/ContentManagement/questions';
  static String getQuestionById(int questionId) => '/Questions/$questionId';
  static String createDetailedAnswer(int questionId) =>
      '/ContentManagement/questions/$questionId/detailed-answer';
  static const String createEducationContent =
      '/ContentManagement/education-contents';
  static const String educationContentsGrid =
      '/ContentManagement/education-contents/grid';
  static const String questionsGrid = '/ContentManagement/questions/grid';
  static const String detailedAnswersGrid =
      '/ContentManagement/detailed-answers/grid';
  static String reviewContent(String contentType, int id) =>
      '/ContentManagement/$contentType/$id/review';

  // Update content endpoints
  static String updateQuestion(int questionId) =>
      '/ContentManagement/questions/$questionId';

  static String updateDetailedAnswer(int detailedAnswerId) =>
      '/ContentManagement/detailed-answers/$detailedAnswerId';

  static String updateEducationContent(int educationContentId) =>
      '/ContentManagement/education-contents/$educationContentId';
}
