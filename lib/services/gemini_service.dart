import 'dart:convert';
import 'package:http/http.dart' as http;

/// استثناء مخصص يحمل رسالة عربية واضحة للمستخدم عند فشل الاتصال بالخدمة.
class GeminiException implements Exception {
  final String message;
  GeminiException(this.message);

  @override
  String toString() => message;
}

/// نتيجة تصحيح الجواب: هل هو صحيح + سبب مختصر.
class AnswerCheckResult {
  final bool correct;
  final String feedback;
  const AnswerCheckResult(this.correct, this.feedback);
}

class GeminiService {
  // يُمرَّر وقت البناء عبر --dart-define=GEMINI_API_KEY=... ولا يُكتب داخل السورس.
  static const String _apiKey = String.fromEnvironment('GEMINI_API_KEY');
  static const String _model = 'gemini-1.5-flash';

  static Uri _endpoint() => Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/$_model:generateContent?key=$_apiKey',
      );

  static Future<Map<String, dynamic>> _call(String prompt) async {
    if (_apiKey.isEmpty) {
      throw GeminiException(
        'مفتاح خدمة الذكاء الاصطناعي غير مهيأ في هذا الإصدار من التطبيق.',
      );
    }

    http.Response response;
    try {
      response = await http
          .post(
            _endpoint(),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'contents': [
                {
                  'parts': [
                    {'text': prompt}
                  ]
                }
              ],
              'generationConfig': {
                'responseMimeType': 'application/json',
                'temperature': 0.2,
              }
            }),
          )
          .timeout(const Duration(seconds: 25));
    } catch (_) {
      throw GeminiException('تأكد من الاتصال بالإنترنت ثم حاول مرة أخرى.');
    }

    if (response.statusCode != 200) {
      throw GeminiException(
        'تعذر الاتصال بخدمة التصحيح حاليًا (رمز الخطأ ${response.statusCode}).',
      );
    }

    late final Map<String, dynamic> data;
    try {
      data = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      final String text =
          data['candidates'][0]['content']['parts'][0]['text'] as String;
      try {
        return jsonDecode(text) as Map<String, dynamic>;
      } catch (_) {
        final match = RegExp(r'\{[\s\S]*\}').firstMatch(text);
        if (match != null) {
          return jsonDecode(match.group(0)!) as Map<String, dynamic>;
        }
        rethrow;
      }
    } catch (_) {
      throw GeminiException('تعذر فهم رد الخدمة، حاول مرة أخرى.');
    }
  }

  /// يرسل السؤال وجواب الطالب والجواب المرجعي إلى Gemini ويرجع تقييمًا للمعنى
  /// وليس مطابقة حرفية للنص.
  static Future<AnswerCheckResult> checkAnswer({
    required String question,
    required String referenceAnswer,
    required String userAnswer,
  }) async {
    final prompt = '''
أنت مصحّح أسئلة تربية إسلامية لصف سادس ابتدائي بالمنهج العراقي.
السؤال: "$question"
الجواب الصحيح المرجعي: "$referenceAnswer"
جواب الطالب: "$userAnswer"

قيّم إذا كان جواب الطالب يحمل نفس المعنى والمضمون الصحيح للجواب المرجعي، حتى لو اختلفت الصياغة أو الترتيب أو كان التعبير غير مطابق لفظيًا لكنه صحيح من حيث المعنى. لا تشترط التطابق الحرفي إطلاقًا.

أجب حصرًا بصيغة JSON صحيحة بدون أي نص إضافي قبلها أو بعدها، بهذا الشكل بالضبط:
{"correct": true أو false, "feedback": "سبب مختصر جدًا بالعربية لا يتجاوز سطرًا واحدًا"}
''';

    final result = await _call(prompt);
    final bool correct = (result['correct'] as bool?) ?? false;
    final String feedback = (result['feedback'] as String?)?.trim() ?? '';
    return AnswerCheckResult(
      correct,
      feedback.isNotEmpty
          ? feedback
          : (correct ? 'إجابة صحيحة.' : 'إجابة غير صحيحة.'),
    );
  }

  /// يشرح المقصود من السؤال نفسه (وليس الجواب) عند التباس السؤال على الطالب.
  static Future<String> explainQuestion(String question) async {
    final prompt = '''
أنت معلم تربية إسلامية لصف سادس ابتدائي بالمنهج العراقي.
اشرح للطالب المقصود من السؤال التالي بأسلوب مبسط وواضح بالعربية الفصحى السهلة، ووضّح بالضبط ماذا يُطلب منه، دون ذكر نص الجواب الصحيح مباشرة قدر الإمكان. لا تتجاوز أربعة أسطر.
السؤال: "$question"

أجب حصرًا بصيغة JSON صحيحة بدون أي نص إضافي، بهذا الشكل بالضبط:
{"explanation": "نص الشرح هنا"}
''';

    final result = await _call(prompt);
    final String explanation =
        (result['explanation'] as String?)?.trim() ?? '';
    if (explanation.isEmpty) {
      throw GeminiException('تعذر توليد الشرح، حاول مرة أخرى.');
    }
    return explanation;
  }
}
