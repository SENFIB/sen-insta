import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/web_research.dart';

class ContentPage extends StatefulWidget {
  final String lang;
  const ContentPage({super.key, required this.lang});
  @override
  State<ContentPage> createState() => _ContentPageState();
}

class _ContentPageState extends State<ContentPage> {
  static const String _draftsKey = 'sen_insta_drafts';
  static const String _businessKey = 'sen_insta_business';
  static const String _productsKey = 'sen_insta_products';
  static const int _maxDrafts = 100;

  // جمله‌های شروع: برای هر هدف چند سبک مختلف (فقط کمی از آن‌ها سؤال است)
  static const Map<String, Map<String, List<String>>> _hooks = {
    'fa': {
      'engage': [
        'اگر عاشق {t} هستید، این پست مخصوص شماست.',
        '{t}؛ همان چیزی که هر روز بیشتر دوستش داریم.',
        'امروز می‌خواهیم کمی درباره {t} حرف بزنیم.',
        'یک لحظه مکث کنید و به {t} فکر کنید.',
        '{t}؛ انتخابی که دل را می‌برد.',
        'گاهی یک چیز ساده مثل {t} حال آدم را عوض می‌کند.',
        'نظر شما درباره {t} چیست؟',
        'داستان امروز ما: {t}.',
      ],
      'sell': [
        'فرصت ویژه برای {t} شروع شد!',
        'جدیدترین {t} حالا در دسترس است.',
        'اگر دنبال {t} با کیفیت می‌گردید، درست آمده‌اید.',
        '{t}؛ انتخابی که پشیمانی ندارد.',
        'موجودی {t} محدود است؛ عجله کنید!',
        'سفارش {t} حالا ساده‌تر از همیشه است.',
        '{t} خوب، سال‌ها همراه شماست.',
        'معرفی {t} برای کسانی که بهترین را می‌خواهند.',
      ],
      'inform': [
        'چند نکته کوتاه و مفید درباره {t}',
        'قبل از هر کاری درباره {t} این را بدانید.',
        'همه‌چیز درباره {t} در چند خط.',
        'نکته امروز: {t}',
        'چیزهایی که باید درباره {t} بدانید.',
        'درباره {t} چه می‌دانید؟',
        'راهنمای سریع {t}؛ ذخیره‌اش کنید.',
        'اشتباه رایج درباره {t} را می‌دانید؟',
      ],
    },
    'en': {
      'engage': [
        'If you love {t}, this post is for you.',
        '{t}: the thing we never get tired of.',
        'Today we want to talk a little about {t}.',
        'Take a second and think about {t}.',
        '{t}: a choice that wins hearts.',
        'Sometimes something simple like {t} changes the whole day.',
        'What is your take on {t}?',
        'Today we share a story: {t}.',
      ],
      'sell': [
        'A special offer on {t} just started!',
        'The latest {t} is now available.',
        'Looking for quality {t}? You are in the right place.',
        '{t}: a choice you will not regret.',
        'Limited stock of {t}, hurry!',
        'Ordering {t} is easier than ever.',
        'A good {t} stays with you for years.',
        'Meet {t}, made for those who want the best.',
      ],
      'inform': [
        'A few short and useful notes about {t}',
        'Before anything else, know this about {t}.',
        'Everything about {t} in a few lines.',
        'Tip of the day: {t}',
        'Things you should know about {t}.',
        'What do you know about {t}?',
        'Quick guide to {t}; save it.',
        'Do you know the common mistake about {t}?',
      ],
    },
    'ar': {
      'engage': [
        'إذا كنتم تحبون {t} فهذا المنشور لكم.',
        '{t}؛ الشيء الذي لا نمل منه.',
        'اليوم نريد أن نتحدث قليلاً عن {t}.',
        'توقفوا لحظة وفكروا في {t}.',
        '{t}؛ خيار يأسر القلوب.',
        'أحياناً شيء بسيط مثل {t} يغيّر اليوم كله.',
        'ما رأيكم في {t}؟',
        'حكاية اليوم: {t}.',
      ],
      'sell': [
        'بدأ العرض الخاص على {t}!',
        'أحدث {t} متوفر الآن.',
        'إذا كنتم تبحثون عن {t} بجودة عالية فأنتم في المكان الصحيح.',
        '{t}؛ خيار لن تندموا عليه.',
        'الكمية محدودة من {t}، سارعوا!',
        'طلب {t} أصبح أسهل من أي وقت.',
        '{t} جيد يرافقكم سنوات.',
        'نقدّم لكم {t} لمن يريد الأفضل.',
      ],
      'inform': [
        'ملاحظات قصيرة ومفيدة عن {t}',
        'قبل أي خطوة، اعرفوا هذا عن {t}.',
        'كل شيء عن {t} في أسطر قليلة.',
        'نصيحة اليوم: {t}',
        'أمور يجب أن تعرفوها عن {t}.',
        'ماذا تعرفون عن {t}؟',
        'دليل سريع إلى {t}؛ احفظوه.',
        'هل تعرفون الخطأ الشائع في {t}؟',
      ],
    },
  };

