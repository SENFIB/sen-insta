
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
          '2. Information stored on your device\nThe current application stores certain preferences locally using the device storage mechanism called SharedPreferences. These may include your selected language, theme preference, onboarding completion status and AI permission levels.',
          '3. Instagram information\nIn the current version, the application does not have an active Instagram account connection. It does not currently retrieve your Instagram messages, comments, followers, posts or account analytics.',
          '4. Online transmission\nThe local preferences described in this policy are stored on your device. The current implementation does not send these preferences to an SEN Insta server. This statement describes the current code and may change when online services are introduced.',
          '5. Deleting local information\nYou can use the delete-local-data option in Settings to remove information stored by the application in SharedPreferences. This resets the language selection and other saved preferences. It does not delete Instagram account data or information stored by any external service.',
          '6. Third-party services\nIf future versions connect to Meta, an AI provider or another external service, the information shared with that service, its purpose and applicable privacy terms must be explained before that feature is activated.',
          '7. Security and responsibility\nKeep your device secure. Do not share passwords or verification codes. Never provide sensitive information unless the application clearly explains why it is needed.',
          '8. Policy changes\nThis policy must be updated whenever the application adds account connections, cloud storage, analytics, advertising or other data-processing features.',
          '9. Contact and ownership\nSEN Insta is provided as a software project. The application name and the phrase “Powered by Esmaeil” identify the project. A dedicated support contact may be added in a future version.',
        ];
      }

      if (lang == 'ar') {
        return [
          '1. المقدمة\nيحترم SEN Insta خصوصيتك. توضح هذه السياسة المعلومات التي يخزنها الإصدار الحالي من التطبيق وكيفية التعامل معها.',
          '2. المعلومات المخزنة على جهازك\nيخزن التطبيق بعض التفضيلات محلياً باستخدام SharedPreferences، ومنها اللغة المختارة والمظهر وحالة إكمال شاشة البداية ومستويات صلاحيات المدير الذكي.',
          '3. معلومات إنستغرام\nلا يحتوي الإصدار الحالي على اتصال نشط بحساب إنستغرام. ولا يسترجع حالياً الرسائل أو التعليقات أو المتابعين أو المنشورات أو إحصائيات الحساب.',
          '4. نقل المعلومات عبر الإنترنت\nيتم تخزين التفضيلات المحلية المذكورة على جهازك، ولا يرسلها التنفيذ الحالي إلى خادم SEN Insta. تصف هذه العبارة الكود الحالي وقد تتغير عند إضافة الخدمات عبر الإنترنت.',
          '5. حذف المعلومات المحلية\nيمكنك استخدام خيار حذف البيانات المحلية من الإعدادات لإزالة المعلومات التي يخزنها التطبيق في SharedPreferences. يؤدي ذلك إلى إعادة ضبط اختيار اللغة والتفضيلات الأخرى. ولا يحذف بيانات حساب إنستغرام أو البيانات الموجودة لدى خدمات خارجية.',
          '6. خدمات الجهات الخارجية\nإذا اتصلت الإصدارات المستقبلية بخدمات Meta أو مزود ذكاء اصطناعي أو خدمة خارجية أخرى، فيجب توضيح المعلومات التي ستتم مشاركتها والغرض منها وشروط الخصوصية قبل تفعيل الميزة.',
          '7. الأمان والمسؤولية\nحافظ على أمان جهازك ولا تشارك كلمات المرور أو رموز التحقق. لا تقدم معلومات حساسة إلا بعد توضيح سبب الحاجة إليها.',
          '8. تحديث السياسة\nيجب تحديث هذه السياسة عند إضافة اتصال بالحسابات أو التخزين السحابي أو التحليلات أو الإعلانات أو أي ميزات أخرى لمعالجة البيانات.',
          '9. الملكية والتواصل\nيُقدّم SEN Insta كمشروع برمجي. ويشير اسم التطبيق وعبارة «بدعم من إسماعيل» إلى المشروع. قد تتم إضافة وسيلة دعم مخصصة في إصدار لاحق.',
        ];
      }

      return [
        '۱. مقدمه\nSEN Insta به حریم خصوصی شما احترام می‌گذارد. این سیاست توضیح می‌دهد نسخه فعلی برنامه چه اطلاعاتی را ذخیره می‌کند و چگونه با آن‌ها برخورد می‌شود.',
        '۲. اطلاعات ذخیره‌شده روی دستگاه\nبرنامه در نسخه فعلی برخی تنظیمات را با استفاده از SharedPreferences به‌صورت محلی ذخیره می‌کند. این اطلاعات می‌تواند شامل زبان انتخاب‌شده، تم برنامه، وضعیت تکمیل صفحه شروع و سطح اختیار مدیر هوشمند باشد.',
        '۳. اطلاعات اینستاگرام\nدر نسخه فعلی، اتصال فعال به حساب اینستاگرام وجود ندارد. برنامه در حال حاضر پیام‌های دایرکت، کامنت‌ها، دنبال‌کنندگان، پست‌ها یا آمار حساب شما را دریافت نمی‌کند.',
        '۴. ارسال اطلاعات از طریق اینترنت\nتنظیمات محلی ذکرشده روی دستگاه شما ذخیره می‌شوند و پیاده‌سازی فعلی آن‌ها را به سرور SEN Insta ارسال نمی‌کند. این توضیح مربوط به کد فعلی است و با اضافه‌شدن خدمات آنلاین ممکن است تغییر کند.',
        '۵. حذف اطلاعات محلی\nمی‌توانید از گزینه حذف اطلاعات محلی در تنظیمات برای پاک‌کردن اطلاعات ذخیره‌شده برنامه در SharedPreferences استفاده کنید. این کار زبان و سایر تنظیمات ذخیره‌شده را به حالت اولیه برمی‌گرداند؛ اما اطلاعات حساب اینستاگرام یا اطلاعات ذخیره‌شده در سرویس‌های دیگر را حذف نمی‌کند.',
        '۶. سرویس‌های دیگر\nاگر نسخه‌های آینده به Meta، ارائه‌دهنده هوش مصنوعی یا سرویس خارجی دیگری متصل شوند، اطلاعاتی که با آن سرویس به اشتراک گذاشته می‌شود، هدف استفاده و شرایط حریم خصوصی آن باید پیش از فعال‌سازی قابلیت توضیح داده شود.',
        '۷. امنیت و مسئولیت\nامنیت دستگاه خود را حفظ کنید و رمز عبور یا کدهای تأیید را در اختیار دیگران قرار ندهید. اطلاعات حساس را فقط زمانی ارائه کنید که دلیل نیاز به آن روشن باشد.',
        '۸. تغییرات سیاست\nبا اضافه‌شدن اتصال حساب، فضای ابری، تحلیل داده، تبلیغات یا هر قابلیت پردازش اطلاعات، این سیاست باید به‌روزرسانی شود.',
        '۹. مالکیت و ارتباط\nSEN Insta به‌عنوان یک پروژه نرم‌افزاری ارائه می‌شود. نام برنامه و عبارت «قدرت گرفته از اسماعیل» معرف این پروژه هستند. ممکن است راه ارتباط با پشتیبانی در نسخه‌های بعدی اضافه شود.',
      ];
    }

    if (lang == 'en') {
      return [
        '1. Acceptance\nBy using SEN Insta, you agree to these terms. If you do not agree, stop using the application.',
        '2. Current application status\nSome screens are currently interface previews and are not connected to working services. A visible feature must not be assumed to be operational unless the application clearly indicates that it is available.',
        '3. Instagram and Meta\nAny future Instagram connection must use authorized Meta interfaces and comply with Meta platform terms and policies. SEN Insta does not guarantee that every requested Instagram action is supported by Meta.',
        '4. User responsibility\nYou are responsible for your account, content, permissions and actions approved through the application. Activities that violate Meta policies may result in account restrictions or suspension.',
        '5. AI and automation\nAI-generated content may be inaccurate or inappropriate. Review content before publishing. Automated actions must remain within the permissions and rules you configure and the applicable platform policies.',
        '6. No guarantee\nThe application is provided on an “as available” basis. No guarantee is made regarding uninterrupted operation, accuracy, availability or suitability for a particular purpose.',
        '7. Data and deletion\nDeleting local application data removes locally stored preferences. It does not delete Instagram data, external-service records or information already shared with third parties.',
        '8. Changes\nThese terms may be updated when features or applicable requirements change. Continued use after an update means you accept the revised terms.',
        '9. Contact\nA dedicated contact address may be provided in a future version.',
      ];
    }

    if (lang == 'ar') {
      return [
        '1. الموافقة\nباستخدام SEN Insta فإنك توافق على هذه الشروط. إذا لم توافق عليها، فتوقف عن استخدام التطبيق.',
        '2. حالة التطبيق الحالية\nبعض الشاشات هي معاينات للواجهة وليست متصلة بخدمات تشغيلية. لا تفترض أن الميزة تعمل لمجرد ظهورها في التطبيق.',
        '3. إنستغرام وMeta\nيجب أن يستخدم أي اتصال مستقبلي بإنستغرام الواجهات المعتمدة من Meta وأن يلتزم بشروط وسياسات المنصة. لا يضمن SEN Insta دعم Meta لكل إجراء مطلوب.',
        '4. مسؤولية المستخدم\nأنت مسؤول عن حسابك ومحتواك وصلاحياتك والإجراءات التي توافق عليها. قد تؤدي مخالفة سياسات Meta إلى تقييد الحساب أو تعليقه.',
        '5. الذكاء الاصطناعي والأتمتة\nقد يكون المحتوى الذي ينشئه الذكاء الاصطناعي غير دقيق أو غير مناسب. راجع المحتوى قبل نشره، ويجب أن تلتزم الإجراءات الآلية بالصلاحيات والقواعد التي تحددها وبسياسات المنصة.',
        '6. عدم الضمان\nيُقدم التطبيق حسب التوفر، دون ضمان التشغيل المستمر أو الدقة أو التوفر أو الملاءمة لغرض معين.',
        '7. البيانات والحذف\nيؤدي حذف بيانات التطبيق المحلية إلى إزالة التفضيلات المخزنة على الجهاز، ولا يحذف بيانات إنستغرام أو سجلات الخدمات الخارجية أو المعلومات التي تمت مشاركتها سابقاً مع أطراف أخرى.',
        '8. التغييرات\nقد يتم تحديث هذه الشروط عند تغيير الميزات أو المتطلبات. ويعني استمرار الاستخدام بعد التحديث قبول الشروط المعدلة.',
        '9. التواصل\nقد تتم إضافة عنوان تواصل مخصص في إصدار مستقبلي.',
      ];
    }

    return [
      '۱. پذیرش شرایط\nبا استفاده از SEN Insta، این شرایط را می‌پذیرید. اگر با آن‌ها موافق نیستید، استفاده از برنامه را متوقف کنید.',
      '۲. وضعیت فعلی برنامه\nبرخی صفحه‌ها در حال حاضر پیش‌نمایش رابط کاربری هستند و به سرویس اجرایی متصل نیستند. صرف نمایش یک قابلیت به معنی فعال و عملیاتی بودن آن نیست.',
      '۳. اینستاگرام و Meta\nهرگونه اتصال آینده به اینستاگرام باید از رابط‌های رسمی و مجاز Meta استفاده کند و تابع شرایط و سیاست‌های این پلتفرم باشد. SEN Insta تضمین نمی‌کند که تمام اقدامات درخواستی توسط Meta پشتیبانی شوند.',
      '۴. مسئولیت کاربر\nمسئولیت حساب، محتوا، مجوزها و اقداماتی که در برنامه تأیید می‌کنید بر عهده شماست. فعالیت مغایر با سیاست‌های Meta ممکن است باعث محدودیت یا تعلیق حساب شود.',
      '۵. هوش مصنوعی و اتوماسیون\nمحتوای تولیدشده با هوش مصنوعی ممکن است نادرست یا نامناسب باشد. پیش از انتشار آن را بررسی کنید. اقدامات خودکار باید در محدوده مجوزهای تعیین‌شده و سیاست‌های پلتفرم باشند.',
      '۶. عدم تضمین\nبرنامه بر اساس وضعیت موجود ارائه می‌شود و تضمینی درباره عملکرد بدون وقفه، دقت، دسترس‌پذیری یا مناسب‌بودن آن برای هدف خاصی داده نمی‌شود.',
      '۷. اطلاعات و حذف داده‌ها\nحذف اطلاعات محلی برنامه، تنظیمات ذخیره‌شده روی دستگاه را پاک می‌کند. این کار اطلاعات اینستاگرام، سوابق سرویس‌های خارجی یا اطلاعاتی را که قبلاً با اشخاص ثالث به اشتراک گذاشته شده‌اند حذف نمی‌کند.',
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
