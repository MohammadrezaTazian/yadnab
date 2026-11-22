import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:responsive_data_grid/responsive_data_grid.dart';

class PersianGridLocalizationsDelegate
    extends LocalizationsDelegate<GridLocalizations> {
  const PersianGridLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'fa';

  @override
  Future<GridLocalizations> load(Locale locale) {
    return SynchronousFuture<GridLocalizations>(_persianGridLocalizations);
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<GridLocalizations> old) =>
      false;
}

const GridLocalizations _persianGridLocalizations = GridLocalizations(
  languageCode: 'fa',
  apply: 'اعمال',
  cancel: 'لغو',
  clear: 'پاک کردن',
  ok: 'تأیید',
  any: 'همه',
  value: 'مقدار',
  state: 'وضعیت',
  doesNotInclude: 'شامل نمی‌شود',
  noEntry: 'بدون مقدار',
  retry: 'تلاش مجدد',
  refresh: 'به‌روزرسانی',
  search: 'جست‌وجو',
  columns: 'ستون‌ها',
  density: 'تراکم نمایش',
  export: 'خروجی',
  loadFailed: 'بارگذاری اطلاعات ناموفق بود.',
  noRecords: 'اطلاعاتی برای نمایش وجود ندارد.',
  groupBy: 'گروه‌بندی بر اساس',
  groupPanelHint: 'یک ستون برای گروه‌بندی انتخاب کنید',
  addGrouping: 'افزودن گروه‌بندی',
  ungroup: 'حذف گروه‌بندی',
  groupColumn: 'گروه‌بندی ستون',
  aggregates: 'تجمیع',
  filter: 'فیلتر',
  filterFrom: 'از تاریخ',
  filterTo: 'تا تاریخ',
  sort: 'مرتب‌سازی',
  columnMenu: 'منوی ستون',
  showGroupPanel: 'نمایش پنل گروه‌بندی',
  hideGroupPanel: 'مخفی کردن پنل گروه‌بندی',
  expandGroup: 'باز کردن گروه',
  collapseGroup: 'بستن گروه',
  sortGroup: 'مرتب‌سازی گروه',
  clearAll: 'پاک کردن همه',
  removeGroup: 'حذف گروه',
  minutes: 'دقیقه',
  sortAscending: 'مرتب‌سازی صعودی',
  sortDescending: 'مرتب‌سازی نزولی',
  clearSort: 'حذف مرتب‌سازی',
  pinLeft: 'ثابت کردن در سمت چپ',
  unpin: 'آزاد کردن ستون',
  hideColumn: 'مخفی کردن ستون',
  autosizeColumn: 'تنظیم خودکار عرض ستون',
  resizeGrid: 'تغییر اندازه گرید',
  expandRow: 'باز کردن ردیف',
  collapseRow: 'بستن ردیف',
  reorderRow: 'تغییر ترتیب ردیف',
  firstPage: 'صفحه اول',
  previousPage: 'صفحه قبلی',
  nextPage: 'صفحه بعدی',
  lastPage: 'صفحه آخر',
  pageSize: 'تعداد ردیف در صفحه',
  applicationError: 'خطای برنامه',
  dataGrid: 'جدول اطلاعات',
  filterTitle: _filterTitle,
  pagerRange: _pagerRange,
  pageLabel: _pageLabel,
);

String _filterTitle(String column) => 'فیلتر: $column';

String _pagerRange({required int start, required int end, required int total}) {
  return '${_persianDigits(start)} تا ${_persianDigits(end)} از '
      '${_persianDigits(total)}';
}

String _pageLabel(int page) => 'صفحه ${_persianDigits(page)}';

String _persianDigits(int number) {
  const digits = '۰۱۲۳۴۵۶۷۸۹';

  return number.toString().replaceAllMapped(
    RegExp(r'[0-9]'),
    (match) => digits[int.parse(match.group(0)!)],
  );
}
