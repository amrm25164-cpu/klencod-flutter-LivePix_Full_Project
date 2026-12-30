import 'dart:io';
import 'package:flutter/material.dart';

class EditorScreen extends StatelessWidget {
  final String imagePath;

  const EditorScreen({super.key, required this.imagePath});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('معاينة الصورة')),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.file(
                  File(imagePath),
                  width: double.infinity,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Center(
                    child: Text('تعذّر عرض الصورة'),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'تم اختيار الصورة',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'إنشاء الحركة وتصدير Apple Live Photo سيُضافان في المرحلة التالية.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white60),
            ),
            const SizedBox(height: 18),
          ],
        ),
      ),
    );
  }
}