  // جمله‌های میانی: جدا برای هر هدف
  static const Map<String, Map<String, List<String>>> _body = {
    'fa': {
      'engage': [
        'برای ما هر نظر شما مهم است.',
        '{t} فقط یک انتخاب نیست؛ یک سلیقه است.',
        'هر کس برای {t} دلیل خودش را دارد.',
        'تجربه شما از {t} می‌تواند الهام‌بخش دیگران باشد.',
        'کنار هم درباره {t} بیشتر یاد می‌گیریم.',
        'ساده، دوست‌داشتنی و متفاوت.',
        '{t} را با ما تجربه کنید.',
      ],
      'sell': [
        'کیفیت و جزئیات برای ما از همه چیز مهم‌تر است.',
        '{t} را با دقت و برای نیاز شما آماده کرده‌ایم.',
        'ساده، کاربردی و ماندگار.',
        'رضایت شما اولویت ماست.',
        '{t} متناسب با سلیقه و نیاز شما.',
        'تجربه‌ای راحت و مطمئن از {t} را با ما شروع کنید.',
      ],
      'inform': [
        'شناخت {t} به انتخاب بهتر کمک می‌کند.',
        'جزئیات کوچک در {t} تفاوت بزرگ می‌سازد.',
        'قبل از تصمیم، همیشه کیفیت را بررسی کنید.',
        'آگاهی بیشتر یعنی انتخاب بهتر.',
        'اگر درباره {t} تجربه دارید، با ما در میان بگذارید.',
        'در پست‌های بعدی بیشتر درباره {t} می‌گوییم.',
        '{t} را با دید بازتر بشناسید.',
      ],
    },
    'en': {
      'engage': [
        'Every opinion of yours matters to us.',
        '{t} is not just a choice; it is a taste.',
        'Everyone has their own reason for {t}.',
        'Your experience with {t} can inspire others.',
        'Together we learn more about {t}.',
        'Simple, lovable and different.',
        'Experience {t} with us.',
      ],
      'sell': [
        'Quality and details matter most to us.',
        'We prepared {t} carefully for your needs.',
        'Simple, practical and lasting.',
        'Your satisfaction is our priority.',
        '{t} that fits your taste and needs.',
        'Start a comfortable and reliable {t} experience with us.',
      ],
      'inform': [
        'Knowing {t} helps you choose better.',
        'Small details in {t} make a big difference.',
        'Before deciding, always check the quality.',
        'More awareness means a better choice.',
        'If you have experience with {t}, share it with us.',
        'We will say more about {t} in the next posts.',
        'See {t} with a wider view.',
      ],
    },
    'ar': {
      'engage': [
        'رأيكم يهمنا دائماً.',
        '{t} ليس مجرد اختيار؛ إنه ذوق.',
        'لكل شخص سببه الخاص مع {t}.',
        'تجربتكم مع {t} قد تلهم الآخرين.',
        'معاً نتعلم أكثر عن {t}.',
        'بسيط ومحبوب ومختلف.',
        'جرّبوا {t} معنا.',
      ],
      'sell': [
        'الجودة والتفاصيل أهم شيء عندنا.',
        'جهزنا {t} بعناية لتناسب احتياجاتكم.',
        'بسيط وعملي ويدوم.',
        'رضاكم أولويتنا.',
        '{t} يناسب ذوقكم واحتياجاتكم.',
        'ابدؤوا تجربة مريحة وموثوقة مع {t}.',
      ],
      'inform': [
        'معرفة {t} تساعد على الاختيار الأفضل.',
        'التفاصيل الصغيرة في {t} تصنع فرقاً كبيراً.',
        'قبل القرار، تحققوا دائماً من الجودة.',
        'وعي أكبر يعني اختياراً أفضل.',
        'إن كانت لديكم تجربة مع {t} شاركونا بها.',
        'سنحدثكم أكثر عن {t} في المنشورات القادمة.',
        'انظروا إلى {t} بنظرة أوسع.',
      ],
    },
  };

