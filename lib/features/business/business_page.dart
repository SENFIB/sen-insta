import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/app_theme.dart';

class _Product {
  final String id;
  final String name;
  final String price;
  final String description;

  const _Product({
    required this.id,
    required this.name,
    required this.price,
    required this.description,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'price': price,
        'description': description,
      };

  static _Product? fromJson(dynamic data) {
    if (data is Map && data['id'] is String && data['name'] is String) {
      return _Product(
        id: data['id'] as String,
        name: data['name'] as String,
        price: data['price'] is String ? data['price'] as String : '',
        description:
            data['description'] is String ? data['description'] as String : '',
      );
    }
    return null;
  }
}

class BusinessPage extends StatefulWidget {
  final String lang;

  const BusinessPage({super.key, required this.lang});

  @override
  State<BusinessPage> createState() => _BusinessPageState();
}

class _BusinessPageState extends State<BusinessPage> {
  static const String _businessKey = 'sen_insta_business';
  static const String _productsKey = 'sen_insta_products';
  static const int _maxProducts = 200;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _fieldController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();

  List<_Product> _products = [];
  bool _loading = true;

  String tr(String fa, String en, String ar) {
    if (widget.lang == 'en') return en;
    if (widget.lang == 'ar') return ar;
    return fa;
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _fieldController.dispose();
    _descController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final rawBusiness = prefs.getString(_businessKey);
      if (rawBusiness != null) {
        try {
          final data = jsonDecode(rawBusiness);
          if (data is Map) {
            _nameController.text = (data['name'] ?? '').toString();
            _fieldController.text = (data['field'] ?? '').toString();
            _descController.text = (data['description'] ?? '').toString();
            _contactController.text = (data['contact'] ?? '').toString();
          }
        } catch (_) {
          // اطلاعات خراب نادیده گرفته می‌شود.
        }
      }

      final rawProducts = prefs.getStringList(_productsKey) ?? <String>[];
      final loaded = <_Product>[];
      for (final item in rawProducts) {
        try {
          final product = _Product.fromJson(jsonDecode(item));
          if (product != null) loaded.add(product);
        } catch (_) {
          // آیتم خراب نادیده گرفته می‌شود.
        }
      }
      _products = loaded;
    } catch (_) {
      // در صورت خطا، فرم خالی می‌ماند.
    }
    if (!mounted) return;
    setState(() => _loading = false);
  }

