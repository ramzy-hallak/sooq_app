// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'تطبيق سوق';

  @override
  String get productsTab => 'المنتجات';

  @override
  String get categoriesTab => 'الفئات';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get noData => 'لا توجد بيانات متاحة حالياً';

  @override
  String get productDetails => 'تفاصيل المنتج';

  @override
  String get addProduct => 'إضافة منتج';
}
