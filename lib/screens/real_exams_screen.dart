import 'package:flutter/material.dart';

import 'webview_screen.dart';

class ExamLink {
  final String title;
  final String url;
  const ExamLink(this.title, this.url);
}

/// روابط حقيقية لمصادر عراقية تنشر أسئلة التمهيدي لمادة التربية الإسلامية
/// لسادس ابتدائي من سنوات سابقة، مجمّعة بقائمة واحدة كما طلب المستخدم.
const List<ExamLink> examLinks = [
  ExamLink(
    'أسئلة الإسلامية التمهيدي سادس ابتدائي 2022 - 2026 (كل السنوات)',
    'https://www.amsebehm2017.com/2026/04/islamic-questions-6th-primary-iraq.html',
  ),
  ExamLink(
    'أسئلة الإسلامية التمهيدي سادس ابتدائي 2024 مع الحل',
    'https://mlazemna.com/tm24pis/',
  ),
  ExamLink(
    'حل أسئلة الإسلامية سادس ابتدائي تمهيدي 2024',
    'https://mlazemna.com/tm24pish/',
  ),
  ExamLink(
    'أسئلة التربية الإسلامية التمهيدي 2024 - سادس ابتدائي',
    'https://www.amsebehm2017.com/2024/02/2024_6.html',
  ),
  ExamLink(
    'جميع أسئلة التمهيدي للسادس الابتدائي 2024 (كل المواد)',
    'https://www.amsebehm2017.com/2024/02/2024_103.html',
  ),
  ExamLink(
    'نماذج أسئلة نصف السنة سادس ابتدائي (كل المواد)',
    'https://www.amsebehm2017.com/2024/12/qu6mid.html',
  ),
];

class RealExamsScreen extends StatelessWidget {
  const RealExamsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('أسئلة التمهيدي الحقيقية')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: examLinks.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final link = examLinks[i];
          return Card(
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              leading: const Icon(Icons.description_outlined),
              title: Text(link.title),
              trailing: const Icon(Icons.arrow_back_ios_new, size: 14),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      ExamWebViewScreen(title: link.title, url: link.url),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
