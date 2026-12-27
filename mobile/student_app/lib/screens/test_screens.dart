import 'dart:async';
import 'package:flutter/material.dart';
import '../app/services.dart';
import '../app/theme.dart';
import '../ui/kit.dart';
import '../widgets/common.dart';
import 'build_screens.dart';

// ---- Quiz content is demo data. TODO(prd): quizzes + attempts API (server-side timing and grading)
const _questions = [
  ('Which of the following is the correct way to print a message in Python?', ["print('Hello World')", "echo('Hello World')", "console.log('Hello World')", "printf('Hello World')"], 0),
  ('What is the output of print(5 + 3)?', ['5', '8', '53', 'Error'], 1),
  ('Which keyword defines a function in Python?', ['func', 'define', 'def', 'function'], 2),
  ('Which data type is immutable in Python?', ['list', 'dict', 'set', 'tuple'], 3),
  ('What does len([1, 2, 3]) return?', ['2', '3', '4', 'Error'], 1),
];

const _quizzes = [
  ('Python Basics Quiz', 'Python Programming', Icons.code, AppColors.tealDark),
  ('Web Development Test', 'HTML, CSS, JavaScript', Icons.web, kBlue),
  ('Data Science Quiz', 'Data Analysis', Icons.bar_chart, kPurple),
  ('JavaScript Fundamentals', 'JavaScript', Icons.javascript, kOrange),
];

// 41 Tests & Quizzes
class TestsScreen extends StatefulWidget {
  const TestsScreen({super.key});
  @override
  State<TestsScreen> createState() => _TestsScreenState();
}

class _TestsScreenState extends State<TestsScreen> {
  int tab = 0;
  @override
  Widget build(BuildContext context) => Pg(
        'Tests & Quizzes',
        body: Column(children: [
          PillTabs(const ['All', 'Ongoing', 'Completed'], tab, (i) => setState(() => tab = i)),
          const SizedBox(height: 8),
          Expanded(
            child: tab == 2
                ? const Center(child: Text('No completed tests yet'))
                : Lst([for (final q in _quizzes) Tile(title: q.$1, sub: '${q.$2}\n${_questions.length} Questions • 10 Minutes', icon: q.$3, color: q.$4, trailing: Mini('Start', () => go(context, QuizInstructionsScreen(title: q.$1, subject: q.$2))))]),
          ),
        ]),
      );
}

// 42 Quiz Instructions
class QuizInstructionsScreen extends StatelessWidget {
  const QuizInstructionsScreen({super.key, required this.title, required this.subject});
  final String title;
  final String subject;
  @override
  Widget build(BuildContext context) => Pg(
        'Quiz Instructions',
        bottom: PrimaryButton(label: 'Start Quiz', onPressed: () => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => QuizScreen(title: title)))),
        body: Lst([
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
            child: Column(children: [
              Row(children: [const IconThumb(Icons.code, AppColors.tealDark, size: 50), const SizedBox(width: 12), Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)), Text(subject, style: const TextStyle(color: AppColors.muted))])]),
              const SizedBox(height: 14),
              Row(children: [Expanded(child: Stat('${_questions.length}', 'Questions')), const SizedBox(width: 8), const Expanded(child: Stat('10', 'Minutes')), const SizedBox(width: 8), Expanded(child: Stat('${_questions.length * 20}', 'Marks'))]),
            ]),
          ),
          const H('Instructions'),
          for (final t in ['The test is auto-submitted when the time ends.', 'You cannot go back after submitting.', 'Make sure you have a stable internet connection.', 'Each question carries equal marks.'])
            Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('•  '), Expanded(child: Text(t))])),
        ]),
      );
}

