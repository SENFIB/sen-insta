import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/publish_level.dart';

const String _postsKey = 'sen_insta_posts';
const String _draftsKey = 'sen_insta_drafts';

class _Post {
  final String id;
  final String caption;
  final String mediaPath;
  final DateTime scheduledAt;

  const _Post({
    required this.id,
    required this.caption,
    required this.mediaPath,
    required this.scheduledAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'caption': caption,
        'mediaPath': mediaPath,
        'scheduledAt': scheduledAt.toIso8601String(),
      };

  factory _Post.fromJson(Map<String, dynamic> json) {
    return _Post(
      id: (json['id'] ?? '').toString(),
      caption: (json['caption'] ?? '').toString(),
      mediaPath: (json['mediaPath'] ?? '').toString(),
      scheduledAt: DateTime.tryParse((json['scheduledAt'] ?? '').toString()) ??
          DateTime.now(),
    );
  }
}

bool _isVideo(String path) {
  final p = path.toLowerCase();
  return p.endsWith('.mp4') || p.endsWith('.mov') || p.endsWith('.m4v');
}

String _two(int n) => n.toString().padLeft(2, '0');

String _fmt(DateTime d) {
  return '${d.year}/${_two(d.month)}/${_two(d.day)}  ${_two(d.hour)}:${_two(d.minute)}';
}

Widget _mediaThumb(String path, double size) {
  if (path.isEmpty) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(Icons.text_snippet_outlined),
    );
  }
  if (_isVideo(path)) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.purple.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(Icons.videocam_rounded),
    );
  }
  return ClipRRect(
    borderRadius: BorderRadius.circular(12),
    child: Image.file(
      File(path),
      width: size,
      height: size,
      fit: BoxFit.cover,
      cacheWidth: 300,
      errorBuilder: (_, __, ___) => Container(
        width: size,
        height: size,
        color: Colors.grey.withValues(alpha: 0.2),
        child: const Icon(Icons.broken_image_outlined),
      ),
    ),
  );
}

List<String> _readDraftTexts(Object? stored) {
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
  final result = <String>[];
  if (decoded is List) {
    for (final item in decoded) {
      if (item is String) {
        if (item.trim().isNotEmpty) result.add(item);
      } else if (item is Map) {
        final text =
            (item['text'] ?? item['caption'] ?? item['content'] ?? '')
                .toString();
        if (text.trim().isNotEmpty) result.add(text);
      }
    }
  }
  return result;
}

class CalendarPage extends StatefulWidget {
  final String lang;

  const CalendarPage({super.key, required this.lang});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  static const int _maxPosts = 200;