  static const Map<String, Map<String, List<String>>> _cta = {
    'fa': {
      'engage': [
        'نظرتان را در کامنت‌ها بنویسید.',
        'این پست را با یک دوستتان به اشتراک بگذارید.',
        'اگر موافقید، ذخیره‌اش کنید.',
        'کسی را که این را دوست دارد منشن کنید.',
      ],
      'sell': [
        'برای سفارش به دایرکت پیام بدهید.',
        'همین حالا سفارش خود را ثبت کنید.',
        'برای اطلاع از قیمت، «قیمت» را کامنت کنید.',
        'برای جزئیات و موجودی پیام بدهید.',
      ],
      'inform': [
        'اگر مفید بود، ذخیره‌اش کنید.',
        'برای نکات بیشتر، پیج را دنبال کنید.',
        'سؤالی دارید؟ در کامنت‌ها بپرسید.',
        'برای کسی که لازم دارد بفرستید.',
      ],
    },
    'en': {
      'engage': [
        'Tell us your opinion in the comments.',
        'Share this post with a friend.',
        'If you agree, save it.',
        'Tag someone who loves this.',
      ],
      'sell': [
        'Send us a DM to order.',
        'Place your order now.',
        'Comment "price" to get the price.',
        'Message us for details and availability.',
      ],
      'inform': [
        'Save this post if it helped.',
        'Follow the page for more tips.',
        'Have a question? Ask in the comments.',
        'Share it with someone who needs it.',
      ],
    },
    'ar': {
      'engage': [
        'اكتبوا رأيكم في التعليقات.',
        'شاركوا المنشور مع صديق.',
        'إذا وافقتم، احفظوه.',
        'اذكروا شخصاً يحب هذا.',
      ],
      'sell': [
        'للطلب راسلونا على الخاص.',
        'سجّلوا طلبكم الآن.',
        'لمعرفة السعر اكتبوا «السعر» في التعليقات.',
        'راسلونا للتفاصيل والتوفر.',
      ],
      'inform': [
        'إذا أفادكم احفظوه.',
        'لمزيد من النصائح تابعوا الصفحة.',
        'عندكم سؤال؟ اسألوا في التعليقات.',
        'شاركوه مع من يحتاجه.',
      ],
    },
  };

  // هشتگ‌هایی که همیشه شامل موضوع هستند ({t} = موضوع)
  static const Map<String, Map<String, List<String>>> _tagCombos = {
    'fa': {
      'sell': [
        'خرید_{t}',
        'فروش_{t}',
        'قیمت_{t}',
        'سفارش_{t}',
        'خرید_آنلاین_{t}',
      ],
      'engage': [
        'دوستداران_{t}',
        'عاشقان_{t}',
        'ایده_{t}',
        'سلیقه_{t}',
      ],
      'inform': [
        'آموزش_{t}',
        'نکات_{t}',
        'اطلاعات_{t}',
        'آشنایی_با_{t}',
      ],
    },
    'en': {
      'sell': [
        'buy{t}',
        'shop{t}',
        '{t}store',
        'best{t}',
        '{t}forsale',
      ],
      'engage': [
        '{t}lovers',
        '{t}community',
        '{t}ideas',
        '{t}style',
      ],
      'inform': [
        '{t}tips',
        'learn{t}',
        '{t}facts',
        '{t}guide',
      ],
    },
    'ar': {
      'sell': [
        'شراء_{t}',
        'متجر_{t}',
        'سعر_{t}',
        'طلب_{t}',
      ],
      'engage': [
        'عشاق_{t}',
        'محبي_{t}',
        'أفكار_{t}',
      ],
      'inform': [
        'معلومات_{t}',
        'نصائح_{t}',
        'تعلم_{t}',
        'دليل_{t}',
      ],
    },
  };

  // هشتگ‌های عمومی (فقط اگر کاربر روشن کند)
  static const Map<String, List<String>> _tags = {
    'fa': [
      'اینستاگرام',
      'بازاریابی',
      'کسب_و_کار',
      'محتوا',
      'برند',
      'کیفیت',
    ],
    'en': [
      'instagram',
      'marketing',
      'business',
      'content',
      'brand',
      'quality',
    ],
    'ar': [
      'انستغرام',
      'تسويق',
      'أعمال',
      'محتوى',
      'علامة_تجارية',
      'جودة',
    ],
  };

  static const Map<String, String> _factLead = {
    'fa': 'نکته: ',
    'en': 'Fact: ',
    'ar': 'معلومة: ',
  };

  static const Map<String, List<String>> _emojis = {
    'sell': ['🛍️', '✨', '🔥', '💎', '📦'],
    'engage': ['💬', '💜', '😍', '🙌', '✨'],
    'inform': ['💡', '📌', '✅', '📖', '✨'],
  };

