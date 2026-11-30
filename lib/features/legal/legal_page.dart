import 'package:flutter/material.dart';

enum LegalDocument {
  privacy,
  terms,
}

class LegalPage extends StatelessWidget {
  final String lang;
  final LegalDocument document;

  const LegalPage({
    super.key,
    required this.lang,
    required this.document,
  });

  String tr(String fa, String en, String ar) {
    if (lang == 'en') return en;
    if (lang == 'ar') return ar;
    return fa;
  }

  String get title {
    if (document == LegalDocument.privacy) {
      return tr(
        'سیاست حریم خصوصی',
        'Privacy Policy',
        'سياسة الخصوصية',
      );
    }
    return tr(
      'شرایط استفاده',
      'Terms of Use',
      'شروط الاستخدام',
    );
  }

  List<String> get sections {
    if (document == LegalDocument.privacy) {
      if (lang == 'en') {
        return [
          '1. Introduction\nSEN Insta respects your privacy. This policy explains what information the current version of the application stores and how it is handled.',
          '2. Information stored on your device\nThe application stores the following only on your device: selected language, theme, onboarding status, accepted terms version, the robot mode you chose and per-activity permission levels, caption drafts, your business information and products, automation rules and their settings, and the post queue (captions and scheduled times). Photos and videos you attach to scheduled posts are copied into the application\'s private storage folder on your device.',
          '3. Instagram information\nIn the current version, the application has no active Instagram account connection. It does not retrieve your Instagram messages, comments, followers, posts or account analytics, and it does not publish anything to Instagram. Posts in the queue are only saved locally until an official connection exists.',
          '4. Online transmission\nThe information in section 2 is not sent to any SEN Insta server. The only online request currently possible is the optional Wikipedia research option in the caption screen (off by default). When you turn it on and generate a caption, the topic words you typed are sent to Wikipedia in order to search; Wikipedia\'s own privacy policy applies to that request. No other information is sent.',
          '5. Robot mode\nThe robot mode (fully automatic, semi-automatic or assistant only) is currently a saved setting. No automatic publishing, replying or other action on Instagram takes place until an official Meta connection is added and you authorize it.',
          '6. Deleting local information\nThe delete-local-data option in Settings removes all preferences, drafts, business information, products, rules and the post queue saved by the application, and deletes the folder of photos and videos copied by the application. It does not delete Instagram account data, files in other places on your device, or information stored by any external service.',
          '7. Third-party services\nIf future versions connect to Meta, an AI provider or another external service, the information shared with that service, its purpose and applicable privacy terms must be explained before that feature is activated.',
          '8. Security and responsibility\nKeep your device secure. Do not share passwords or verification codes. Never provide sensitive information unless the application clearly explains why it is needed.',
          '9. Policy changes\nThis policy must be updated whenever the application adds account connections, cloud storage, analytics, advertising or other data-processing features.',
          '10. Contact and ownership\nSEN Insta is provided as a software project. The application name and the phrase “Powered by Esmaeil” identify the project. A dedicated support contact may be added in a future version.',
        ];
      }
      if (lang == 'ar') {
        return [
          '1. المقدمة\nيحترم SEN Insta خصوصيتك. توضح هذه السياسة المعلومات التي يخزنها الإصدار الحالي من التطبيق وكيفية التعامل معها.',
          '2. المعلومات المخزنة على جهازك\nيخزن التطبيق المعلومات التالية على جهازك فقط: اللغة المختارة، المظهر، حالة شاشة البداية، رقم نسخة الشروط المقبولة، وضع الروبوت الذي اخترته ومستويات الصلاحية لكل نشاط، مسودات التسميات، معلومات نشاطك التجاري ومنتجاتك، قواعد الأتمتة وإعداداتها، وقائمة المنشورات (التسميات وأوقات الجدولة). أما الصور ومقاطع الفيديو التي تضيفها إلى المنشورات المجدولة فتُنسخ إلى مجلد التخزين الخاص بالتطبيق على جهازك.',
          '3. معلومات إنستغرام\nلا يحتوي الإصدار الحالي على اتصال نشط بحساب إنستغرام. لا يسترجع التطبيق الرسائل أو التعليقات أو المتابعين أو المنشورات أو إحصائيات الحساب، ولا ينشر أي شيء على إنستغرام. تبقى المنشورات في القائمة محفوظة محلياً فقط إلى أن يتوفر اتصال رسمي.',
          '4. نقل المعلومات عبر الإنترنت\nلا تُرسل المعلومات المذكورة في البند 2 إلى أي خادم تابع لـ SEN Insta. الطلب الوحيد الممكن حالياً عبر الإنترنت هو خيار البحث الاختياري في ويكيبيديا في شاشة التسميات (مغلق افتراضياً). عند تشغيله وإنشاء تسمية تُرسل كلمات الموضوع التي كتبتها إلى ويكيبيديا للبحث، وتنطبق سياسة خصوصية ويكيبيديا على هذا الطلب. لا تُرسل أي معلومات أخرى.',
          '5. وضع الروبوت\nوضع الروبوت (تلقائي بالكامل أو شبه تلقائي أو مساعد فقط) هو حالياً إعداد محفوظ فقط. لا يحدث أي نشر أو رد تلقائي أو إجراء آخر على إنستغرام إلى أن يُضاف اتصال رسمي مع Meta وتأذن به.',
          '6. حذف المعلومات المحلية\nيزيل خيار حذف البيانات المحلية في الإعدادات جميع التفضيلات والمسودات ومعلومات النشاط والمنتجات والقواعد وقائمة المنشورات التي حفظها التطبيق، ويحذف مجلد الصور والفيديو الذي نسخه التطبيق. ولا يحذف بيانات حساب إنستغرام أو الملفات الموجودة في أماكن أخرى على جهازك أو البيانات لدى أي خدمة خارجية.',
          '7. خدمات الجهات الخارجية\nإذا اتصلت الإصدارات المستقبلية بخدمات Meta أو مزود ذكاء اصطناعي أو خدمة خارجية أخرى، فيجب توضيح المعلومات التي ستتم مشاركتها والغرض منها وشروط الخصوصية قبل تفعيل الميزة.',
          '8. الأمان والمسؤولية\nحافظ على أمان جهازك ولا تشارك كلمات المرور أو رموز التحقق. لا تقدم معلومات حساسة إلا بعد توضيح سبب الحاجة إليها.',
          '9. تحديث السياسة\nيجب تحديث هذه السياسة عند إضافة اتصال بالحسابات أو التخزين السحابي أو التحليلات أو الإعلانات أو أي ميزات أخرى لمعالجة البيانات.',
          '10. الملكية والتواصل\nيُقدّم SEN Insta كمشروع برمجي. ويشير اسم التطبيق وعبارة «بدعم من إسماعيل» إلى المشروع. قد تتم إضافة وسيلة دعم مخصصة في إصدار لاحق.',
        ];
      }
      return [
        '۱. مقدمه\nSEN Insta به حریم خصوصی شما احترام می‌گذارد. این سیاست توضیح می‌دهد نسخه فعلی برنامه چه اطلاعاتی را ذخیره می‌کند و چگونه با آن‌ها برخورد می‌شود.',
        '۲. اطلاعات ذخیره‌شده روی دستگاه\nبرنامه این اطلاعات را فقط روی دستگاه شما ذخیره می‌کند: زبان، تم، وضعیت صفحه شروع، شماره نسخه شرایط پذیرفته‌شده، حالت ربات که انتخاب کرده‌اید و سطح اختیار هر فعالیت، پیش‌نویس کپشن‌ها، اطلاعات کسب‌وکار و محصولات، قوانین اتوماسیون و تنظیمات آن‌ها، و صف انتشار پست‌ها (کپشن و زمان‌بندی). عکس‌ها و ویدیوهایی که به پست‌های زمان‌بندی‌شده اضافه می‌کنید، در پوشه خصوصی برنامه روی دستگاه شما کپی می‌شوند.',
        '۳. اطلاعات اینستاگرام\nدر نسخه فعلی اتصال فعال به حساب اینستاگرام وجود ندارد. برنامه پیام‌ها، کامنت‌ها، دنبال‌کنندگان، پست‌ها یا آمار حساب شما را دریافت نمی‌کند و چیزی در اینستاگرام منتشر نمی‌کند. پست‌های داخل صف فقط روی دستگاه ذخیره می‌مانند تا زمانی که اتصال رسمی اضافه شود.',
        '۴. ارسال اطلاعات از طریق اینترنت\nاطلاعات بند ۲ به هیچ سروری از SEN Insta ارسال نمی‌شود. تنها درخواست اینترنتی ممکن در حال حاضر، گزینه اختیاری تحقیق در ویکی‌پدیا در صفحه کپشن است (به‌صورت پیش‌فرض خاموش). وقتی آن را روشن کنید و کپشن بسازید، کلمات موضوعی که نوشته‌اید برای جست‌وجو به ویکی‌پدیا ارسال می‌شود و سیاست حریم خصوصی خود ویکی‌پدیا درباره آن درخواست اعمال می‌شود. هیچ اطلاعات دیگری ارسال نمی‌شود.',
        '۵. حالت ربات\nحالت ربات (کاملاً خودکار، نیمه‌خودکار یا فقط دستیار) در حال حاضر یک تنظیم ذخیره‌شده است. تا زمانی که اتصال رسمی Meta اضافه نشود و شما آن را مجاز نکنید، هیچ انتشار خودکار، پاسخ‌گویی یا اقدام دیگری در اینستاگرام انجام نمی‌شود.',
        '۶. حذف اطلاعات محلی\nگزینه حذف اطلاعات محلی در تنظیمات، همه تنظیمات، پیش‌نویس‌ها، اطلاعات کسب‌وکار، محصولات، قوانین و صف انتشار ذخیره‌شده توسط برنامه را پاک می‌کند و پوشه عکس‌ها و ویدیوهایی را که برنامه کپی کرده حذف می‌کند. این کار اطلاعات حساب اینستاگرام، فایل‌های شما در جاهای دیگر دستگاه یا اطلاعات ذخیره‌شده در سرویس‌های خارجی را حذف نمی‌کند.',
        '۷. سرویس‌های دیگر\nاگر نسخه‌های آینده به Meta، ارائه‌دهنده هوش مصنوعی یا سرویس خارجی دیگری متصل شوند، اطلاعاتی که با آن سرویس به اشتراک گذاشته می‌شود، هدف استفاده و شرایط حریم خصوصی آن باید پیش از فعال‌سازی قابلیت توضیح داده شود.',
        '۸. امنیت و مسئولیت\nامنیت دستگاه خود را حفظ کنید و رمز عبور یا کدهای تأیید را در اختیار دیگران قرار ندهید. اطلاعات حساس را فقط زمانی ارائه کنید که دلیل نیاز به آن روشن باشد.',
        '۹. تغییرات سیاست\nبا اضافه‌شدن اتصال حساب، فضای ابری، تحلیل داده، تبلیغات یا هر قابلیت پردازش اطلاعات، این سیاست باید به‌روزرسانی شود.',
        '۱۰. مالکیت و ارتباط\nSEN Insta به‌عنوان یک پروژه نرم‌افزاری ارائه می‌شود. نام برنامه و عبارت «قدرت گرفته از اسماعیل» معرف این پروژه هستند. ممکن است راه ارتباط با پشتیبانی در نسخه‌های بعدی اضافه شود.',
      ];
    }
    if (lang == 'en') {
      return [
        '1. Acceptance\nBy using SEN Insta, you agree to these terms. If you do not agree, stop using the application.',
        '2. Current application status\nSome screens are currently interface previews and are not connected to working services. Features that need an Instagram connection (publishing, messages, comments, analytics) do not work yet. A visible feature must not be assumed to be operational unless the application clearly indicates that it is available.',
        '3. Instagram and Meta\nAny future Instagram connection must use authorized Meta interfaces and comply with Meta platform terms and policies. SEN Insta does not guarantee that every requested Instagram action is supported by Meta.',
        '4. User responsibility\nYou are responsible for your account, content, permissions and actions approved through the application. Activities that violate Meta policies may result in account restrictions or suspension.',
        '5. AI, automation and generated text\nGenerated captions may be inaccurate or inappropriate. Review and edit them before publishing. If you use text taken from Wikipedia, it is published under the CC BY-SA license; rewrite it in your own words or follow the license. Automated actions must remain within the permissions and rules you configure and the applicable platform policies.',
        '6. No guarantee\nThe application is provided on an “as available” basis. No guarantee is made regarding uninterrupted operation, accuracy, availability or suitability for a particular purpose.',
        '7. Data and deletion\nDeleting local application data removes locally stored information and the media files copied by the application. It does not delete Instagram data, external-service records or information already shared with third parties.',
        '8. Changes\nThese terms may be updated when features or applicable requirements change. Continued use after an update means you accept the revised terms.',
        '9. Contact\nA dedicated contact address may be provided in a future version.',
      ];
    }
    if (lang == 'ar') {
      return [
        '1. الموافقة\nباستخدام SEN Insta فإنك توافق على هذه الشروط. إذا لم توافق عليها، فتوقف عن استخدام التطبيق.',
        '2. حالة التطبيق الحالية\nبعض الشاشات هي معاينات للواجهة وليست متصلة بخدمات تشغيلية. الميزات التي تحتاج إلى اتصال بإنستغرام (النشر والرسائل والتعليقات والتحليلات) لا تعمل بعد. لا تفترض أن الميزة تعمل لمجرد ظهورها في التطبيق.',
        '3. إنستغرام وMeta\nيجب أن يستخدم أي اتصال مستقبلي بإنستغرام الواجهات المعتمدة من Meta وأن يلتزم بشروط وسياسات المنصة. لا يضمن SEN Insta دعم Meta لكل إجراء مطلوب.',
        '4. مسؤولية المستخدم\nأنت مسؤول عن حسابك ومحتواك وصلاحياتك والإجراءات التي توافق عليها. قد تؤدي مخالفة سياسات Meta إلى تقييد الحساب أو تعليقه.',
        '5. الذكاء الاصطناعي والأتمتة والنصوص المولدة\nقد تكون التسميات المولدة غير دقيقة أو غير مناسبة. راجعها وعدّلها قبل النشر. النصوص المأخوذة من ويكيبيديا منشورة برخصة CC BY-SA؛ أعد صياغتها بكلماتك أو التزم بالرخصة. ويجب أن تلتزم الإجراءات الآلية بالصلاحيات والقواعد التي تحددها وبسياسات المنصة.',
        '6. عدم الضمان\nيُقدم التطبيق حسب التوفر، دون ضمان التشغيل المستمر أو الدقة أو التوفر أو الملاءمة لغرض معين.',
        '7. البيانات والحذف\nيؤدي حذف بيانات التطبيق المحلية إلى إزالة المعلومات المخزنة على الجهاز وملفات الوسائط التي نسخها التطبيق، ولا يحذف بيانات إنستغرام أو سجلات الخدمات الخارجية أو المعلومات التي تمت مشاركتها سابقاً مع أطراف أخرى.',
        '8. التغييرات\nقد يتم تحديث هذه الشروط عند تغيير الميزات أو المتطلبات. ويعني استمرار الاستخدام بعد التحديث قبول الشروط المعدلة.',
        '9. التواصل\nقد تتم إضافة عنوان تواصل مخصص في إصدار مستقبلي.',
      ];
    }
    return [
      '۱. پذیرش شرایط\nبا استفاده از SEN Insta، این شرایط را می‌پذیرید. اگر با آن‌ها موافق نیستید، استفاده از برنامه را متوقف کنید.',
      '۲. وضعیت فعلی برنامه\nبرخی صفحه‌ها در حال حاضر پیش‌نمایش رابط کاربری هستند و به سرویس اجرایی متصل نیستند. قابلیت‌هایی که به اتصال اینستاگرام نیاز دارند (انتشار، پیام‌ها، کامنت‌ها، آمار) هنوز کار نمی‌کنند. صرف نمایش یک قابلیت به معنی فعال و عملیاتی بودن آن نیست.',
      '۳. اینستاگرام و Meta\nهرگونه اتصال آینده به اینستاگرام باید از رابط‌های رسمی و مجاز Meta استفاده کند و تابع شرایط و سیاست‌های این پلتفرم باشد. SEN Insta تضمین نمی‌کند که تمام اقدامات درخواستی توسط Meta پشتیبانی شوند.',
      '۴. مسئولیت کاربر\nمسئولیت حساب، محتوا، مجوزها و اقداماتی که در برنامه تأیید می‌کنید بر عهده شماست. فعالیت مغایر با سیاست‌های Meta ممکن است باعث محدودیت یا تعلیق حساب شود.',
      '۵. هوش مصنوعی، اتوماسیون و متن تولیدشده\nکپشن‌های تولیدشده ممکن است نادرست یا نامناسب باشند. پیش از انتشار آن‌ها را بخوانید و ویرایش کنید. متن‌های گرفته‌شده از ویکی‌پدیا با مجوز CC BY-SA منتشر شده‌اند؛ آن‌ها را با زبان خودتان بازنویسی کنید یا شرایط مجوز را رعایت کنید. اقدامات خودکار باید در محدوده مجوزهای تعیین‌شده و سیاست‌های پلتفرم باشند.',
      '۶. عدم تضمین\nبرنامه بر اساس وضعیت موجود ارائه می‌شود و تضمینی درباره عملکرد بدون وقفه، دقت، دسترس‌پذیری یا مناسب‌بودن آن برای هدف خاصی داده نمی‌شود.',
      '۷. اطلاعات و حذف داده‌ها\nحذف اطلاعات محلی برنامه، اطلاعات ذخیره‌شده روی دستگاه و فایل‌های رسانه‌ای کپی‌شده توسط برنامه را پاک می‌کند. این کار اطلاعات اینستاگرام، سوابق سرویس‌های خارجی یا اطلاعاتی را که قبلاً با اشخاص ثالث به اشتراک گذاشته شده‌اند حذف نمی‌کند.',
      '۸. تغییر شرایط\nبا تغییر قابلیت‌ها یا الزامات، ممکن است این شرایط به‌روزرسانی شوند. ادامه استفاده پس از انتشار تغییرات به معنی پذیرش شرایط اصلاح‌شده است.',
      '۹. ارتباط\nممکن است در نسخه‌های آینده نشانی ارتباطی اختصاصی اضافه شود.',
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          for (final section in sections)
            Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: SelectableText(
                section,
                textAlign: TextAlign.start,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.8,
                ),
              ),
            ),
          const Divider(),
          Center(
            child: Text(
              tr(
                'قدرت گرفته از اسماعیل',
                'Powered by Esmaeil',
                'بدعم من إسماعيل',
              ),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