// 43 / 44 Quiz Questions + Timer
class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key, required this.title});
  final String title;
  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int i = 0;
  int secs = 10 * 60;
  final ans = List<int?>.filled(_questions.length, null);
  Timer? t;

  @override
  void initState() {
    super.initState();
    t = Timer.periodic(const Duration(seconds: 1), (_) {
      if (secs <= 1) {
        _submit();
      } else {
        setState(() => secs--);
      }
    });
  }

  @override
  void dispose() {
    t?.cancel();
    super.dispose();
  }

  void _submit() {
    t?.cancel();
    var ok = 0, skipped = 0;
    for (var k = 0; k < _questions.length; k++) {
      if (ans[k] == null) {
        skipped++;
      } else if (ans[k] == _questions[k].$3) {
        ok++;
      }
    }
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => TestSubmittedScreen(title: widget.title, correct: ok, skipped: skipped, total: _questions.length)));
  }

  @override
  Widget build(BuildContext context) {
    final q = _questions[i];
    final last = i == _questions.length - 1;
    final mm = (secs ~/ 60).toString().padLeft(2, '0');
    final ss = (secs % 60).toString().padLeft(2, '0');
    return Pg(
      widget.title,
      actions: [Padding(padding: const EdgeInsets.only(right: 16), child: Row(children: [const Icon(Icons.timer_outlined, size: 18, color: AppColors.tealDark), const SizedBox(width: 4), Text('$mm:$ss', style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.tealDark))]))],
      bottom: Row(children: [
        Expanded(child: PrimaryButton(label: 'Previous', outlined: true, onPressed: i == 0 ? null : () => setState(() => i--))),
        const SizedBox(width: 12),
        Expanded(child: PrimaryButton(label: last ? 'Submit' : 'Next', onPressed: last ? _submit : () => setState(() => i++))),
      ]),
      body: Lst([
        Text('Q ${i + 1} of ${_questions.length}', style: const TextStyle(color: AppColors.muted)),
        const SizedBox(height: 8),
        Text(q.$1, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, height: 1.35)),
        const SizedBox(height: 16),
        for (var k = 0; k < q.$2.length; k++)
          GestureDetector(
            onTap: () => setState(() => ans[i] = k),
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: ans[i] == k ? AppColors.tint : Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: ans[i] == k ? AppColors.teal : AppColors.border, width: ans[i] == k ? 1.6 : 1)),
              child: Row(children: [
                CircleAvatar(radius: 12, backgroundColor: ans[i] == k ? AppColors.teal : AppColors.tint, child: Text('ABCD'[k], style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: ans[i] == k ? Colors.white : AppColors.tealDark))),
                const SizedBox(width: 12),
                Expanded(child: Text(q.$2[k])),
              ]),
            ),
          ),
      ]),
    );
  }
}

// 45 Test Submission
class TestSubmittedScreen extends StatelessWidget {
  const TestSubmittedScreen({super.key, required this.title, required this.correct, required this.skipped, required this.total});
  final String title;
  final int correct;
  final int skipped;
  final int total;
  @override
  Widget build(BuildContext context) => Pg(
        'Test Submitted',
        back: false,
        body: Lst([
          const SizedBox(height: 10),
          const Icon(Icons.emoji_events, size: 90, color: kOrange),
          const Center(child: Text('Test Submitted!', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800))),
          const Center(child: Padding(padding: EdgeInsets.all(6), child: Text('Your test has been submitted successfully.', style: TextStyle(color: AppColors.muted)))),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
            child: Column(children: [
              Align(alignment: Alignment.centerLeft, child: Text(title, style: const TextStyle(fontWeight: FontWeight.w700))),
              const SizedBox(height: 12),
              Row(children: [Expanded(child: Stat('$correct / $total', 'Score')), const SizedBox(width: 8), Expanded(child: Stat('${(correct * 100 / total).round()}%', 'Marks'))]),
            ]),
          ),
          const SizedBox(height: 16),
          PrimaryButton(label: 'View Result', onPressed: () => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => ResultScreen(title: title, correct: correct, skipped: skipped, total: total)))),
          const SizedBox(height: 10),
          PrimaryButton(label: 'Back to Tests', outlined: true, onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst)),
        ]),
      );
}

// 46 Result & Analysis
class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key, required this.title, required this.correct, required this.skipped, required this.total});
  final String title;
  final int correct;
  final int skipped;
  final int total;
  @override
  Widget build(BuildContext context) {
    final pct = correct * 100 / total;
    final wrong = total - correct - skipped;
    int clamp(double v) => v.clamp(0, 100).round();
    final rows = [('Concepts', clamp(pct)), ('Syntax', clamp(pct - 5)), ('Logic', clamp(pct + 5)), ('Problem Solving', clamp(pct - 10))];
    return Pg(
      'Test Result',
      bottom: PrimaryButton(label: 'View Question Review', onPressed: () => toast(context, 'Question review coming soon')),
      body: Lst([
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
          child: Column(children: [
            Align(alignment: Alignment.centerLeft, child: Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15))),
            const SizedBox(height: 14),
            Row(children: [Ring(pct, size: 96), const SizedBox(width: 20), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Score', style: TextStyle(color: AppColors.muted)), Text('$correct / $total', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800))]))]),
            const SizedBox(height: 14),
            Row(children: [Expanded(child: Stat('$correct', 'Correct', color: kMintText)), const SizedBox(width: 8), Expanded(child: Stat('$wrong', 'Wrong', color: kRed)), const SizedBox(width: 8), Expanded(child: Stat('$skipped', 'Skipped', color: AppColors.muted))]),
          ]),
        ),
        const H('Performance Analysis'),
        for (final r in rows) Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Row(children: [SizedBox(width: 110, child: Text(r.$1)), Expanded(child: Bar(r.$2 / 100, height: 8)), const SizedBox(width: 8), Text('${r.$2}%')])),
      ]),
    );
  }
}

