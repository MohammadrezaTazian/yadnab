// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Persian (`fa`).
class AppLocalizationsFa extends AppLocalizations {
  AppLocalizationsFa([String locale = 'fa']) : super(locale);

  @override
  String get appTitle => 'Yadnab | یادناب';

  @override
  String get welcome => 'خوش آمدید';

  @override
  String get toEducationSystem => 'به سامانه آموزشی';

  @override
  String get mobileNumber => 'شماره موبایل';

  @override
  String get verificationCode => 'کد تایید';

  @override
  String get login => 'ورود';

  @override
  String get editPhoneNumber => 'ویرایش شماره موبایل';

  @override
  String get enterCode => 'کد را وارد کنید';

  @override
  String get resendCode => 'ارسال مجدد کد';

  @override
  String get seconds => 'ثانیه';

  @override
  String get home => 'خانه';

  @override
  String get profile => 'پروفایل';

  @override
  String get settings => 'تنظیمات';

  @override
  String get educationAssistant => 'دستیار آموزشی';

  @override
  String get welcomeBack => 'خوش آمدید';

  @override
  String get selectGrade => 'انتخاب مقطع';

  @override
  String get mathematics => 'ریاضیات';

  @override
  String get physics => 'فیزیک';

  @override
  String get chemistry => 'شیمی';

  @override
  String get biology => 'زیست‌شناسی';

  @override
  String get literature => 'ادبیات';

  @override
  String get english => 'زبان انگلیسی';

  @override
  String get firstName => 'نام';

  @override
  String get lastName => 'نام خانوادگی';

  @override
  String get email => 'ایمیل';

  @override
  String get grade => 'مقطع تحصیلی';

  @override
  String get saveChanges => 'ذخیره تغییرات';

  @override
  String get logout => 'خروج';

  @override
  String get phoneNumber => 'شماره تلفن';

  @override
  String get enterFirstName => 'نام خود را وارد کنید';

  @override
  String get enterLastName => 'نام خانوادگی خود را وارد کنید';

  @override
  String get enterEmail => 'ایمیل خود را وارد کنید';

  @override
  String get appearance => 'ظاهر';

  @override
  String get darkMode => 'حالت تاریک';

  @override
  String get fontSize => 'اندازه قلم';

  @override
  String get language => 'زبان';

  @override
  String get persian => 'فارسی';

  @override
  String get englishLang => 'انگلیسی';

  @override
  String get error => 'خطا';

  @override
  String get success => 'موفقیت';

  @override
  String get loading => 'در حال بارگذاری';

  @override
  String get guestSettings => 'تنظیمات مهمان';

  @override
  String get phone => 'شماره موبایل';

  @override
  String get otp => 'کد تایید';

  @override
  String get sendOtp => 'ارسال کد';

  @override
  String get reset => 'بازنشانی';

  @override
  String get resetToDefault => 'بازگشت به تنظیمات پیش‌فرض';

  @override
  String get resetDescription => 'تمام تنظیمات به حالت اولیه برمی‌گردند';

  @override
  String get confirmReset => 'تایید بازنشانی';

  @override
  String get resetConfirmMessage =>
      'آیا مطمئن هستید که می‌خواهید تمام تنظیمات را به حالت پیش‌فرض برگردانید؟';

  @override
  String get cancel => 'لغو';

  @override
  String get resetSuccess => 'تنظیمات با موفقیت بازنشانی شد';

  @override
  String get invalidEmail => 'فرمت ایمیل صحیح نیست';

  @override
  String get phoneRequired => 'شماره تلفن الزامی است';

  @override
  String get invalidPhone => 'شماره تلفن باید 11 رقم و با 09 شروع شود';

  @override
  String get courseTopics => 'سرفصل‌های دوره';

  @override
  String get loadingTopics => 'در حال بارگذاری سرفصل‌ها';

  @override
  String get errorLoadingTopics => 'خطا در بارگذاری سرفصل‌ها';

  @override
  String get retry => 'تلاش مجدد';

  @override
  String get noTopicsAvailable => 'سرفصلی موجود نیست';

  @override
  String get viewDetailedAnswer => 'نمایش پاسخ تشریحی';

  @override
  String get hideDetailedAnswer => 'مخفی کردن پاسخ تشریحی';

  @override
  String get questionYear => 'سال';

  @override
  String get questionDesigner => 'طراح';

  @override
  String get answerAuthor => 'نویسنده پاسخ';

  @override
  String get noQuestions => 'سوال موجود نیست';

  @override
  String get correctOption => 'گزینه صحیح';

  @override
  String get yourSelection => 'انتخاب شما';

  @override
  String get back => 'بازگشت';

  @override
  String questionNumber(int number) {
    return 'سوال $number';
  }

  @override
  String get textView => 'نمایش متنی';

  @override
  String questionNumberOf(int number, int total) {
    return 'سوال $number از $total';
  }

  @override
  String get previousQuestion => 'سوال قبلی';

  @override
  String get nextQuestion => 'سوال بعدی';

  @override
  String get fullImage => 'تصویر کامل';

  @override
  String fullQuestionImage(int number) {
    return 'تصویر کامل سوال $number';
  }

  @override
  String get noFullQuestionImage => 'تصویر کامل برای این سوال ثبت نشده است.';

  @override
  String get backToTextView => 'بازگشت به نمایش متنی';

  @override
  String get text => 'متن';

  @override
  String get image => 'تصویر';

  @override
  String get detailedAnswer => 'پاسخ تشریحی';

  @override
  String detailedAnswerImage(int number) {
    return 'تصویر پاسخ تشریحی سوال $number';
  }

  @override
  String get imageZoomPan => 'قابلیت زوم و جابه‌جایی تصویر';

  @override
  String get resetZoom => 'بازنشانی زوم';

  @override
  String get fullscreen => 'تمام صفحه';

  @override
  String get selectAnswerOption => 'انتخاب گزینه پاسخ';

  @override
  String optionSelected(int option) {
    return 'گزینه $option انتخاب شده';
  }

  @override
  String get option => 'گزینه';

  @override
  String questionProgress(int number, int total) {
    return 'سوال $number از $total';
  }
}
