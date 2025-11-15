# 🚀 دليل مرجعي سريع - نظام العروض

## استخدام سريع

### 1️⃣ تحميل العروض مع Filtering
```dart
final provider = Provider.of<QuoteProvider>(context, listen: false);

// تحميل جميع العروض
await provider.loadQuotes();

// تحميل عروض محددة حسب الحالة
await provider.loadQuotes(status: 'sent');

// البحث
await provider.loadQuotes(searchQuery: 'صيانة');

// البحث + الفلترة
await provider.loadQuotes(
  status: 'approved',
  searchQuery: 'محمد',
);

// إعادة تحميل قسري (تجاوز الـ cache)
await provider.refreshQuotes();
```

---

### 2️⃣ الترتيب والفرز
```dart
// ترتيب حسب التاريخ (تنازلي)
provider.setSorting('createdAt', descending: true);

// ترتيب حسب المبلغ (تصاعدي)
provider.setSorting('totalAmount', descending: false);

// ترتيب حسب الحالة
provider.setSorting('status');

// تبديل الترتيب (عكس الاتجاه)
provider.setSorting('createdAt');
```

---

### 3️⃣ العمليات على العروض
```dart
// إنشاء عرض
final newQuote = Quote(
  id: 1,
  customerId: 1,
  quoteNumber: 'QT-001',
  status: 'draft',
  totalAmount: 5000,
  description: 'صيانة محرك',
  createdAt: DateTime.now(),
);
await provider.createQuote(newQuote);

// تحديث العرض
final updated = newQuote.copyWith(
  status: 'sent',
  updatedAt: DateTime.now(),
);
await provider.updateQuote(updated);

// تغيير الحالة مباشرة
await provider.updateQuoteStatus(1, 'approved');

// حذف عرض واحد
await provider.deleteQuote(1);

// نسخ عرض
final copy = await provider.duplicateQuote(newQuote);
```

---

### 4️⃣ العمليات الجماعية
```dart
// تحديد عرض
provider.toggleQuoteSelection(quoteId);

// تحديد جميع العروض المرئية
provider.selectAllVisibleQuotes();

// مسح التحديد
provider.clearSelection();

// حذف جميع العروض المختارة
await provider.deleteSelectedQuotes();

// عدد العروض المختارة
print(provider.selectionCount);

// هل هناك تحديدات؟
if (provider.hasSelection) {
  // افعل شيئاً
}
```

---

### 5️⃣ الإحصائيات
```dart
final stats = provider.quoteStats;

// الإحصائيات المتاحة:
print(stats['totalQuotes']);      // عدد جميع العروض
print(stats['approvedQuotes']);   // المعتمدة
print(stats['sentQuotes']);       // المرسلة
print(stats['rejectedQuotes']);   // المرفوضة
print(stats['draftQuotes']);      // المسودات
print(stats['expiredQuotes']);    // المنتهية الصلاحية
print(stats['totalValue']);       // الإجمالي
print(stats['acceptedValue']);    // قيمة المعتمدة
print(stats['pendingValue']);     // قيمة المعلقة
```

---

### 6️⃣ خصائص Quote
```dart
final quote = Quote(...);

// الخصائص الأساسية
quote.id              // رقم العرض الداخلي
quote.quoteNumber     // رقم العرض (QT-001)
quote.status          // الحالة (draft, sent, approved, rejected, expired)
quote.totalAmount     // المبلغ الإجمالي
quote.description     // الوصف
quote.createdAt       // تاريخ الإنشاء

// الخصائص الإضافية
quote.customerName    // اسم العميل
quote.customerEmail   // بريد العميل
quote.expiryDate      // تاريخ انتهاء الصلاحية
quote.items           // قائمة بنود العرض

// الخصائص المحسوبة
quote.isExpired       // هل انتهت الصلاحية؟
quote.daysUntilExpiry // كم يوم متبقي؟
```

---

## 🎨 استخدام QuoteCard

### مع جميع الميزات:
```dart
QuoteCard(
  quote: quote,
  isSelected: isSelected,
  
  // الأحداث
  onTap: () => navigateToDetail(quote),
  onDelete: () => deleteQuote(quote.id),
  onDuplicate: () => duplicateQuote(quote),
  onShare: () => shareQuote(quote),
  onStatusChanged: () => refreshQuotes(),
  onSelectionChanged: (selected) => toggleSelection(quote.id),
)
```

---

## 🔍 البحث مع Debouncing

