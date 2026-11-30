
Widget _languageButton(AppController app, String lang) {
  final languageName = switch (lang) {
    'en' => 'English',
    'ar' => 'العربية',
    _ => 'فارسی',
  };

  return PopupMenuButton<String>(
    tooltip: 'Language',
    onSelected: (value) {
      app.setLanguage(value);
    },
    itemBuilder: (context) => const [
      PopupMenuItem(
        value: 'fa',
        child: Text('فارسی'),
      ),
      PopupMenuItem(
        value: 'en',
        child: Text('English'),
      ),
      PopupMenuItem(
        value: 'ar',
        child: Text('العربية'),
      ),
    ],
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.language_rounded),
          const SizedBox(width: 6),
          Text(languageName),
          const Icon(Icons.arrow_drop_down_rounded),
        ],
      ),
    ),
  );
}