  final TextEditingController _topic = TextEditingController();
  String _goal = 'sell';
  double _lines = 5;
  double _hashCount = 10;
  bool _emoji = true;
  bool _ctaOn = true;
  bool _spaced = true;
  bool _useBiz = true;
  bool _researchOn = false;
  bool _genericTags = false;
  bool _busy = false;
  String _caption = '';
  String _hashtags = '';
  String? _error;
  String _researchNote = '';
  String _lastHook = '';
  ResearchResult? _lastResearch;
  String _lastKey = '';
  List<String> _usedTitles = [];
  List<Map<String, String>> _drafts = [];

  String _bizName = '';
  String _bizField = '';
  String _bizDesc = '';
  String _bizContact = '';
  List<Map<String, String>> _products = [];
  String? _productId;

  String tr(String fa, String en, String ar) {
    if (widget.lang == 'en') return en;
    if (widget.lang == 'ar') return ar;
    return fa;
  }

  String get _langKey {
    if (widget.lang == 'en' || widget.lang == 'ar') return widget.lang;
    return 'fa';
  }

  Map<String, String>? get _selectedProduct {
    for (final p in _products) {
      if (p['id'] == _productId) return p;
    }
    return null;
  }

  bool get _hasBizInfo =>
      _bizName.isNotEmpty ||
      _bizField.isNotEmpty ||
      _bizDesc.isNotEmpty ||
      _products.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _loadDrafts();
    _loadBusiness();
  }

  @override
  void dispose() {
    _topic.dispose();
    super.dispose();
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _loadBusiness() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      var name = '';
      var field = '';
      var desc = '';
      var contact = '';
      final raw = prefs.get(_businessKey);
      if (raw is String && raw.isNotEmpty) {
        try {
          final d = jsonDecode(raw);
          if (d is Map) {
            name = (d['name'] ?? '').toString().trim();
            field = (d['field'] ?? '').toString().trim();
            desc = (d['description'] ?? '').toString().trim();
            contact = (d['contact'] ?? '').toString().trim();
          }
        } catch (_) {
          // اطلاعات خراب نادیده گرفته می‌شود
        }
      }
      final prods = <Map<String, String>>[];
      final rawP = prefs.get(_productsKey);
      if (rawP is List) {
        for (final item in rawP) {
          try {
            final d = item is String ? jsonDecode(item) : item;
            if (d is Map) {
              final pName = (d['name'] ?? '').toString().trim();
              if (pName.isEmpty) continue;
              prods.add({
                'id': (d['id'] ?? pName).toString(),
                'name': pName,
                'price': (d['price'] ?? '').toString().trim(),
                'description': (d['description'] ?? '').toString().trim(),
              });
            }
          } catch (_) {
            // آیتم خراب نادیده گرفته می‌شود
          }
        }
      }
      if (!mounted) return;
      setState(() {
        _bizName = name;
        _bizField = field;
        _bizDesc = desc;
        _bizContact = contact;
        _products = prods;
        if (_productId != null && !prods.any((p) => p['id'] == _productId)) {
          _productId = null;
        }
      });
    } catch (_) {
      // اگر خواندن نشد، کپشن با قالب‌های عمومی ساخته می‌شود
    }
  }

  Future<void> _loadDrafts() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.get(_draftsKey);
    dynamic decoded;
    try {
      if (stored is String && stored.isNotEmpty) {
        decoded = jsonDecode(stored);
      } else if (stored is List) {
        decoded = stored;
      }
    } catch (_) {
      decoded = null;
    }
    final list = <Map<String, String>>[];
    if (decoded is List) {
      var i = 0;
      for (final item in decoded) {
        i++;
        if (item is String) {
          if (item.trim().isNotEmpty) {
            list.add({'id': 'old$i', 'text': item});
          }
        } else if (item is Map) {
          final text =
              (item['text'] ?? item['caption'] ?? item['content'] ?? '')
                  .toString();
          if (text.trim().isEmpty) continue;
          list.add({'id': (item['id'] ?? 'old$i').toString(), 'text': text});
        }
      }
    }
    if (!mounted) return;
    setState(() => _drafts = list);
  }

  Future<void> _saveDrafts() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_draftsKey, jsonEncode(_drafts));
  }

  Future<void> _generate() async {
    if (_busy) return;
    setState(() {
      _error = null;
      _busy = true;
    });

    await _loadBusiness();
    if (!mounted) return;

    final typed = _topic.text.trim();
    final product = _selectedProduct;
    var subject = typed;
    if (subject.isEmpty && product != null) subject = product['name'] ?? '';
    if (subject.isEmpty && _useBiz) {
      subject = _bizField.isNotEmpty ? _bizField : _bizName;
    }

    if (subject.isEmpty) {
      setState(() {
        _busy = false;
        _error = tr(
          'موضوع را بنویسید، یک محصول انتخاب کنید یا اطلاعات کسب‌وکار را پر کنید.',
          'Write a topic, choose a product, or fill in your business information.',
          'اكتب موضوعاً أو اختر منتجاً أو املأ معلومات النشاط.',
        );
      });
      return;
    }

    ResearchResult? info;
    var note = '';
    if (_researchOn) {
      final key = '$subject|$_langKey';
      if (_lastResearch != null && _lastKey == key) {
        info = _lastResearch;
      } else {
        final r = await WebResearch.search(subject, _langKey);
        info = r;
        if (r.isNotEmpty) {
          _lastResearch = r;
          _lastKey = key;
        }
      }
      if (info == null || info.isEmpty) {
        note = tr(
          'چیزی مرتبط در ویکی‌پدیا پیدا نشد (یا اینترنت قطع است). کپشن با اطلاعات شما و قالب‌های آماده ساخته شد.',
          'Nothing relevant was found on Wikipedia (or you are offline). The caption was built from your information and ready templates.',
          'لم يتم العثور على شيء مناسب في ويكيبيديا (أو لا يوجد إنترنت). تم إنشاء التسمية من معلوماتك وقوالب جاهزة.',
        );
      }
    }
    if (!mounted) return;
    _build(subject, info);
    setState(() {
      _busy = false;
      _researchNote = note;
    });
  }

  List<String> _split(String text) {
    return text
        .split(RegExp(r'[\.!\?؟]\s+|\n+'))
        .map((s) => s.trim().replaceAll(RegExp(r'[\.!\?؟]+$'), '').trim())
        .where((s) => s.length >= 6)
        .toList();
  }

  bool _isQuestion(String s) => s.contains('؟') || s.contains('?');

  void _build(String subject, ResearchResult? info) {
    final rnd = Random();
    final lang = _langKey;
    final n = _lines.round();
    String fill(String s) => s.replaceAll('{t}', subject);

    // ---- جمله‌ی شروع (تکراری پشت سر هم نمی‌آید) ----
    final hookPool = List<String>.of(_hooks[lang]![_goal]!);
    if (hookPool.length > 1) {
      hookPool.removeWhere((h) => h == _lastHook);
    }
    hookPool.shuffle(rnd);
    final hookRaw = hookPool.first;
    _lastHook = hookRaw;
    final hookLine = fill(hookRaw);

    // ---- خط آخر (اگر شروع سؤال بود، خط آخر سؤال نمی‌شود) ----
    var ctaPool = List<String>.of(_cta[lang]![_goal]!);
    if (_isQuestion(hookLine)) {
      final filtered = ctaPool.where((c) => !_isQuestion(c)).toList();
      if (filtered.isNotEmpty) ctaPool = filtered;
    }
    ctaPool.shuffle(rnd);
    var ctaLine = ctaPool.first;
    if (_useBiz && _bizContact.isNotEmpty && _goal == 'sell') {
      ctaLine = tr(
        'برای سفارش: $_bizContact',
        'To order: $_bizContact',
        'للطلب: $_bizContact',
      );
    }

    final product = _selectedProduct;

    // ---- خط‌های واقعی از اطلاعات خود کسب‌وکار ----
    final real = <String>[];
    if (product != null) {
      real.addAll(_split(product['description'] ?? ''));
      final price = product['price'] ?? '';
      if (price.isNotEmpty) {
        real.add(tr('قیمت: $price', 'Price: $price', 'السعر: $price'));
      }
    }
    if (_useBiz) {
      if (_bizName.isNotEmpty && _bizField.isNotEmpty) {
        real.add('$_bizName — $_bizField');
      }
      real.addAll(_split(_bizDesc));
    }

    // ---- حداکثر ۲ جمله از ویکی‌پدیا ----
    final facts = <String>[];
    if (info != null) {
      final all = List<String>.of(info.sentences)..shuffle(rnd);
      for (final f in all.take(2)) {
        facts.add('${_factLead[lang]}$f');
      }
    }

    // ---- جمله‌های میانی: اول هدف فعلی، بعد بقیه‌ی هدف‌ها برای پر کردن ----
    final ownBody = List<String>.of(_body[lang]![_goal]!)..shuffle(rnd);
    final extraBody = <String>[];
    for (final g in ['engage', 'sell', 'inform']) {
      if (g != _goal) extraBody.addAll(_body[lang]![g]!);
    }
    extraBody.shuffle(rnd);

    final candidates = <String>[];
    void addCandidate(String s) {
      final line = s.trim();
      if (line.isEmpty) return;
      if (!candidates.contains(line)) candidates.add(line);
    }

    for (final s in real) {
      addCandidate(s);
    }
    for (final s in facts) {
      addCandidate(s);
    }
    for (final s in ownBody) {
      addCandidate(fill(s));
    }
    for (final s in extraBody) {
      addCandidate(fill(s));
    }

    final lines = <String>[hookLine];
    final withCta = _ctaOn && n >= 2;
    final middle = n - 1 - (withCta ? 1 : 0);
    for (var i = 0; i < middle && i < candidates.length; i++) {
      lines.add(candidates[i]);
    }
    if (withCta) lines.add(ctaLine);

    // ---- ایموجی: فقط روی بعضی خط‌ها ----
    if (_emoji) {
      final set = List<String>.of(_emojis[_goal]!)..shuffle(rnd);
      var k = 0;
      for (var i = 0; i < lines.length; i++) {
        final isEdge = i == 0 || i == lines.length - 1;
        if (isEdge || i % 2 == 0) {
          lines[i] = '${lines[i]} ${set[k % set.length]}';
          k++;
        }
      }
    }

    // ---- هشتگ‌ها: همه به موضوع، محصول، برند و حوزه مربوطند ----
    final isEn = lang == 'en';
    final sep = isEn ? '' : '_';
    final tags = <String>[];

    String clean(String w) =>
        w.replaceAll(RegExp(r'[^\p{L}\p{N}_\u200c]', unicode: true), '');

    List<String> partsOf(String text) => text
        .split(RegExp(r'\s+'))
        .map(clean)
        .where((w) => w.isNotEmpty)
        .toList();

    String norm(String t) => isEn ? t.toLowerCase() : t;

    void addTag(String t) {
      final x = norm(t);
      if (x.length >= 2 && x.length <= 30) tags.add(x);
    }

    void addPhrase(String text, {bool words = false}) {
      final parts = partsOf(text);
      if (parts.isEmpty) return;
      addTag(parts.join(sep));
      if (words && parts.length > 1) {
        for (final w in parts) {
          if (w.length >= 3) addTag(w);
        }
      }
    }

    final subjectParts = partsOf(subject);
    var base = '';
    if (subjectParts.isNotEmpty) {
      if (subjectParts.length <= 2) {
        base = subjectParts.join(sep);
      } else {
        final sorted = List<String>.of(subjectParts)
          ..sort((a, b) => b.length.compareTo(a.length));
        base = sorted.first;
      }
    }
    base = norm(base);

    addPhrase(subject);
    if (product != null) addPhrase(product['name'] ?? '');
    if (_useBiz) {
      addPhrase(_bizName);
      addPhrase(_bizField);
    }
    if (base.isNotEmpty) {
      final combos = List<String>.of(_tagCombos[lang]![_goal]!)..shuffle(rnd);
      for (final c in combos) {
        addTag(c.replaceAll('{t}', base));
      }
    }
    addPhrase(subject, words: true);
    if (info != null) {
      for (final title in info.titles) {
        addPhrase(title);
      }
    }
    if (_genericTags) {
      final generic = List<String>.of(_tags[lang]!)..shuffle(rnd);
      for (final g in generic) {
        addTag(g);
      }
    }

    final count = _hashCount.round();
    final seen = <String>{};
    final unique = <String>[];
    for (final t in tags) {
      if (seen.add(t)) unique.add(t);
    }
    final chosen = unique.take(count).map((t) => '#$t').join(' ');

    setState(() {
      _usedTitles = info?.titles ?? [];
      _caption = lines.join(_spaced ? '\n\n' : '\n');
      _hashtags = chosen;
    });
  }

  String get _fullText {
    if (_hashtags.isEmpty) return _caption;
    return '$_caption\n\n$_hashtags';
  }

  Future<void> _copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    _snack(tr('کپی شد.', 'Copied.', 'تم النسخ.'));
  }

  Future<void> _saveDraft() async {
    if (_caption.isEmpty) return;
    setState(() {
      _drafts.insert(0, {
        'id': DateTime.now().microsecondsSinceEpoch.toString(),
        'text': _fullText,
      });
      if (_drafts.length > _maxDrafts) {
        _drafts = _drafts.sublist(0, _maxDrafts);
      }
    });
    await _saveDrafts();
    if (!mounted) return;
    _snack(tr('در پیش‌نویس‌ها ذخیره شد.', 'Saved to drafts.',
        'تم الحفظ في المسودات.'));
  }

  Future<void> _deleteDraft(String id) async {
    setState(() => _drafts.removeWhere((d) => d['id'] == id));
    await _saveDrafts();
  }

  String _goalLabel(String goal) {
    switch (goal) {
      case 'sell':
        return tr('فروش', 'Selling', 'البيع');
      case 'inform':
        return tr('اطلاع‌رسانی', 'Informing', 'الإعلام');
      default:
        return tr('تعامل', 'Engagement', 'التفاعل');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              tr('کپشن و هشتگ', 'Captions & hashtags', 'التسميات والوسوم'),
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 6),
            Text(
              tr(
                'کپشن از اطلاعات کسب‌وکار و محصولات شما ساخته می‌شود. این هنوز هوش مصنوعی کامل نیست؛ قبل از انتشار متن را بخوانید و ویرایش کنید.',
                'The caption is built from your business and product information. This is not a full AI yet; read and edit the text before publishing.',
                'تُكتب التسمية من معلومات نشاطك ومنتجاتك. هذا ليس ذكاءً اصطناعياً كاملاً بعد؛ اقرأ النص وعدّله قبل النشر.',
              ),
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!_hasBizInfo)
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.orange.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          tr(
                            'هنوز اطلاعات کسب‌وکار یا محصولی ثبت نکرده‌اید. برای کپشن بهتر، اول از منو «کسب‌وکار و محصولات» را پر کنید.',
                            'You have not added business information or products yet. For better captions, fill in "Business and products" from the menu first.',
                            'لم تضف معلومات النشاط أو المنتجات بعد. لتسميات أفضل، املأ «النشاط التجاري والمنتجات» من القائمة أولاً.',
                          ),
                        ),
                      ),
                    TextField(
                      controller: _topic,
                      decoration: InputDecoration(
                        labelText: tr(
                          'موضوع پست (اگر محصول انتخاب کردید، اختیاری است)',
                          'Post topic (optional if you choose a product)',
                          'موضوع المنشور (اختياري إذا اخترت منتجاً)',
                        ),
                        border: const OutlineInputBorder(),
                        errorText: _error,
                        errorMaxLines: 3,
                      ),
                      onSubmitted: (_) => _generate(),
                    ),
                    if (_products.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(
                        tr('محصول (اختیاری)', 'Product (optional)',
                            'المنتج (اختياري)'),
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _products
                            .map(
                              (p) => ChoiceChip(
                                label: Text(p['name'] ?? ''),
                                selected: _productId == p['id'],
                                onSelected: (v) => setState(
                                  () => _productId = v ? p['id'] : null,
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                    const SizedBox(height: 16),
                    Text(tr('هدف پست', 'Post goal', 'هدف المنشور'),
                        style: theme.textTheme.titleSmall),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: ['engage', 'sell', 'inform']
                          .map(
                            (g) => ChoiceChip(
                              label: Text(_goalLabel(g)),
                              selected: _goal == g,
                              onSelected: (_) => setState(() => _goal = g),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      tr(
                        'تعداد خط‌های کپشن: ${_lines.round()}',
                        'Caption lines: ${_lines.round()}',
                        'عدد أسطر التسمية: ${_lines.round()}',
                      ),
                      style: theme.textTheme.titleSmall,
                    ),
                    Slider(
                      min: 1,
                      max: 12,
                      divisions: 11,
                      value: _lines,
                      label: _lines.round().toString(),
                      onChanged: (v) => setState(() => _lines = v),
                    ),
                    Text(
                      tr(
                        'حداکثر تعداد هشتگ: ${_hashCount.round()}',
                        'Maximum hashtags: ${_hashCount.round()}',
                        'الحد الأقصى للوسوم: ${_hashCount.round()}',
                      ),
                      style: theme.textTheme.titleSmall,
                    ),
                    Slider(
                      min: 0,
                      max: 30,
                      divisions: 30,
                      value: _hashCount,
                      label: _hashCount.round().toString(),
                      onChanged: (v) => setState(() => _hashCount = v),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(tr(
                        'از اطلاعات کسب‌وکار من استفاده کن',
                        'Use my business information',
                        'استخدم معلومات نشاطي',
                      )),
                      value: _useBiz,
                      onChanged: (v) => setState(() => _useBiz = v),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(tr(
                        'افزودن واقعیت‌ها از ویکی‌پدیا (اختیاری، برای موضوع‌های آموزشی؛ نیاز به اینترنت)',
                        'Add facts from Wikipedia (optional, for educational topics; needs internet)',
                        'إضافة حقائق من ويكيبيديا (اختياري، للمواضيع التعليمية؛ يحتاج إنترنت)',
                      )),
                      value: _researchOn,
                      onChanged: (v) => setState(() => _researchOn = v),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(tr(
                        'هشتگ‌های عمومی (اینستاگرام، بازاریابی و...) هم اضافه شود',
                        'Also add general hashtags (instagram, marketing...)',
                        'أضف أيضاً وسوماً عامة (انستغرام، تسويق...)',
                      )),
                      value: _genericTags,
                      onChanged: (v) => setState(() => _genericTags = v),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(tr('ایموجی', 'Emojis', 'الرموز التعبيرية')),
                      value: _emoji,
                      onChanged: (v) => setState(() => _emoji = v),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(tr(
                        'دعوت به اقدام در خط آخر',
                        'Call to action on the last line',
                        'دعوة لاتخاذ إجراء في السطر الأخير',
                      )),
                      value: _ctaOn,
                      onChanged: (v) => setState(() => _ctaOn = v),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(tr(
                        'فاصله خالی بین خط‌ها',
                        'Blank line between lines',
                        'سطر فارغ بين الأسطر',
                      )),
                      value: _spaced,
                      onChanged: (v) => setState(() => _spaced = v),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _busy ? null : _generate,
                        icon: _busy
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.auto_awesome),
                        label: Text(
                          _busy
                              ? tr('در حال نوشتن...', 'Writing...',
                                  'جارٍ الكتابة...')
                              : tr('ساخت کپشن', 'Generate caption',
                                  'إنشاء التسمية'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_researchNote.isNotEmpty) ...[
              const SizedBox(height: 12),
              Card(
                color: Colors.orange.withValues(alpha: 0.15),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Text(_researchNote),
                ),
              ),
            ],
            if (_usedTitles.isNotEmpty) ...[
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tr('منبع تحقیق: ویکی‌پدیا',
                            'Research source: Wikipedia',
                            'مصدر البحث: ويكيبيديا'),
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 6),
                      Text(_usedTitles.join(' • ')),
                      const SizedBox(height: 6),
                      Text(
                        tr(
                          'جمله‌های ویکی‌پدیا با مجوز CC BY-SA منتشر شده‌اند. بهتر است آن‌ها را با زبان خودتان بازنویسی کنید.',
                          'Wikipedia sentences are published under CC BY-SA. It is better to rewrite them in your own words.',
                          'جمل ويكيبيديا منشورة برخصة CC BY-SA. من الأفضل إعادة صياغتها بكلماتك.',
                        ),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
            ],
            if (_caption.isNotEmpty) ...[
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tr('کپشن', 'Caption', 'التسمية'),
                          style: theme.textTheme.titleMedium),
                      const SizedBox(height: 8),
                      SelectableText(_caption),
                      if (_hashtags.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Text(tr('هشتگ‌ها', 'Hashtags', 'الوسوم'),
                            style: theme.textTheme.titleMedium),
                        const SizedBox(height: 8),
                        SelectableText(_hashtags),
                      ],
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilledButton.icon(
                            onPressed: () => _copy(_fullText),
                            icon: const Icon(Icons.copy),
                            label: Text(tr('کپی همه', 'Copy all', 'نسخ الكل')),
                          ),
                          OutlinedButton.icon(
                            onPressed: _saveDraft,
                            icon: const Icon(Icons.bookmark_add_outlined),
                            label: Text(tr('ذخیره در پیش‌نویس', 'Save draft',
                                'حفظ كمسودة')),
                          ),
                          OutlinedButton.icon(
                            onPressed: _busy ? null : _generate,
                            icon: const Icon(Icons.refresh),
                            label: Text(
                                tr('یک نسخه دیگر', 'Another one', 'نسخة أخرى')),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 24),
            Text(
              tr('پیش‌نویس‌ها (${_drafts.length})',
                  'Drafts (${_drafts.length})',
                  'المسودات (${_drafts.length})'),
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            if (_drafts.isEmpty)
              Padding(
                padding: const EdgeInsets.all(20),
                child: Center(
                  child: Text(tr(
                    'هنوز پیش‌نویسی ذخیره نکرده‌اید.',
                    'No drafts saved yet.',
                    'لا توجد مسودات محفوظة بعد.',
                  )),
                ),
              )
            else
              ..._drafts.map(
                (d) => Card(
                  child: ListTile(
                    title: Text(
                      d['text'] ?? '',
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.copy),
                          tooltip: tr('کپی', 'Copy', 'نسخ'),
                          onPressed: () => _copy(d['text'] ?? ''),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline),
                          tooltip: tr('حذف', 'Delete', 'حذف'),
                          onPressed: () => _deleteDraft(d['id'] ?? ''),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
