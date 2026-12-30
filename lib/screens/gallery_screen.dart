import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});
  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  List<FileSystemEntity> _items = [];
  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final dir = await getApplicationDocumentsDirectory();
    final root = Directory('${dir.path}/LivePix');
    if (await root.exists()) {
      final items = root.listSync().whereType<Directory>().toList()
        ..sort((a, b) => b.path.compareTo(a.path));
      if (mounted) setState(() => _items = items);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('المحفوظات')),
    body: _items.isEmpty
      ? const Center(child: Text('لا توجد حزم محفوظة حتى الآن'))
      : ListView.builder(
          itemCount: _items.length,
          itemBuilder: (_, i) => ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: Text(_items[i].path.split(Platform.pathSeparator).last),
            subtitle: const Text('صورة + فيديو + ملف تعريف'),
          ),
        ),
  );
}