// 47 Assignments. LIVE: /courses/mine, /teaching/courses/:id/assignments, /student/submissions
final Set<String> submittedAssignments = {};

class AssignmentsScreen extends StatefulWidget {
  const AssignmentsScreen({super.key});
  @override
  State<AssignmentsScreen> createState() => _AssignmentsScreenState();
}

class _AssignmentsScreenState extends State<AssignmentsScreen> {
  List<Map<String, dynamic>>? items;
  final Map<String, Map<String, dynamic>> subs = {};
  String? error;
  int tab = 0;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final mine = await api.get('/courses/mine') as List;
      final out = <Map<String, dynamic>>[];
      for (final e in mine) {
        final cid = e['course']['id'];
        final a = await api.get('/teaching/courses/$cid/assignments') as List;
        for (final x in a) { out.add({...Map<String, dynamic>.from(x as Map), 'courseTitle': e['course']['title']}); }
      }
      final s = await api.get('/student/submissions') as List;
      subs.clear();
      for (final x in s) {
        final m = Map<String, dynamic>.from(x as Map);
        final id = m['assignment']?['id'] as String?;
        if (id != null && !subs.containsKey(id)) subs[id] = m; // newest first
        if (id != null) submittedAssignments.add(id);
      }
      if (mounted) setState(() { items = out; error = null; });
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final all = items ?? [];
    final shown = all.where((a) => tab == 0 || (tab == 1 ? !subs.containsKey(a['id']) : subs.containsKey(a['id']))).toList();
    return Pg(
      'Assignments',
      body: Column(children: [
        PillTabs(const ['All', 'Pending', 'Submitted'], tab, (i) => setState(() => tab = i)),
        const SizedBox(height: 8),
        Expanded(
          child: RefreshIndicator(
            onRefresh: load,
            child: items == null
                ? ListView(children: [Padding(padding: const EdgeInsets.all(40), child: Center(child: error != null ? Text(error!) : const CircularProgressIndicator()))])
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    children: shown.isEmpty
                        ? [const Padding(padding: EdgeInsets.all(40), child: Center(child: Text('No assignments here')))]
                        : [
                            for (final a in shown)
                              Tile(
                                title: '${a['title']}',
                                sub: '${a['courseTitle']}\nDue: ${fmtDay(DateTime.parse(a['dueAt'] as String).toLocal())} • ${a['maxMarks']} Marks',
                                icon: Icons.assignment_outlined,
                                color: kBlue,
                                trailing: subs.containsKey(a['id'])
                                    ? Mini(subs[a['id']]!['marks'] != null ? '${subs[a['id']]!['marks']}/${a['maxMarks']}' : 'View', () => go(context, AssignmentFeedbackScreen(submission: subs[a['id']]!)), outlined: true)
                                    : Mini('Submit', () async {
                                        await Navigator.of(context).push(MaterialPageRoute(builder: (_) => SubmitAssignmentScreen(a: a)));
                                        load();
                                      }),
                              ),
                          ],
                  ),
          ),
        ),
      ]),
    );
  }
}

// 48 Assignment Submission. LIVE: POST /teaching/assignments/:id/submit
class SubmitAssignmentScreen extends StatefulWidget {
  const SubmitAssignmentScreen({super.key, required this.a});
  final Map<String, dynamic> a;
  @override
  State<SubmitAssignmentScreen> createState() => _SubmitAssignmentScreenState();
}

class _SubmitAssignmentScreenState extends State<SubmitAssignmentScreen> {
  final link = TextEditingController();
  final notes = TextEditingController();
  bool busy = false;

  Future<void> _submit() async {
    final body = <String, dynamic>{if (link.text.trim().isNotEmpty) 'linkUrl': link.text.trim(), if (notes.text.trim().isNotEmpty) 'text': notes.text.trim()};
    if (body.isEmpty) {
      toast(context, 'Add a link or some notes first');
      return;
    }
    setState(() => busy = true);
    try {
      await api.post('/teaching/assignments/${widget.a['id']}/submit', body);
      submittedAssignments.add(widget.a['id'] as String);
      if (!mounted) return;
      toast(context, 'Submitted. Your mentor has been notified.');
      Navigator.pop(context);
    } catch (e) {
      if (mounted) toast(context, e.toString());
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Pg(
        'Submit Assignment',
        bottom: PrimaryButton(label: 'Submit Assignment', loading: busy, onPressed: _submit),
        body: Lst([
          Tile(title: '${widget.a['title']}', sub: '${widget.a['courseTitle']}\n${widget.a['maxMarks']} Marks', icon: Icons.description_outlined, color: kBlue),
          const H('Submission'),
          GestureDetector(
            onTap: () => toast(context, 'File upload coming soon. Use a link for now.'), // TODO(prd): file_picker + storage
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.teal)),
              child: const Column(children: [Icon(Icons.upload_file, color: AppColors.teal, size: 32), SizedBox(height: 6), Text('Upload your file'), Text('PDF, DOC, DOCX, ZIP (Max 10MB)', style: TextStyle(fontSize: 11, color: AppColors.muted))]),
            ),
          ),
          const H('Link (GitHub / deployment)'),
          Field(link, 'https://github.com/you/project', type: TextInputType.url),
          const H('Notes (Optional)'),
          Field(notes, 'Add any notes for your mentor.', lines: 3),
        ]),
      );
}

