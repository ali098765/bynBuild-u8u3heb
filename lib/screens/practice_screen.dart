import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../models/question.dart';
import '../services/gemini_service.dart';
import '../theme.dart';

class PracticeScreen extends StatefulWidget {
  const PracticeScreen({super.key});

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  final List<String> _topics = const ['الكل', 'عقيدة', 'فقه', 'سيرة', 'أخلاق'];

  List<Question> _all = [];
  List<Question> _filtered = [];
  int _index = 0;
  String _selectedTopic = 'الكل';

  final TextEditingController _answerController = TextEditingController();

  bool _loadingQuestions = true;
  String? _loadError;

  bool _checking = false;
  bool _explaining = false;

  String? _resultText;
  bool? _resultCorrect;
  String? _answerShown;
  String? _explanationText;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  @override
  void dispose() {
    _answerController.dispose();
    super.dispose();
  }

  Future<void> _loadQuestions() async {
    try {
      final raw = await rootBundle.loadString('assets/questions.json');
      final List<dynamic> list = jsonDecode(raw) as List<dynamic>;
      _all = list
          .map((e) => Question.fromJson(e as Map<String, dynamic>))
          .toList();
      _applyFilter();
      if (mounted) setState(() => _loadingQuestions = false);
    } catch (_) {
      if (mounted) {
        setState(() {
          _loadingQuestions = false;
          _loadError = 'تعذر تحميل بنك الأسئلة من التطبيق.';
        });
      }
    }
  }

  void _applyFilter() {
    _filtered = _selectedTopic == 'الكل'
        ? List.of(_all)
        : _all.where((q) => q.topic == _selectedTopic).toList();
    _index = 0;
    _resetAnswerState();
  }

  void _resetAnswerState() {
    _answerController.clear();
    _resultText = null;
    _resultCorrect = null;
    _answerShown = null;
    _explanationText = null;
  }

  Question? get _current => _filtered.isEmpty ? null : _filtered[_index];

  Future<void> _checkAnswer() async {
    final q = _current;
    if (q == null) return;
    final userAnswer = _answerController.text.trim();
    if (userAnswer.isEmpty) {
      setState(() {
        _resultCorrect = null;
        _resultText = 'اكتب جوابك أولًا قبل التحقق.';
      });
      return;
    }

    setState(() {
      _checking = true;
      _resultText = null;
      _resultCorrect = null;
    });

    try {
      final result = await GeminiService.checkAnswer(
        question: q.question,
        referenceAnswer: q.answer,
        userAnswer: userAnswer,
      );
      if (!mounted) return;
      setState(() {
        _resultCorrect = result.correct;
        _resultText = result.feedback;
      });
    } on GeminiException catch (e) {
      if (mounted) _showErrorDialog(e.message);
    } catch (_) {
      if (mounted) _showErrorDialog('حدث خطأ غير متوقع، حاول مرة أخرى.');
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _explain() async {
    final q = _current;
    if (q == null) return;

    setState(() {
      _explaining = true;
      _explanationText = null;
    });

    try {
      final text = await GeminiService.explainQuestion(q.question);
      if (!mounted) return;
      setState(() => _explanationText = text);
    } on GeminiException catch (e) {
      if (mounted) _showErrorDialog(e.message);
    } catch (_) {
      if (mounted) _showErrorDialog('حدث خطأ غير متوقع، حاول مرة أخرى.');
    } finally {
      if (mounted) setState(() => _explaining = false);
    }
  }

  void _showAnswer() {
    final q = _current;
    if (q == null) return;
    setState(() => _answerShown = q.answer);
  }

  void _nextQuestion() {
    if (_filtered.isEmpty) return;
    setState(() {
      _index = (_index + 1) % _filtered.length;
      _resetAnswerState();
    });
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تعذر إتمام العملية'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('حسنًا'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تمرين سؤال وجواب')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loadingQuestions) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_loadError != null) {
      return Center(child: Text(_loadError!));
    }
    if (_filtered.isEmpty) {
      return const Center(child: Text('لا توجد أسئلة لهذا التصنيف.'));
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildTopicSelector(),
            const SizedBox(height: 12),
            _buildProgress(),
            const SizedBox(height: 16),
            _buildQuestionCard(),
            const SizedBox(height: 16),
            _buildAnswerField(),
            const SizedBox(height: 16),
            _buildActionButtons(),
            if (_resultText != null) ...[
              const SizedBox(height: 16),
              _buildResultBanner(),
            ],
            if (_answerShown != null) ...[
              const SizedBox(height: 16),
              _buildInfoCard('الجواب الصحيح', _answerShown!, feirouzPrimary),
            ],
            if (_explanationText != null) ...[
              const SizedBox(height: 16),
              _buildInfoCard('شرح السؤال', _explanationText!, feirouzAccent),
            ],
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _nextQuestion,
              icon: const Icon(Icons.navigate_next),
              label: const Text('السؤال التالي'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopicSelector() {
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _topics.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final t = _topics[i];
          final selected = t == _selectedTopic;
          return ChoiceChip(
            label: Text(t),
            selected: selected,
            onSelected: (_) {
              setState(() {
                _selectedTopic = t;
                _applyFilter();
              });
            },
            selectedColor: feirouzPrimary,
            labelStyle: TextStyle(
              color: selected ? Colors.white : feirouzDark,
            ),
          );
        },
      ),
    );
  }

  Widget _buildProgress() {
    return Row(
      children: [
        Text(
          'سؤال ${_index + 1} من ${_filtered.length}',
          style: const TextStyle(
            color: feirouzDark,
            fontWeight: FontWeight.w600,
          ),
        ),
        const Spacer(),
        Text(
          _current?.topic ?? '',
          style: const TextStyle(color: feirouzAccent),
        ),
      ],
    );
  }

  Widget _buildQuestionCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Text(
          _current?.question ?? '',
          style: const TextStyle(fontSize: 17, height: 1.6),
        ),
      ),
    );
  }

  Widget _buildAnswerField() {
    return TextField(
      controller: _answerController,
      maxLines: 3,
      textDirection: TextDirection.rtl,
      decoration: const InputDecoration(hintText: 'اكتب جوابك هنا...'),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        ElevatedButton.icon(
          onPressed: _checking ? null : _checkAnswer,
          icon: _checking
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.check_circle_outline),
          label: Text(_checking ? 'جاري التحقق...' : 'تحقق من جوابي'),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _showAnswer,
                icon: const Icon(Icons.visibility_outlined),
                label: const Text('عرض الجواب'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _explaining ? null : _explain,
                icon: _explaining
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.lightbulb_outline),
                label: const Text('اشرحلي'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildResultBanner() {
    final Color color = _resultCorrect == true
        ? Colors.green
        : _resultCorrect == false
            ? Colors.red
            : feirouzAccent;
    final IconData icon = _resultCorrect == true
        ? Icons.check_circle
        : _resultCorrect == false
            ? Icons.cancel
            : Icons.info_outline;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(_resultText ?? '', style: TextStyle(color: color)),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String title, String content, Color color) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(fontWeight: FontWeight.bold, color: color),
          ),
          const SizedBox(height: 6),
          Text(content, style: const TextStyle(height: 1.5)),
        ],
      ),
    );
  }
}
