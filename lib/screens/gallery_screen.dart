import 'package:flutter/material.dart';

class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('معرض LivePix')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'لا توجد صور محفوظة حاليًا.\nسيظهر المحتوى هنا بعد إضافة نظام الحفظ.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white60, height: 1.6),
          ),
        ),
      ),
    );
  }
}