```dart
// في TextEditingController
_searchController.addListener(() {
  final query = _searchController.text;
  _onSearchChanged(query);
});

// في الدالة (مع debouncing تلقائي)
void _onSearchChanged(String query) {
  setState(() {
    _searchQuery = query;
  });

  _searchDebounceTimer?.cancel();
  
  if (query.isEmpty) {
    _loadQuotes();
  } else {
    // انتظر 500ms
    _searchDebounceTimer = Timer(
      const Duration(milliseconds: 500),
      _loadQuotes,
    );
  }
}
```

---

## 📊 إنشاء عرض جديد

```dart
final newQuote = Quote(
  id: DateTime.now().millisecondsSinceEpoch,
  customerId: customerId,
  quoteNumber: 'QT-${DateTime.now().year}-001',
  status: 'draft',
  totalAmount: calculateTotal(),
  description: 'وصف العرض',
  createdAt: DateTime.now(),
  expiryDate: DateTime.now().add(Duration(days: 30)),
  customerName: 'أحمد محمد',
  customerEmail: 'ahmed@example.com',
  items: [
    QuoteItem(
      id: 1,
      quoteId: newQuote.id,
      serviceId: 1,
      serviceName: 'صيانة المحرك',
      quantity: 1,
      unitPrice: 500,
      totalPrice: 500,
      notes: 'ملاحظات إضافية',
    ),
  ],
);

await provider.createQuote(newQuote);
```

---

## ⚠️ معالجة الأخطاء

```dart
try {
  await provider.deleteQuote(quoteId);
  if (mounted) {
    SnackBarUtils.showSuccess(context, 'تم الحذف بنجاح');
  }
} catch (e) {
  if (mounted) {
    SnackBarUtils.showError(context, 'خطأ: $e');
  }
}
```

---

## 🎯 حالات الاستخدام الشائعة

### تصفية حسب الحالة فقط
```dart
await provider.loadQuotes(status: 'approved');
```

### البحث فقط (جميع العروض)
```dart
await provider.loadQuotes(searchQuery: 'محمد');
```

### الفلترة + البحث
```dart
await provider.loadQuotes(
  status: 'sent',
  searchQuery: 'سيارة',
);
```

### ترتيب ثم تحميل
```dart
provider.setSorting('totalAmount');
await provider.loadQuotes();
```

---

## 🔄 دورة الحياة الكاملة للعرض

```
1. إنشاء (Create)
   ↓
2. تعديل (Edit/Update)
   ↓
3. إرسال (Send)
   ↓
4. قراءة (View)
   ↓
5. قبول أو رفض (Approve/Reject)
   ↓
6. تنفيذ أو أرشيف (Execute/Archive)
```

---

## 📌 ملاحظات مهمة

### ✅ الصيغ الصحيحة:
```dart
// ✅ صحيح
await provider.loadQuotes(status: 'approved');
provider.setSorting('createdAt');
await provider.deleteQuote(quoteId);

// ❌ خطأ (لا تستخدم)
await provider.loadQuotes('approved');  // غير صحيح
provider.setSorting();                  // ناقص
```

### ⚡ النقاط الأداء:
- الـ Caching يعمل تلقائياً (5 دقائق)
- الـ Debouncing يقلل API calls بـ 80%
- استخدم `refreshQuotes()` فقط عند الحاجة

### 🛡️ الأمان:
- دائماً تحقق من `mounted` قبل setState
- استخدم `try-catch` حول عمليات async
- فعّل التأكيدات قبل العمليات الحساسة

---

## 🐛 استكشاف الأخطاء

### العرض لا يظهر؟
```dart
// 1. تحقق من تحميل البيانات
debugPrint('Quotes: ${provider.quotes.length}');

// 2. تحقق من الفلاتر
debugPrint('Status: $_selectedStatus');
debugPrint('Search: $_searchQuery');

// 3. تحقق من الأخطاء
debugPrint('Error: ${provider.error}');
```

### البحث بطيء؟
```dart
// تحقق من الـ debounce timer
debugPrint('Timer active: ${_searchDebounceTimer?.isActive}');
```

### عدم ظهور التحديثات؟
```dart
// استخدم:
await provider.refreshQuotes();  // بدل:
await provider.loadQuotes();     // (يستخدم cache)
```

---

## 📚 المراجع الإضافية

- `quote_model.dart` - نموذج البيانات
- `quote_provider.dart` - إدارة الحالة
- `quote_card.dart` - مكون البطاقة
- `quote_management_page.dart` - الصفحة الرئيسية
- `QUOTES_IMPROVEMENTS_REPORT.md` - التقرير الكامل

---

**آخر تحديث**: 2024  
**الإصدار**: v2.0