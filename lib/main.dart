import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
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
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'LivePix',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF101114),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF9B7BFF),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ImagePicker _picker = ImagePicker();
  XFile? _photo;
  XFile? _video;
  VideoPlayerController? _videoController;
  bool _busy = false;

  Future<void> _pickPhoto() async {
    try {
      final file = await _picker.pickImage(source: ImageSource.gallery);
      if (file == null || !mounted) return;
      setState(() => _photo = file);
    } catch (e) {
      _showMessage('تعذر اختيار الصورة: $e');
    }
  }

  Future<void> _pickVideo() async {
    try {
      final file = await _picker.pickVideo(source: ImageSource.gallery);
      if (file == null || !mounted) return;

      final oldController = _videoController;
      final controller = VideoPlayerController.file(File(file.path));
      await controller.initialize();
      await oldController?.dispose();

      if (!mounted) {
        await controller.dispose();
        return;
      }

      setState(() {
        _video = file;
        _videoController = controller;
      });
    } catch (e) {
      _showMessage('تعذر اختيار الفيديو: $e');
    }
  }

  Future<void> _shareSelection() async {
    final files = <XFile>[
      if (_photo != null) _photo!,
      if (_video != null) _video!,
    ];
    if (files.isEmpty) {
      _showMessage('اختر صورة أو فيديو أولًا');
      return;
    }

    try {
      await Share.shareXFiles(
        files,
        text: 'مشاركة من LivePix',
      );
    } catch (e) {
      _showMessage('تعذرت المشاركة: $e');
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _videoController;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'LivePix',
          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.4),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            tooltip: 'مشاركة',
            onPressed: _shareSelection,
            icon: const Icon(Icons.ios_share_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                gradient: const LinearGradient(
                  colors: [Color(0xFF29213F), Color(0xFF171923)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(color: Colors.white.withValues(alpha: .08)),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.auto_awesome_rounded, color: Color(0xFFC6A8FF), size: 30),
                  SizedBox(height: 16),
                  Text('حوّل لحظتك إلى ذكرى متحركة',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  Text(
                    'اختر صورة ومقطع فيديو من هاتفك، واعرضهما معًا وشارِكهما بسهولة.',
                    style: TextStyle(color: Color(0xFFB9B6C5), height: 1.5),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text('مساحة العمل',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildPreview(controller),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: _ActionTile(
                    icon: Icons.image_outlined,
                    title: 'اختيار صورة',
                    subtitle: _photo == null ? 'من المعرض' : 'تم اختيار صورة',
                    onTap: _busy ? null : _pickPhoto,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ActionTile(
                    icon: Icons.videocam_outlined,
                    title: 'اختيار فيديو',
                    subtitle: _video == null ? 'من المعرض' : 'تم اختيار فيديو',
                    onTap: _busy ? null : _pickVideo,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: _photo == null && _video == null ? null : _shareSelection,
              icon: const Icon(Icons.share_rounded),
              label: const Text('مشاركة العناصر المختارة'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(54),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'معلومة: LivePix في هذه النسخة يربط الصورة والفيديو للعرض والمشاركة، ولا ينشئ صيغة Apple Live Photo الأصلية.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF888895), fontSize: 12, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreview(VideoPlayerController? controller) {
    return Container(
      height: 330,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFF1B1C22),
        borderRadius: BorderRadius.circular(24),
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
                  Icon(Icons.photo_camera_back_outlined, size: 54, color: Color(0xFF777583)),
                  SizedBox(height: 12),
                  Text('معاينة الصورة', style: TextStyle(color: Color(0xFFAAA7B4))),
                ],
              ),
            ),
          if (controller != null && controller.value.isInitialized)
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: .72),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        setState(() {
                          controller.value.isPlaying
                              ? controller.pause()
                              : controller.play();
                        });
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
              bottom: 16,
              right: 16,
              child: Chip(label: Text('الفيديو جاهز')),
            ),
        ],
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
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: const Color(0xFFC6A8FF), size: 26),
              const SizedBox(height: 14),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(subtitle, style: const TextStyle(color: Color(0xFF9C99A7), fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}