  bool _loading = true;
  String _level = 'automatic';
  List<_Post> _posts = [];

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

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final level = await PublishLevel.read();
    final raw = prefs.get(_postsKey);
    final posts = <_Post>[];
    if (raw is String && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          for (final item in decoded) {
            if (item is Map) {
              posts.add(_Post.fromJson(Map<String, dynamic>.from(item)));
            }
          }
        }
      } catch (_) {}
    }
    posts.sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    if (!mounted) return;
    setState(() {
      _level = level ?? 'automatic';
      _posts = posts;
      _loading = false;
    });
  }

  Future<void> _savePosts() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _postsKey,
      jsonEncode(_posts.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> _setLevel(String level) async {
    setState(() => _level = level);
    await PublishLevel.save(level);
  }

  Future<void> _addPost() async {
    if (_posts.length >= _maxPosts) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr(
            'حداکثر ۲۰۰ پست در صف مجاز است.',
            'Maximum 200 posts in the queue.',
            'الحد الأقصى 200 منشور في القائمة.',
          )),
        ),
      );
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    final drafts = _readDraftTexts(prefs.get(_draftsKey));
    if (!mounted) return;
    final result = await showDialog<_Post>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _PostDialog(lang: widget.lang, drafts: drafts),
    );
    if (result == null) return;
    setState(() {
      _posts.add(result);
      _posts.sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    });
    await _savePosts();
  }

  Future<void> _deletePost(_Post post) async {
    setState(() => _posts.removeWhere((e) => e.id == post.id));
    await _savePosts();
    if (post.mediaPath.isNotEmpty) {
      try {
        final f = File(post.mediaPath);
        if (await f.exists()) await f.delete();
      } catch (_) {}
    }
  }

  Future<void> _copyCaption(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(tr('کپی شد.', 'Copied.', 'تم النسخ.'))),
    );
  }

  Widget _postCard(_Post p) {
    final theme = Theme.of(context);
    final overdue = p.scheduledAt.isBefore(DateTime.now());
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _mediaThumb(p.mediaPath, 72),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.caption.isEmpty
                        ? tr('(بدون کپشن)', '(no caption)', '(بدون تسمية)')
                        : p.caption,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.schedule, size: 16),
                      const SizedBox(width: 4),
                      Text(_fmt(p.scheduledAt),
                          style: theme.textTheme.bodySmall),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tr('وضعیت: در صف، منتظر اتصال اینستاگرام',
                        'Status: queued, waiting for Instagram connection',
                        'الحالة: في القائمة بانتظار ربط إنستغرام'),
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: Colors.orange),
                  ),
                  Text(
                    PublishLevel.shortNote(_level, widget.lang),
                    style: theme.textTheme.bodySmall,
                  ),
                  if (overdue)
                    Text(
                      tr('زمان این پست گذشته است و هنوز منتشر نشده.',
                          'The time for this post has passed and it is not published.',
                          'مر وقت هذا المنشور ولم يُنشر بعد.'),
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: theme.colorScheme.error),
                    ),
                ],
              ),
            ),
            Column(
              children: [
                IconButton(
                  icon: const Icon(Icons.copy),
                  tooltip: tr('کپی کپشن', 'Copy caption', 'نسخ التسمية'),
                  onPressed: () => _copyCaption(p.caption),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: tr('حذف', 'Delete', 'حذف'),
                  onPressed: () => _deletePost(p),
                ),
              ],
            ),
          ],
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

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              tr('تقویم و انتشار', 'Calendar & publishing',
                  'التقويم والنشر'),
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            Card(
              color: Colors.orange.withValues(alpha: 0.15),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.info_outline, color: Colors.orange),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(tr(
                        'وضعیت: اینستاگرام هنوز وصل نیست. پست‌هایی که اینجا می‌سازید با عکس یا ویدئو و زمانشان ذخیره می‌شوند، ولی تا قبل از اتصال رسمی (Meta API) چیزی منتشر نمی‌شود. بعد از اتصال، طبق سطح اختیار انتخاب‌شده اجرا می‌شوند.',
                        'Status: Instagram is not connected yet. Posts you create here are saved with their photo or video and time, but nothing is published until the official connection (Meta API). After connection they run according to the chosen authority level.',
                        'الحالة: إنستغرام غير متصل بعد. المنشورات التي تنشئها هنا تُحفظ مع الصورة أو الفيديو والوقت، لكن لن يُنشر شيء قبل الربط الرسمي (Meta API). بعد الربط تعمل حسب مستوى الصلاحية المختار.',
                      )),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr('سطح اختیار ربات برای انتشار',
                          'Robot authority level for publishing',
                          'مستوى صلاحية الروبوت للنشر'),
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: PublishLevel.all
                          .map(
                            (l) => ChoiceChip(
                              label: Text(PublishLevel.title(l, widget.lang)),
                              selected: _level == l,
                              onSelected: (_) => _setLevel(l),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      PublishLevel.description(_level, widget.lang),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Text(
                    tr('صف انتشار (${_posts.length})',
                        'Publishing queue (${_posts.length})',
                        'قائمة النشر (${_posts.length})'),
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                FilledButton.icon(
                  onPressed: _addPost,
                  icon: const Icon(Icons.add),
                  label: Text(tr('پست جدید', 'New post', 'منشور جديد')),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_posts.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Text(
                    tr(
                      'هنوز پستی در صف نیست. یک عکس یا ویدئو، کپشن و زمان انتشار انتخاب کنید.',
                      'No posts in the queue yet. Choose a photo or video, a caption and a publishing time.',
                      'لا توجد منشورات في القائمة بعد. اختر صورة أو فيديو وتسمية ووقت النشر.',
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            else
              ..._posts.map(_postCard),
          ],
        ),
      ),
    );
  }
}

class _PostDialog extends StatefulWidget {
  final String lang;
  final List<String> drafts;

  const _PostDialog({required this.lang, required this.drafts});

  @override
  State<_PostDialog> createState() => _PostDialogState();
}

class _PostDialogState extends State<_PostDialog> {
  final TextEditingController _caption = TextEditingController();
  String _mediaPath = '';
  DateTime? _when;
  String? _error;

  String tr(String fa, String en, String ar) {
    if (widget.lang == 'en') return en;
    if (widget.lang == 'ar') return ar;
    return fa;
  }

  @override
  void dispose() {
    _caption.dispose();
    super.dispose();
  }

  Future<void> _deleteCurrentMedia() async {
    if (_mediaPath.isEmpty) return;
    try {
      final f = File(_mediaPath);
      if (await f.exists()) await f.delete();
    } catch (_) {}
  }

  Future<void> _pickMedia() async {
    try {
      final res = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'mp4', 'mov'],
        allowMultiple: false,
      );
      if (res == null || res.files.isEmpty) return;
      final src = res.files.single.path;
      if (src == null) return;

