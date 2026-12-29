import 'package:flutter/material.dart';

import '../theme.dart';
import 'practice_screen.dart';
import 'real_exams_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('فيروز إسلامية')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 6),
              const Text(
                'التربية الإسلامية - الصف السادس الابتدائي',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: feirouzDark,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 28),
              _HomeCard(
                icon: Icons.edit_note_rounded,
                title: 'تمرين سؤال وجواب',
                subtitle: 'اكتب جوابك بنفسك وتحقق منه فورًا',
                color: feirouzPrimary,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PracticeScreen()),
                ),
              ),
              const SizedBox(height: 18),
              _HomeCard(
                icon: Icons.public_rounded,
                title: 'أسئلة التمهيدي الحقيقية',
                subtitle: 'كل أسئلة السنوات الماضية مجمّعة بقائمة واحدة',
                color: feirouzAccent,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RealExamsScreen()),
                ),
              ),
              const Spacer(),
              const Text(
                'يحتاج التطبيق اتصالًا فعّالًا بالإنترنت لاستخدام كل ميزاته.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.black45),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _HomeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_back_ios_new,
                  size: 16, color: Colors.black38),
            ],
          ),
        ),
      ),
    );
  }
}