// 49 Assignment Feedback. LIVE: the mentor's marks and feedback
class AssignmentFeedbackScreen extends StatelessWidget {
  const AssignmentFeedbackScreen({super.key, required this.submission});
  final Map<String, dynamic> submission;
  @override
  Widget build(BuildContext context) {
    final s = submission;
    final max = (s['assignment']?['maxMarks'] as int?) ?? 100;
    final marks = s['marks'] as int?;
    final st = '${s['status']}';
    final graded = marks != null && st != 'SUBMITTED' && st != 'UNDER_REVIEW';
    final label = st == 'APPROVED' ? 'Approved' : (st == 'REVISION_REQUIRED' ? 'Revision requested' : (st == 'REJECTED' ? 'Not accepted' : 'Waiting for your mentor'));
    return Pg(
      'Assignment Feedback',
      body: Lst([
        Tile(title: '${s['assignment']?['title'] ?? 'Assignment'}', sub: 'Submitted ${fmtDay(DateTime.parse(s['createdAt'] as String).toLocal())}', icon: Icons.assignment_turned_in_outlined, color: kBlue),
        const H('Status'),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [Icon(graded ? Icons.check_circle : Icons.hourglass_bottom, color: graded ? kMintText : kOrange), const SizedBox(width: 6), Text(label, style: TextStyle(color: graded ? kMintText : AppColors.navy, fontWeight: FontWeight.w800))]),
            if ((s['feedback'] as String?)?.isNotEmpty ?? false) ...[const SizedBox(height: 8), Text('${s['feedback']}')],
          ]),
        ),
        if (graded) ...[
          const H('Marks'),
          Row(children: [const Spacer(), Text('$marks / $max', style: const TextStyle(fontWeight: FontWeight.w800))]),
          Bar(max == 0 ? 0 : marks / max, height: 8),
        ],
      ]),
    );
  }
}
// 50 Practice & Doubt Solving (doubts are kept in memory). TODO(prd): doubts API
class PracticeDoubtScreen extends StatefulWidget {
  const PracticeDoubtScreen({super.key});
  @override
  State<PracticeDoubtScreen> createState() => _PracticeDoubtScreenState();
}

class _PracticeDoubtScreenState extends State<PracticeDoubtScreen> {
  int tab = 0;
  final q = TextEditingController();
  final doubts = <String>[];

  Widget _card(IconData i, Color c, String t, String s, String btn, VoidCallback f) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [IconThumb(i, c), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(t, style: const TextStyle(fontWeight: FontWeight.w800)), Text(s, style: const TextStyle(fontSize: 12, color: AppColors.muted))]))]),
          const SizedBox(height: 10),
          PrimaryButton(label: btn, onPressed: f),
        ]),
      );

  @override
  Widget build(BuildContext context) => Pg(
        'Practice & Doubt Solving',
        body: Column(children: [
          PillTabs(const ['Practice', 'Doubts'], tab, (i) => setState(() => tab = i)),
          const SizedBox(height: 8),
          Expanded(
            child: tab == 0
                ? Lst([
                    _card(Icons.code, kBlue, 'Coding Practice', 'Solve coding questions and improve your skills.', 'Start Now', () => go(context, const CodingChallengesScreen())),
                    _card(Icons.quiz_outlined, AppColors.tealDark, 'MCQ Practice', 'Attempt multiple choice questions.', 'Start Now', () => go(context, const TestsScreen())),
                    _card(Icons.help_outline, kPurple, 'Doubt Solving', 'Ask doubts and get answers from mentors.', 'Ask Now', () => setState(() => tab = 1)),
                  ])
                : Lst([
                    Field(q, 'Type your doubt...', lines: 3),
                    PrimaryButton(label: 'Ask Doubt', onPressed: () { if (q.text.trim().isEmpty) return; setState(() { doubts.insert(0, q.text.trim()); q.clear(); }); toast(context, 'Doubt posted'); }),
                    const H('Your doubts'),
                    if (doubts.isEmpty) const Text('No doubts yet', style: TextStyle(color: AppColors.muted)),
                    for (final d in doubts) Tile(title: d, sub: 'Waiting for a mentor', icon: Icons.help_outline, color: kPurple),
                  ]),
          ),
        ]),
      );
}
