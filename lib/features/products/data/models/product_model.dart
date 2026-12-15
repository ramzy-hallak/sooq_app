import '../../domain/entities/product_entity.dart'; // استيراد كيان ProductEntity ليرث منه الموديل

class ProductModel extends ProductEntity {
  // تعريف موديل المنتج في طبقة Data كامتداد لـ ProductEntity
  const ProductModel({
    // باني ثابت يستقبل الحقول المطلوبة والاختيارية ويمررها لـ super
    required super.id, // تمرير مُعرّف المنتج إلى الكيان الأب
    required super.name, // تمرير اسم المنتج إلى الكيان الأب
    required super.price, // تمرير السعر كنص إلى الكيان الأب
    required super.quantity, // تمرير الكمية كعدد صحيح إلى الكيان الأب
    super.description, // تمرير الوصف الاختياري إلى الكيان الأب
    super.categoryId, // تمرير مُعرّف الفئة الاختياري إلى الكيان الأب
    super.imageUrl, // تمرير رابط الصورة الاختياري إلى الكيان الأب
    super.createdAt, // تمرير تاريخ الإنشاء الاختياري إلى الكيان الأب
    super.updatedAt, // تمرير تاريخ التحديث الاختياري إلى الكيان الأب
  }); // نهاية معاملات الباني

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    // مصنع لتحويل JSON القادم من الـ API إلى ProductModel
    return ProductModel(
      // إرجاع كائن ProductModel بعد تنظيف وتحويل الحقول بأمان
      id: (json['id'] ?? '')
          .toString(), // قراءة id وتحويله لنص (أو نص فارغ إذا كان null)
      name: (json['name'] ?? '')
          .toString(), // قراءة name وتحويله لنص (أو نص فارغ إذا كان null)
      price: _parsePriceString(
        json['price'],
      ), // تحويل السعر إلى String بأمان سواء جاء رقماً أو نصاً
      quantity: _parseInt(
        json['quantity'],
      ), // تحويل الكمية إلى int بأمان مع افتراض 0 عند تعذر التحويل
      description:
          json['description'] as String?, // قراءة الوصف كـ String? بأمان
      categoryId: (json['categoryId'] ?? json['category_id'])
          ?.toString(), // دعم كلا التسميتين camelCase و snake_case للفئة
      imageUrl: (json['imageUrl'] ?? json['image_url'])
          ?.toString(), // دعم كلا التسميتين لرابط الصورة
      createdAt: _parseDateTime(
        json['createdAt'] ?? json['created_at'],
      ), // تحويل تاريخ الإنشاء إلى DateTime? بأمان
      updatedAt: _parseDateTime(
        json['updatedAt'] ?? json['updated_at'],
      ), // تحويل تاريخ التحديث إلى DateTime? بأمان
    ); // نهاية كائن ProductModel المُنشأ
  } // نهاية fromJson

  Map<String, dynamic> toWriteJson() {
    // دالة تجهيز جسم الطلب عند الإنشاء أو التعديل (إرسال السعر كرقم)
    final numPrice =
        num.tryParse(price.trim()) ??
        0; // تحويل السعر النصي إلى رقم num بأمان وإلا 0
    return <String, dynamic>{
      // بناء خريطة JSON الخاصة بحمولة الكتابة
      'name': name, // إرسال اسم المنتج
      'price':
          numPrice, // إرسال السعر كقيمة رقمية (num) كما هو مطلوب في الكتابة
      'quantity': quantity, // إرسال الكمية كعدد صحيح
      if (description != null)
        'description': description, // تضمين الوصف فقط إذا لم يكن null
      if (categoryId != null)
        'categoryId': categoryId, // تضمين معرّف الفئة فقط إذا لم يكن null
      if (imageUrl != null)
        'imageUrl': imageUrl, // تضمين رابط الصورة فقط إذا لم يكن null
    }; // نهاية خريطة JSON
  } // نهاية toWriteJson

  static String _parsePriceString(dynamic value) {
    // دالة مساعدة لتحويل السعر القادم من JSON إلى String
    if (value == null) return '0'; // إذا كانت القيمة null نُرجع '0'
    if (value is num)
      return value.toString(); // إذا كانت رقماً (int/double) نحولها مباشرة لنص
    if (value is String) return value.trim().isEmpty ? '0' : value.trim(); // إذا كانت نصاً ننظف الفراغات أو نُرجع '0' إن كان فارغاً
    return value.toString(); // لأي نوع غير متوقع نحوله إلى نص
  } // نهاية _parsePriceString

  static int _parseInt(dynamic value) {
    // دالة مساعدة لتحويل أي قيمة إلى عدد صحيح int بأمان
    if (value is int) return value; // إذا كانت int أصلاً نُرجعها كما هي
    if (value is num)
      return value.toInt(); // إذا كانت double مثلاً نحولها إلى int
    if (value is String)
      return int.tryParse(value.trim()) ??
          0; // إذا كانت نصاً نحاول تحليله إلى int وإلا 0
    return 0; // القيمة الافتراضية عند الفشل أو null
  } // نهاية _parseInt

  static DateTime? _parseDateTime(dynamic value) {
    // دالة مساعدة لتحويل النصوص التاريخية إلى DateTime?
    if (value is String && value.trim().isNotEmpty) {
      // التحقق أن القيمة نص غير فارغ
      return DateTime.tryParse(
        value.trim(),
      ); // تحليل التاريخ وإرجاع null تلقائياً إذا كانت الصيغة غير صالحة
    } // نهاية التحقق
    return null; // إرجاع null إذا لم يكن هناك تاريخ صالح
  } // نهاية _parseDateTime
} // نهاية كلاس ProductModel