      final docs = await getApplicationDocumentsDirectory();
      final sep = Platform.pathSeparator;
      final dir = Directory('${docs.path}${sep}sen_insta_media');
      if (!await dir.exists()) await dir.create(recursive: true);
      final name = src.split(RegExp(r'[\\/]')).last;
      final dest =
          '${dir.path}$sep${DateTime.now().millisecondsSinceEpoch}_$name';
      await File(src).copy(dest);

      await _deleteCurrentMedia();
      if (!mounted) return;
      setState(() {
        _mediaPath = dest;
        _error = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = tr(
          'انتخاب فایل انجام نشد. دوباره تلاش کنید.',
          'Could not pick the file. Please try again.',
          'تعذر اختيار الملف. حاول مرة أخرى.',
        );
      });
    }
  }

  Future<void> _removeMedia() async {
    await _deleteCurrentMedia();
    if (!mounted) return;
    setState(() => _mediaPath = '');
  }

  Future<void> _pickDraft() async {
    if (widget.drafts.isEmpty) {
      setState(() {
        _error = tr(
          'هنوز پیش‌نویسی ندارید. از بخش «محتوا» کپشن بسازید و ذخیره کنید.',
          'You have no drafts yet. Create and save a caption in the Content section.',
          'ليس لديك مسودات بعد. أنشئ تسمية واحفظها من قسم المحتوى.',
        );
      });
      return;
    }
    final chosen = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(tr('انتخاب پیش‌نویس', 'Choose a draft', 'اختيار مسودة')),
        children: widget.drafts
            .map(
              (d) => SimpleDialogOption(
                onPressed: () => Navigator.of(ctx).pop(d),
                child: Text(d, maxLines: 3, overflow: TextOverflow.ellipsis),
              ),
            )
            .toList(),
      ),
    );
    if (chosen == null || !mounted) return;
    setState(() {
      _caption.text = chosen;
      _error = null;
    });
  }

  Future<void> _pickWhen() async {
    final now = DateTime.now();
    final initial = _when ?? now.add(const Duration(hours: 1));
    final d = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (d == null || !mounted) return;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (t == null || !mounted) return;
    setState(() {
      _when = DateTime(d.year, d.month, d.day, t.hour, t.minute);
      _error = null;
    });
  }

  Future<void> _cancel() async {
    await _deleteCurrentMedia();
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  void _submit() {
    final caption = _caption.text.trim();
    if (caption.isEmpty && _mediaPath.isEmpty) {
      setState(() {
        _error = tr(
          'کپشن بنویسید یا یک عکس یا ویدئو انتخاب کنید.',
          'Write a caption or choose a photo or video.',
          'اكتب تسمية أو اختر صورة أو فيديو.',
        );
      });
      return;
    }
    if (_when == null) {
      setState(() {
        _error = tr(
          'زمان انتشار را انتخاب کنید.',
          'Choose the publishing time.',
          'اختر وقت النشر.',
        );
      });
      return;
    }
    Navigator.of(context).pop(
      _Post(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        caption: caption,
        mediaPath: _mediaPath,
        scheduledAt: _when!,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(tr('پست جدید', 'New post', 'منشور جديد')),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _mediaThumb(_mediaPath, 72),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: _pickMedia,
                          icon: const Icon(Icons.perm_media_outlined),
                          label: Text(tr('انتخاب عکس یا ویدئو',
                              'Choose photo or video', 'اختيار صورة أو فيديو')),
                        ),
                        if (_mediaPath.isNotEmpty)
                          TextButton(
                            onPressed: _removeMedia,
                            child: Text(tr('حذف فایل', 'Remove file',
                                'إزالة الملف')),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                tr('عکس: jpg یا png — ویدئو: mp4 یا mov',
                    'Photo: jpg or png — Video: mp4 or mov',
                    'صورة: jpg أو png — فيديو: mp4 أو mov'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _caption,
                maxLines: 6,
                decoration: InputDecoration(
                  labelText: tr('کپشن', 'Caption', 'التسمية'),
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: _pickDraft,
                icon: const Icon(Icons.bookmark_outline),
                label: Text(tr('انتخاب از پیش‌نویس‌ها',
                    'Choose from drafts', 'اختيار من المسودات')),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _pickWhen,
                icon: const Icon(Icons.schedule),
                label: Text(
                  _when == null
                      ? tr('انتخاب تاریخ و ساعت انتشار',
                          'Choose date and time', 'اختيار التاريخ والوقت')
                      : _fmt(_when!),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _cancel,
          child: Text(tr('انصراف', 'Cancel', 'إلغاء')),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(tr('افزودن به صف', 'Add to queue', 'إضافة إلى القائمة')),
        ),
      ],
    );
  }
}