  Future<void> _saveBusiness() async {
    bool ok = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _businessKey,
        jsonEncode({
          'name': _nameController.text.trim(),
          'field': _fieldController.text.trim(),
          'description': _descController.text.trim(),
          'contact': _contactController.text.trim(),
        }),
      );
    } catch (_) {
      ok = false;
    }
    if (!mounted) return;
    _snack(
      ok
          ? tr(
              'اطلاعات کسب‌وکار ذخیره شد.',
              'Business information saved.',
              'تم حفظ معلومات النشاط.',
            )
          : tr(
              'ذخیره انجام نشد. دوباره تلاش کنید.',
              'Could not save. Please try again.',
              'تعذر الحفظ. حاول مرة أخرى.',
            ),
    );
  }

  Future<bool> _persistProducts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        _productsKey,
        _products.map((p) => jsonEncode(p.toJson())).toList(),
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _addProduct() async {
    if (_products.length >= _maxProducts) {
      _snack(
        tr(
          'به سقف تعداد محصولات رسیده‌اید.',
          'You have reached the product limit.',
          'وصلت إلى الحد الأقصى للمنتجات.',
        ),
      );
      return;
    }

    final result = await showDialog<_Product>(
      context: context,
      builder: (_) => _ProductDialog(lang: widget.lang),
    );

    if (result == null || !mounted) return;

    setState(() {
      _products.insert(0, result);
    });
    final ok = await _persistProducts();
    if (!mounted) return;
    _snack(
      ok
          ? tr('محصول اضافه شد.', 'Product added.', 'تمت إضافة المنتج.')
          : tr(
              'ذخیره انجام نشد. دوباره تلاش کنید.',
              'Could not save. Please try again.',
              'تعذر الحفظ. حاول مرة أخرى.',
            ),
    );
  }

  Future<void> _deleteProduct(String id) async {
    setState(() {
      _products.removeWhere((p) => p.id == id);
    });
    final ok = await _persistProducts();
    if (!mounted) return;
    _snack(
      ok
          ? tr('محصول حذف شد.', 'Product deleted.', 'تم حذف المنتج.')
          : tr(
              'حذف ذخیره نشد. دوباره تلاش کنید.',
              'Could not save the deletion. Please try again.',
              'تعذر حفظ الحذف. حاول مرة أخرى.',
            ),
    );
  }

  Widget _productCard(_Product product) {
    final lines = <String>[];
    if (product.price.isNotEmpty) lines.add(product.price);
    if (product.description.isNotEmpty) lines.add(product.description);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: ListTile(
          leading: const Icon(
            Icons.inventory_2_rounded,
            color: AppTheme.purple,
          ),
          title: Text(
            product.name,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: lines.isEmpty ? null : Text(lines.join('\n')),
          isThreeLine: lines.length > 1,
          trailing: IconButton(
            tooltip: tr('حذف', 'Delete', 'حذف'),
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: Colors.red,
            ),
            onPressed: () => _deleteProduct(product.id),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        Text(
          tr(
            'کسب‌وکار و محصولات',
            'Business and products',
            'النشاط التجاري والمنتجات',
          ),
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          tr(
            'این اطلاعات فقط روی همین دستگاه ذخیره می‌شود و به جایی ارسال نمی‌شود.',
            'This information is stored only on this device and is not sent anywhere.',
            'تُخزَّن هذه المعلومات على هذا الجهاز فقط ولا تُرسل إلى أي جهة.',
          ),
          style: TextStyle(color: theme.hintColor, height: 1.6),
        ),
        const SizedBox(height: 18),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  tr(
                    'اطلاعات کسب‌وکار',
                    'Business information',
                    'معلومات النشاط',
                  ),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _nameController,
                  maxLength: 60,
                  decoration: InputDecoration(
                    labelText: tr(
                      'نام کسب‌وکار',
                      'Business name',
                      'اسم النشاط',
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _fieldController,
                  maxLength: 60,
                  decoration: InputDecoration(
                    labelText: tr(
                      'حوزه فعالیت',
                      'Business field',
                      'مجال النشاط',
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _descController,
                  maxLength: 300,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: tr(
                      'توضیح کوتاه',
                      'Short description',
                      'وصف مختصر',
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _contactController,
                  maxLength: 100,
                  decoration: InputDecoration(
                    labelText: tr(
                      'راه ارتباطی (اختیاری)',
                      'Contact (optional)',
                      'وسيلة التواصل (اختياري)',
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: _saveBusiness,
                  icon: const Icon(Icons.save_rounded),
                  label: Text(tr('ذخیره', 'Save', 'حفظ')),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: Text(
                '${tr('محصولات', 'Products', 'المنتجات')} (${_products.length})',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            FilledButton.icon(
              onPressed: _addProduct,
              icon: const Icon(Icons.add_rounded),
              label: Text(
                tr('افزودن محصول', 'Add product', 'إضافة منتج'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_products.isEmpty)
          Text(
            tr(
              'هنوز محصولی ثبت نشده است.',
              'No products added yet.',
              'لم تتم إضافة منتجات بعد.',
            ),
            style: TextStyle(color: theme.hintColor),
          )
        else
          for (final product in _products) _productCard(product),
        const SizedBox(height: 12),
      ],
    );
  }
}

class _ProductDialog extends StatefulWidget {
  final String lang;

  const _ProductDialog({required this.lang});

  @override
  State<_ProductDialog> createState() => _ProductDialogState();
}

class _ProductDialogState extends State<_ProductDialog> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _price = TextEditingController();
  final TextEditingController _desc = TextEditingController();

  String tr(String fa, String en, String ar) {
    if (widget.lang == 'en') return en;
    if (widget.lang == 'ar') return ar;
    return fa;
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _desc.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    Navigator.pop(
      context,
      _Product(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: name,
        price: _price.text.trim(),
        description: _desc.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(tr('افزودن محصول', 'Add product', 'إضافة منتج')),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _name,
                maxLength: 60,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: tr(
                    'نام محصول',
                    'Product name',
                    'اسم المنتج',
                  ),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _price,
                maxLength: 40,
                decoration: InputDecoration(
                  labelText: tr(
                    'قیمت (اختیاری)',
                    'Price (optional)',
                    'السعر (اختياري)',
                  ),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _desc,
                maxLength: 200,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: tr(
                    'توضیح (اختیاری)',
                    'Description (optional)',
                    'الوصف (اختياري)',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(tr('انصراف', 'Cancel', 'إلغاء')),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(tr('ذخیره', 'Save', 'حفظ')),
        ),
      ],
    );
  }
}
