import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:video_player/video_player.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LivePixApp());
}

class LivePixApp extends StatelessWidget {
  const LivePixApp({super.key});

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFFC6A8FF);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'LivePix',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF101114),
        colorScheme: ColorScheme.fromSeed(
          seedColor: accent,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class SavedMoment {
  const SavedMoment({
    required this.id,
    required this.title,
    required this.photoPath,
    required this.videoPath,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String photoPath;
  final String videoPath;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'photoPath': photoPath,
        'videoPath': videoPath,
        'createdAt': createdAt.toIso8601String(),
      };

  factory SavedMoment.fromJson(Map<String, dynamic> json) => SavedMoment(
        id: json['id'] as String,
        title: json['title'] as String? ?? 'لحظة جديدة',
        photoPath: json['photoPath'] as String,
        videoPath: json['videoPath'] as String,
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ImagePicker _picker = ImagePicker();
  final TextEditingController _titleController =
      TextEditingController(text: 'لحظتي الجميلة');

  XFile? _photo;
  XFile? _video;
  VideoPlayerController? _videoController;
  List<SavedMoment> _moments = [];
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _loadMoments();
  }

  Future<Directory> _libraryDirectory() async {
    final root = await getApplicationDocumentsDirectory();
    final directory = Directory('${root.path}/LivePix');
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    return directory;
  }

  Future<File> _indexFile() async {
    final directory = await _libraryDirectory();
    return File('${directory.path}/moments.json');
  }

  Future<void> _loadMoments() async {
    try {
      final file = await _indexFile();
      if (!await file.exists()) return;
      final decoded = jsonDecode(await file.readAsString()) as List<dynamic>;
      final loaded = decoded
          .map((item) =>
              SavedMoment.fromJson(Map<String, dynamic>.from(item as Map)))
          .where((moment) =>
              File(moment.photoPath).existsSync() &&
              File(moment.videoPath).existsSync())
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      if (mounted) setState(() => _moments = loaded);
    } catch (e) {
      _showMessage('تعذر تحميل المحفوظات: $e');
    }
  }

  Future<void> _writeMoments(List<SavedMoment> moments) async {
    final file = await _indexFile();
    await file.writeAsString(
      const JsonEncoder.withIndent('  ')
          .convert(moments.map((moment) => moment.toJson()).toList()),
      flush: true,
    );
  }

  Future<void> _pickPhoto() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 100,
      );
      if (file == null || !mounted) return;
      setState(() => _photo = file);
    } catch (e) {
      _showMessage('تعذر اختيار الصورة: $e');
    }
  }

  Future<void> _pickVideo() async {
    VideoPlayerController? newController;
    try {
      final file = await _picker.pickVideo(source: ImageSource.gallery);
      if (file == null || !mounted) return;

      newController = VideoPlayerController.file(File(file.path));
      await newController.initialize();
      await _videoController?.dispose();

      if (!mounted) {
        await newController.dispose();
        return;
      }

      setState(() {
        _video = file;
        _videoController = newController;
      });
    } catch (e) {
      await newController?.dispose();
      _showMessage('تعذر اختيار الفيديو: $e');
    }
  }

  Future<void> _saveMoment() async {
    if (_photo == null || _video == null) {
      _showMessage('اختَر صورة وفيديو قبل الحفظ');
      return;
    }
    if (_busy) return;

    setState(() => _busy = true);
    try {
      final directory = await _libraryDirectory();
      final now = DateTime.now();
      final id = '${now.millisecondsSinceEpoch}';
      final photoExtension = _extensionOf(_photo!.name, 'jpg');
      final videoExtension = _extensionOf(_video!.name, 'mp4');
      final photoPath = '${directory.path}/$id-photo.$photoExtension';
      final videoPath = '${directory.path}/$id-video.$videoExtension';

      await File(_photo!.path).copy(photoPath);
      try {
        await File(_video!.path).copy(videoPath);
      } catch (_) {
        await File(photoPath).delete().catchError((_) => File(photoPath));
        rethrow;
      }

      final moment = SavedMoment(
        id: id,
        title: _titleController.text.trim().isEmpty
            ? 'لحظة جديدة'
            : _titleController.text.trim(),
        photoPath: photoPath,
        videoPath: videoPath,
        createdAt: now,
      );

      final updated = [moment, ..._moments];
      await _writeMoments(updated);
      if (!mounted) return;
      setState(() => _moments = updated);
      _showMessage('تم حفظ اللحظة داخل مكتبة LivePix');
    } catch (e) {
      _showMessage('تعذر حفظ اللحظة: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _extensionOf(String name, String fallback) {
    final dot = name.lastIndexOf('.');
    if (dot < 0 || dot == name.length - 1) return fallback;
    final extension = name.substring(dot + 1).toLowerCase();
    if (!RegExp(r'^[a-z0-9]{1,8}$').hasMatch(extension)) return fallback;
    return extension;
  }

  Future<void> _shareSelection() async {
    if (_photo == null || _video == null) {
      _showMessage('اختَر صورة وفيديو أولًا');
      return;
    }
    try {
      await Share.shareXFiles(
        [_photo!, _video!],
        text: 'لحظة من LivePix',
      );
    } catch (e) {
      _showMessage('تعذرت المشاركة: $e');
    }
  }

  Future<void> _shareMoment(SavedMoment moment) async {
    try {
      await Share.shareXFiles(
        [XFile(moment.photoPath), XFile(moment.videoPath)],
        text: moment.title,
      );
    } catch (e) {
      _showMessage('تعذرت مشاركة اللحظة: $e');
    }
  }

  Future<void> _openLibrary() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => LibraryPage(
          moments: _moments,
          onShare: _shareMoment,
          onDelete: _deleteMoment,
        ),
      ),
    );
    await _loadMoments();
  }

  Future<void> _deleteMoment(SavedMoment moment) async {
    try {
      for (final path in [moment.photoPath, moment.videoPath]) {
        final file = File(path);
        if (await file.exists()) await file.delete();
      }
      final updated = _moments.where((item) => item.id != moment.id).toList();
      await _writeMoments(updated);
      if (mounted) setState(() => _moments = updated);
    } catch (e) {
      _showMessage('تعذر حذف اللحظة: $e');
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  void dispose() {
    _videoController?.dispose();
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _videoController;
    return Scaffold(
      appBar: AppBar(
        title: const Text('LivePix',
            style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: .4)),
        actions: [
          IconButton(
            tooltip: 'مكتبتي',
            onPressed: _openLibrary,
            icon: Badge(
              isLabelVisible: _moments.isNotEmpty,
              label: Text('${_moments.length}'),
              child: const Icon(Icons.photo_library_outlined),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(21),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(25),
                gradient: const LinearGradient(
                  colors: [Color(0xFF302344), Color(0xFF171923)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(color: Colors.white.withValues(alpha: .08)),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.auto_awesome_rounded,
                      color: Color(0xFFC6A8FF), size: 30),
                  SizedBox(height: 13),
                  Text('احتفظ باللحظة… مش بالصورة بس',
                      style:
                          TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
                  SizedBox(height: 7),
                  Text(
                    'اجمع صورة وفيديو في ذكرى واحدة، واحفظها في مكتبتك المحلية وشاركها وقت ما تحب.',
                    style: TextStyle(color: Color(0xFFB9B6C5), height: 1.5),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('إنشاء لحظة',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text('${_moments.length} محفوظة',
                    style: const TextStyle(color: Color(0xFF9C99A7))),
              ],
            ),
            const SizedBox(height: 12),
            _buildPreview(controller),
            const SizedBox(height: 14),
            TextField(
              controller: _titleController,
              textDirection: TextDirection.rtl,
              decoration: InputDecoration(
                labelText: 'اسم اللحظة',
                hintText: 'اكتب اسمًا للذكرى',
                prefixIcon: const Icon(Icons.edit_outlined),
                filled: true,
                fillColor: const Color(0xFF1B1C22),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 13),
            Row(
              children: [
                Expanded(
                  child: _ActionTile(
                    icon: Icons.image_outlined,
                    title: 'اختيار صورة',
                    subtitle: _photo == null ? 'من المعرض' : 'تم اختيارها',
                    onTap: _busy ? null : _pickPhoto,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ActionTile(
                    icon: Icons.videocam_outlined,
                    title: 'اختيار فيديو',
                    subtitle: _video == null ? 'من المعرض' : 'تم اختياره',
                    onTap: _busy ? null : _pickVideo,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 13),
            FilledButton.icon(
              onPressed: _busy ? null : _saveMoment,
              icon: _busy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_alt_rounded),
              label: Text(_busy ? 'جارٍ الحفظ…' : 'حفظ في مكتبتي'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(53),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
            ),
            const SizedBox(height: 9),
            OutlinedButton.icon(
              onPressed: _shareSelection,
              icon: const Icon(Icons.share_rounded),
              label: const Text('مشاركة الصورة والفيديو'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'ملاحظة: الحفظ الحالي ينشئ ذكرى محلية من ملف صورة وملف فيديو منفصلين. لا ينشئ بعد صيغة Apple Live Photo الأصلية.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Color(0xFF888895), fontSize: 11.5, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreview(VideoPlayerController? controller) {
    return Container(
      height: 315,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFF1B1C22),
        borderRadius: BorderRadius.circular(23),
        border: Border.all(color: Colors.white.withValues(alpha: .07)),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (_photo != null)
            Image.file(File(_photo!.path), fit: BoxFit.cover)
          else
            const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.photo_camera_back_outlined,
                      size: 52, color: Color(0xFF777583)),
                  SizedBox(height: 10),
                  Text('معاينة الصورة',
                      style: TextStyle(color: Color(0xFFAAA7B4))),
                ],
              ),
            ),
          if (controller != null && controller.value.isInitialized)
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                margin: const EdgeInsets.all(11),
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: .76),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        if (controller.value.isPlaying) {
                          controller.pause();
                        } else {
                          controller.play();
                        }
                        setState(() {});
                      },
                      icon: Icon(controller.value.isPlaying
                          ? Icons.pause_circle_filled
                          : Icons.play_circle_fill),
                    ),
                    Expanded(
                      child: VideoProgressIndicator(
                        controller,
                        allowScrubbing: true,
                        colors: const VideoProgressColors(
                          playedColor: Color(0xFFC6A8FF),
                          bufferedColor: Color(0xFF77717F),
                          backgroundColor: Color(0xFF44414B),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.videocam_outlined, size: 18),
                  ],
                ),
              ),
            )
          else if (_video != null)
            const Positioned(
              bottom: 13,
              right: 13,
              child: Chip(label: Text('الفيديو جاهز')),
            ),
        ],
      ),
    );
  }
}

class LibraryPage extends StatelessWidget {
  const LibraryPage({
    super.key,
    required this.moments,
    required this.onShare,
    required this.onDelete,
  });

  final List<SavedMoment> moments;
  final ValueChanged<SavedMoment> onShare;
  final ValueChanged<SavedMoment> onDelete;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('مكتبتي')),
      body: moments.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.collections_bookmark_outlined,
                        size: 58, color: Color(0xFF777583)),
                    SizedBox(height: 12),
                    Text('لسه مفيش لحظات محفوظة',
                        style: TextStyle(
                            fontSize: 17, fontWeight: FontWeight.bold)),
                    SizedBox(height: 6),
                    Text('ارجع للشاشة الرئيسية واحفظ أول لحظة.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Color(0xFF9C99A7))),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: moments.length,
              separatorBuilder: (_, __) => const SizedBox(height: 11),
              itemBuilder: (context, index) {
                final moment = moments[index];
                return Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF1B1C22),
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(9),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(11),
                      child: Image.file(
                        File(moment.photoPath),
                        width: 62,
                        height: 62,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const SizedBox(
                          width: 62,
                          height: 62,
                          child: Icon(Icons.broken_image_outlined),
                        ),
                      ),
                    ),
                    title: Text(moment.title,
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text(
                      '${moment.createdAt.year}/${moment.createdAt.month.toString().padLeft(2, '0')}/${moment.createdAt.day.toString().padLeft(2, '0')}',
                    ),
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'share') onShare(moment);
                        if (value == 'delete') {
                          showDialog<void>(
                            context: context,
                            builder: (dialogContext) => AlertDialog(
                              title: const Text('حذف اللحظة؟'),
                              content: const Text(
                                  'سيتم حذف نسختها المحفوظة من مكتبة LivePix.'),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(dialogContext),
                                  child: const Text('إلغاء'),
                                ),
                                FilledButton(
                                  onPressed: () {
                                    Navigator.pop(dialogContext);
                                    onDelete(moment);
                                  },
                                  child: const Text('حذف'),
                                ),
                              ],
                            ),
                          );
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(
                            value: 'share', child: Text('مشاركة')),
                        PopupMenuItem(
                            value: 'delete', child: Text('حذف')),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF1B1C22),
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: const Color(0xFFC6A8FF), size: 25),
              const SizedBox(height: 12),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(subtitle,
                  style: const TextStyle(
                      color: Color(0xFF9C99A7), fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}