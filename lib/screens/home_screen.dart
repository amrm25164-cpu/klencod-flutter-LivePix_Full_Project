import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/live_pair_service.dart';
import 'gallery_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _picker = ImagePicker();
  final _service = LivePairService();
  XFile? _photo;
  XFile? _motion;
  bool _busy = false;
  String? _result;

  Future<void> _pickPhoto() async {
    final file = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 100);
    if (file != null) setState(() { _photo = file; _result = null; });
  }

  Future<void> _pickMotion() async {
    final file = await _picker.pickVideo(source: ImageSource.gallery, maxDuration: const Duration(seconds: 5));
    if (file != null) setState(() { _motion = file; _result = null; });
  }

  Future<void> _createPair() async {
    if (_photo == null || _motion == null) return;
    setState(() => _busy = true);
    try {
      final path = await _service.createPair(
        photo: File(_photo!.path),
        motion: File(_motion!.path),
      );
      if (mounted) setState(() => _result = path);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر إنشاء الحزمة: $e')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _fileTile(String title, String? path, IconData icon, VoidCallback onTap) {
    return Card(
      color: const Color(0xFF20232B),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFFB8ACFF)),
        title: Text(title),
        subtitle: Text(path == null ? 'لم يتم الاختيار بعد' : path.split(Platform.pathSeparator).last,
            maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: const Icon(Icons.add_circle_outline),
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('LivePix'), actions: [
        IconButton(
          tooltip: 'المحفوظات',
          icon: const Icon(Icons.collections_outlined),
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GalleryScreen())),
        ),
      ]),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 18),
          const Icon(Icons.motion_photos_on, size: 66, color: Color(0xFFB8ACFF)),
          const SizedBox(height: 14),
          const Text('حوّل الصورة إلى ذكرى متحركة',
              textAlign: TextAlign.center, style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('اختر صورة ومقطع حركة قصيرًا، ثم أنشئ حزمة مرتبطة بهما.',
              textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 28),
          _fileTile('الصورة الثابتة', _photo?.path, Icons.image_outlined, _pickPhoto),
          _fileTile('مقطع الحركة (حتى 5 ثوانٍ)', _motion?.path, Icons.videocam_outlined, _pickMotion),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: (_photo != null && _motion != null && !_busy) ? _createPair : null,
            icon: _busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.auto_awesome),
            label: Text(_busy ? 'جارٍ الإنشاء...' : 'إنشاء LivePix'),
          ),
          if (_result != null) ...[
            const SizedBox(height: 14),
            const Text('تم إنشاء الحزمة محليًا:', style: TextStyle(color: Colors.greenAccent)),
            SelectableText(_result!, style: const TextStyle(fontSize: 12)),
          ],
          const SizedBox(height: 24),
          const Text('ملاحظة: هذه النسخة تنشئ زوج ملفات محليًا مع ملف تعريف مشترك. دعم Apple Live Photo الأصلي وبياناته الوصفية غير منفّذ بعد.',
              style: TextStyle(color: Colors.orangeAccent, fontSize: 12)),
        ],
      ),
    );
  }
}
