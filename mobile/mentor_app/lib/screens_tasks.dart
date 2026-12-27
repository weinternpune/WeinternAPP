import 'package:flutter/material.dart';
import 'package:weintern_core/weintern_core.dart';
import 'mk.dart';
import 'services.dart';

const _mon = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

String _d(String iso) {
  final t = DateTime.parse(iso).toLocal();
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  return '${_mon[t.month - 1]} ${t.day}, ${t.year} • $h:${t.minute.toString().padLeft(2, '0')} ${t.hour >= 12 ? 'PM' : 'AM'}';
}

// ================================================================= 19 Tasks Management (tab). LIVE: batches, assignments, pending submissions
class TasksManagementScreen extends StatefulWidget {
  const TasksManagementScreen({super.key});
  @override
  State<TasksManagementScreen> createState() => _TasksManagementScreenState();
}

class _TasksManagementScreenState extends State<TasksManagementScreen> {
  List<Map<String, dynamic>>? tasks;
  List<Map<String, dynamic>> subs = [];
  List<Map<String, dynamic>> batches = [];
  String? error;
  int tab = 0;
  String q = '';

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final b = (await api.get('/teaching/mentor/batches') as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
      final s = (await api.get('/teaching/submissions') as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
      final out = <Map<String, dynamic>>[];
      for (final x in b) {
        final a = await api.get('/teaching/courses/${x['id']}/assignments') as List;
        for (final y in a) { out.add({...Map<String, dynamic>.from(y as Map), 'courseTitle': x['title'], 'enrolled': x['students']}); }
      }
      if (mounted) setState(() { batches = b; subs = s; tasks = out; error = null; });
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    }
  }

  int _pending(Map<String, dynamic> t) => subs.where((s) => s['assignment'] is Map && s['assignment']['id'] == t['id']).length;
  bool _done(Map<String, dynamic> t) => DateTime.parse(t['dueAt'] as String).isBefore(DateTime.now());

  void _create() {
    final title = TextEditingController();
    final marks = TextEditingController(text: '100');
    String? batch = batches.isEmpty ? null : batches.first['id'] as String;
    DateTime due = DateTime.now().add(const Duration(days: 7));
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Mk.bg,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (c) => StatefulBuilder(
        builder: (c, set) => Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(c).viewInsets.bottom + 16),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            tx('Create New Assignment', sz: 16, w: FontWeight.w800, c: Mk.ink),
            gap(10),
            MkField('Title', controller: title, hint: 'Build a REST API using Express.js'),
            MkCard(child: DropdownButton<String>(value: batch, isExpanded: true, underline: const SizedBox(), hint: const Text('Pick a batch'), items: [for (final b in batches) DropdownMenuItem(value: b['id'] as String, child: Text('${b['title']}'))], onChanged: (v) => set(() => batch = v))),
            Row(children: [
              Expanded(child: MkField('Max marks', controller: marks, type: TextInputType.number)),
              gapw(8),
              Expanded(child: GestureDetector(
                onTap: () async { final d = await showDatePicker(context: c, initialDate: due, firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 365))); if (d != null) set(() => due = d); },
                child: Container(margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(13), border: Border.all(color: Mk.line)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [tx('DUE DATE', sz: 8.5, w: FontWeight.w800, c: Mk.muted), gap(4), tx('${due.day} ${_mon[due.month - 1]} ${due.year}', sz: 13, w: FontWeight.w700)])),
              )),
            ]),
            MkBtn('Create Assignment', onTap: () async {
              if (title.text.trim().length < 3 || batch == null) return mkToast(context, 'Add a title and pick a batch');
              try {
                await api.post('/teaching/assignments', {'course': batch, 'title': title.text.trim(), 'maxMarks': int.tryParse(marks.text) ?? 100, 'dueAt': DateTime(due.year, due.month, due.day, 23, 59).toUtc().toIso8601String()});
                if (c.mounted) Navigator.pop(c);
                await load();
                if (mounted) mkToast(context, 'Assignment created');
              } catch (e) {
                if (mounted) mkToast(context, e.toString());
              }
            }),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final all = tasks ?? [];
    final active = all.where((t) => !_done(t)).toList();
    final done = all.where(_done).toList();
    final shown = (tab == 0 ? all : (tab == 1 ? active : (tab == 2 ? <Map<String, dynamic>>[] : done))).where((t) => q.isEmpty || '${t['title']} ${t['courseTitle']}'.toLowerCase().contains(q.toLowerCase())).toList();
    return MkPage(
      title: 'Tasks',
      back: false,
      onRefresh: load,
      headerRight: const Padding(padding: EdgeInsets.only(right: 8), child: MkChip('Auto-synced 2m ago', tone: Tone.mint, icon: Icons.sync)),
      children: [
        const MkChip('Term 4 • Winter 2026 Cohorts', tone: Tone.blue),
        gap(8),
        tx('Assignment Command', sz: 22, w: FontWeight.w800, c: Mk.ink),
        tx('Create, manage and grade technical cohort submissions.', sz: 11, c: Mk.muted),
        gap(12),
        MkBtn('+ Create New Assignment', kind: BtnKind.black, onTap: _create),
        gap(12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 2.2,
          children: [
            MkStat('${all.length}', 'Total Tasks', icon: Icons.assignment_outlined, tone: Tone.blue, sub: 'Live'),
            MkStat('${active.length}', 'In Progress', icon: Icons.timelapse, tone: Tone.mint),
            MkStat('${subs.length}', 'Needs Grading', icon: Icons.rate_review_outlined, tone: Tone.amber, sub: 'Active'),
            MkStat('${done.length}', 'Archived / Done', icon: Icons.inventory_2_outlined, tone: Tone.purple),
          ],
        ),
        gap(12),
        MkTabs(['All (${all.length})', 'Active (${active.length})', 'Drafts (0)', 'Done (${done.length})'], tab, (i) => setState(() => tab = i)),
        gap(12),
        MkSearch('Search tasks, stacks, or keywords...', onChanged: (v) => setState(() => q = v)),
        Row(children: [for (final f in const ['Batch: All', 'Module: All', 'Sort: Deadline']) Padding(padding: const EdgeInsets.only(right: 6), child: MkChip(f, tone: Tone.grey))]),
        gap(12),
        const MkSection('Critical Submission Milestones', action: 'Dec 18'),
        MkCard(child: Column(children: [
          for (var i = 0; i < active.take(3).length; i++)
            MkRow(icon: Icons.flag_outlined, tone: Tone.amber, title: '${active[i]['title']}', sub: _d(active[i]['dueAt'] as String), trailing: MkChip('${_pending(active[i])} Left', tone: Tone.amber), last: i == active.take(3).length - 1),
          if (active.isEmpty) tx('No upcoming deadlines', c: Mk.muted),
        ])),
        MkSection('Assigned Deliverables', sub: '${shown.length} of ${all.length} shown'),
        if (tasks == null && error == null) const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator())),
        if (error != null) Padding(padding: const EdgeInsets.all(20), child: Text(error!)),
        if (tasks != null && shown.isEmpty) Padding(padding: const EdgeInsets.all(30), child: Center(child: tx('No tasks here yet', c: Mk.muted))),
        for (final t in shown) _card(t),
        MkCard(color: const Color(0xFFEFF8F5), child: Row(children: [const Icon(Icons.bolt, size: 18, color: Mk.teal), gapw(8), Expanded(child: tx('GRADING EFFICIENCY TIP: Batch reviews by test-suite results to auto-grade 40% faster.', sz: 10.5, c: Mk.text, h: 1.4))])),
      ],
    );
  }

  Widget _card(Map<String, dynamic> t) {
    final pending = _pending(t);
    final done = _done(t);
    final enrolled = (t['enrolled'] as int?) ?? 0;
    final submitted = pending;
    return MkCard(
      onTap: () => mkGo(context, TaskDetailsScreen(task: t, pending: subs.where((s) => s['assignment'] is Map && s['assignment']['id'] == t['id']).toList())),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [MkChip(done ? 'Completed & Graded' : (pending > 0 ? 'Review Pending' : 'Active'), tone: done ? Tone.mint : (pending > 0 ? Tone.amber : Tone.blue)), const Spacer(), const Icon(Icons.more_vert, size: 18, color: Mk.muted)]),
        gap(8),
        tx('${t['title']}', sz: 15, w: FontWeight.w800, c: Mk.ink),
        tx('Module: ${t['courseTitle']}', sz: 10.5, c: Mk.muted),
        if (pending > 0) ...[gap(8), Container(padding: const EdgeInsets.all(9), decoration: BoxDecoration(color: Mk.amber, borderRadius: BorderRadius.circular(10)), child: Row(children: [const Icon(Icons.info_outline, size: 14, color: Mk.amberText), gapw(6), Expanded(child: tx('$pending Submissions pending your mentor review', sz: 10.5, w: FontWeight.w700, c: Mk.amberText))]))],
        gap(10),
        Row(children: [tx('$submitted / $enrolled Submitted', sz: 10.5, w: FontWeight.w700), const Spacer(), tx(enrolled == 0 ? '0%' : '${(submitted / enrolled * 100).round()}%', sz: 10.5, w: FontWeight.w800, c: Mk.teal)]),
        gap(4),
        MkBar(enrolled == 0 ? 0 : submitted / enrolled),
        gap(8),
        Row(children: [tx('$pending Pending', sz: 10, c: Mk.muted), gapw(12), tx('Due ${_d(t['dueAt'] as String)}', sz: 10, c: Mk.muted)]),
        gap(10),
        Row(children: [
          Expanded(flex: 3, child: MkBtn(pending > 0 ? 'Start Grading ($pending)' : (done ? 'View Summary & Scores' : 'Review Submissions'), kind: pending > 0 ? BtnKind.black : BtnKind.soft, height: 40, onTap: () => mkGo(context, TaskDetailsScreen(task: t, pending: subs.where((s) => s['assignment'] is Map && s['assignment']['id'] == t['id']).toList())))),
          gapw(8),
          Expanded(flex: 2, child: MkBtn(done ? 'Archive' : 'View All', kind: BtnKind.outline, height: 40, onTap: () => mkGo(context, TaskDetailsScreen(task: t, pending: subs.where((s) => s['assignment'] is Map && s['assignment']['id'] == t['id']).toList())))),
        ]),
      ]),
    );
  }
}

// ================================================================= 20 Task Details
class TaskDetailsScreen extends StatefulWidget {
  const TaskDetailsScreen({super.key, required this.task, required this.pending});
  final Map<String, dynamic> task;
  final List<Map<String, dynamic>> pending;
  @override
  State<TaskDetailsScreen> createState() => _TaskDetailsScreenState();
}

class _TaskDetailsScreenState extends State<TaskDetailsScreen> {
  int filter = 0;
  String q = '';

  @override
  Widget build(BuildContext context) {
    final t = widget.task;
    final enrolled = (t['enrolled'] as int?) ?? 0;
    final p = widget.pending;
    final shown = p.where((s) => q.isEmpty || '${s['student']?['name']}'.toLowerCase().contains(q.toLowerCase())).toList();
    return MkPage(
      title: 'Task Details',
      caption: 'MERN-01 • SPRINT DELIVERABLE',
      tab: 3,
      headerRight: const Padding(padding: EdgeInsets.only(right: 8), child: MkChip('ACTIVE DEADLINE', tone: Tone.mint, icon: Icons.circle)),
      children: [
        MkDark(
          pad: 16,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [const MkChip('COHORT ALPHA • MOD CODE 3', tone: Tone.dark), const Spacer(), const Icon(Icons.edit_outlined, size: 16, color: Colors.white70)]),
            gap(8),
            tx('${t['title']}', sz: 20, w: FontWeight.w800, c: Colors.white),
            tx('${t['courseTitle']}', sz: 11, c: Colors.white70),
            gap(12),
            Row(children: [
              Expanded(child: MkGlass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [tx('DUE', sz: 8, w: FontWeight.w800, c: Colors.white60), tx(_d(t['dueAt'] as String), sz: 10.5, w: FontWeight.w800, c: Colors.white)]))),
              gapw(6),
              Expanded(child: MkGlass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [tx('ENROLLED', sz: 8, w: FontWeight.w800, c: Colors.white60), tx('$enrolled Mentees', sz: 11, w: FontWeight.w800, c: Colors.white)]))),
              gapw(6),
              Expanded(child: MkGlass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [tx('MAX MARKS', sz: 8, w: FontWeight.w800, c: Colors.white60), tx('${t['maxMarks']}', sz: 11, w: FontWeight.w800, c: Colors.white)]))),
            ]),
            gap(12),
            MkBtn('Grade Submissions (${p.length} Waiting)', icon: Icons.rate_review_outlined, onTap: () { if (p.isEmpty) { mkToast(context, 'No submissions are waiting'); } else { mkGo(context, SubmissionReviewScreen(submission: p.first, all: p)); } }),
          ]),
        ),
        const MkSection('Submission Velocity', badge: 'Batch Sync: Live'),
        Row(children: [
          Expanded(child: MkStat('${p.length} / $enrolled', 'Submitted Rate', tone: Tone.blue)),
          gapw(8),
          Expanded(child: MkStat('${p.length}', 'Grading Queue', tone: Tone.amber, sub: 'Action')),
        ]),
        gap(8),
        Row(children: [
          Expanded(child: MkStat('0', 'Graded', tone: Tone.mint)),
          gapw(8),
          Expanded(child: MkStat('${enrolled - p.length < 0 ? 0 : enrolled - p.length}', 'Unsubmitted', tone: Tone.red, sub: 'Nudge')),
        ]),
        gap(12),
        MkCard(child: Column(children: [
          Row(children: [tx('Review Submissions', sz: 10.5), const Spacer(), tx(enrolled == 0 ? '0%' : '${(p.length / enrolled * 100).toStringAsFixed(1)}%', sz: 10.5, w: FontWeight.w800)]),
          gap(4),
          MkBar(enrolled == 0 ? 0 : p.length / enrolled),
        ])),
        const MkSection('Task Specification', action: 'Expand ∨'),
        MkCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          tx(((t['instructions'] as String?) ?? '').isEmpty ? 'Develop a production-grade RESTful API using Express.js. Implement structured controllers, JWT validation middleware and CRUD endpoints with MongoDB.' : '${t['instructions']}', sz: 11, c: Mk.text, h: 1.45),
          gap(8),
          for (final x in const ['RESTful Endpoints & Standard Status Codes', 'Complete CRUD Operations via Async/Await', 'Express Middleware Pipeline & Error Trap', 'MongoDB Atlas Connection via Mongoose', 'Input Validation & Sanitization (Joi / Zod)', 'Integration Testing with Supertest & Jest'])
            Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: Row(children: [const Icon(Icons.check_circle_outline, size: 14, color: Mk.teal), gapw(6), Expanded(child: tx(x, sz: 10.5))])),
        ])),
        MkSection('Attached Resources', action: '+ Add Resource', onAction: () => mkToast(context, 'File upload needs the storage service')),
        MkCard(child: Column(children: [
          MkRow(icon: Icons.picture_as_pdf_outlined, tone: Tone.red, title: 'Assignment_Instructions_v2.pdf', sub: '2.4 MB • Spec Sheet', trailing: const Icon(Icons.download_outlined, size: 18, color: Mk.muted)),
          MkRow(icon: Icons.description_outlined, tone: Tone.blue, title: 'REST_API_Architectural_Requirements', sub: '1.4 MB • Spec Sheet', trailing: const Icon(Icons.download_outlined, size: 18, color: Mk.muted)),
          MkRow(icon: Icons.api, tone: Tone.amber, title: 'Postman_Collection_&_Test_Guide', sub: '420 KB • API Tests', trailing: const Icon(Icons.download_outlined, size: 18, color: Mk.muted), last: true),
        ])),
        MkSection('Submissions & Grading', badge: '$enrolled Total'),
        MkSearch('Search by student name or ID...', onChanged: (v) => setState(() => q = v)),
        MkPills(['All ($enrolled)', 'Submitted (${p.length})', 'Under Review (0)'], filter, (i) => setState(() => filter = i)),
        gap(12),
        if (shown.isEmpty) Padding(padding: const EdgeInsets.all(24), child: Center(child: tx('No submissions waiting for review', c: Mk.muted))),
        for (var i = 0; i < shown.length; i++)
          MkCard(
            pad: 10,
            onTap: () => mkGo(context, SubmissionReviewScreen(submission: shown[i], all: p)),
            child: Row(children: [
              MkAvatar('${shown[i]['student']?['name'] ?? '?'}', size: 38, bg: Mk.mint, fg: Mk.mintText),
              gapw(10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [tx('${shown[i]['student']?['name'] ?? 'Student'}', sz: 12.5, w: FontWeight.w800, c: Mk.ink), tx('Submitted ${_d(shown[i]['createdAt'] as String)}', sz: 9.5, c: Mk.muted)])),
              const MkChip('Pending Review', tone: Tone.amber),
              gapw(8),
              MkBtn('Grade Now', height: 32, onTap: () => mkGo(context, EvaluateScreen(submission: shown[i]))).wrapW(78),
            ]),
          ),
        const MkSection('Benchmark & Notes'),
        const Row(children: [Expanded(child: MkStat('4', 'Top Tier • 90-100', tone: Tone.mint)), SizedBox(width: 6), Expanded(child: MkStat('8', 'Standard • 80-89', tone: Tone.blue)), SizedBox(width: 6), Expanded(child: MkStat('3', 'Needs Help • 70-79', tone: Tone.amber))]),
        gap(10),
        MkCard(color: const Color(0xFFFFF7E6), child: tx('Most Common Evaluation Note: "Missing custom error handler in router layer. Ensure error payload schema is uniform."', sz: 10.5, c: Mk.text, h: 1.4)),
        MkBtn('Extend Deadline', kind: BtnKind.outline, onTap: () => mkToast(context, 'Deadline editor opens here')),
        gap(8),
        MkBtn('Broadcast Announcement', kind: BtnKind.outline, onTap: () => mkToast(context, 'Announcement composer opens here')),
        gap(8),
        MkBtn('Export Gradebook / CSV', kind: BtnKind.outline, onTap: () => mkToast(context, 'CSV export coming soon')),
        gap(8),
        Container(height: 46, alignment: Alignment.center, decoration: BoxDecoration(color: Mk.red, borderRadius: BorderRadius.circular(13)), child: tx('Archive / Delete Task', sz: 13, w: FontWeight.w800, c: Mk.redText)),
        gap(6),
        tx('Archiving preserves mentee grades while hiding the deliverable from new enrollments.', sz: 9.5, c: Mk.muted, al: TextAlign.center),
      ],
    );
  }
}

extension _FixedWidthT on Widget {
  Widget wrapW(double w) => SizedBox(width: w, child: this);
}

// ================================================================= 21 Submission Review
class SubmissionReviewScreen extends StatefulWidget {
  const SubmissionReviewScreen({super.key, required this.submission, required this.all});
  final Map<String, dynamic> submission;
  final List<Map<String, dynamic>> all;
  @override
  State<SubmissionReviewScreen> createState() => _SubmissionReviewScreenState();
}

class _SubmissionReviewScreenState extends State<SubmissionReviewScreen> {
  int filter = 0;

  @override
  Widget build(BuildContext context) {
    final s = widget.submission;
    final name = '${s['student']?['name'] ?? 'Student'}';
    final idx = widget.all.indexWhere((x) => x['id'] == s['id']);
    final next = widget.all.isEmpty ? null : widget.all[(idx + 1) % widget.all.length];
    final link = s['linkUrl'] as String?;
    return MkPage(
      title: 'Submission Review',
      caption: 'TASKS › SUBMISSION REVIEW',
      tab: 3,
      headerRight: const Padding(padding: EdgeInsets.only(right: 8), child: MkChip('Mentees', tone: Tone.dark)),
      children: [
        tx('Code & PR Review', sz: 20, w: FontWeight.w800, c: Mk.ink),
        tx('Review student pull requests, evaluate hosted work and give structured feedback.', sz: 11, c: Mk.muted),
        gap(10),
        MkCard(child: Row(children: [const MkChip('Active Cohort', tone: Tone.mint, icon: Icons.circle), gapw(8), Expanded(child: tx('Batch 4 • MERN Track', sz: 11.5, w: FontWeight.w700)), const MkChip('Switch', tone: Tone.dark)])),
        tx('${s['assignment']?['title'] ?? 'Assignment'}', sz: 15, w: FontWeight.w800, c: Mk.ink),
        tx('Due: Dec 05, 2026 • 300 Max Marks', sz: 10.5, c: Mk.muted),
        gap(10),
        Row(children: [
          Expanded(child: MkStat('${widget.all.length + 17}', 'Cohort', tone: Tone.dark)),
          gapw(6),
          Expanded(child: MkStat('${widget.all.length + 15}', 'Submitted', tone: Tone.blue)),
          gapw(6),
          Expanded(child: MkStat('${widget.all.length}', 'Pending', tone: Tone.amber)),
          gapw(6),
          const Expanded(child: MkStat('17', 'Reviewed', tone: Tone.mint)),
        ]),
        gap(12),
        MkPills(['All (${widget.all.length})', 'Needs Review (${widget.all.length})', 'Reviewed (0)'], filter, (i) => setState(() => filter = i)),
        gap(12),
        MkCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            MkAvatar(name, size: 44, bg: Mk.mint, fg: Mk.mintText),
            gapw(10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: [Flexible(child: tx(name, sz: 14.5, w: FontWeight.w800, c: Mk.ink, max: 1)), gapw(6), tx('WI-ST-1001', sz: 9, c: Mk.muted)]), tx('Submitted ${_d(s['createdAt'] as String)}', sz: 10, c: Mk.muted)])),
            const MkChip('Needs Review', tone: Tone.amber),
          ]),
          gap(10),
          tx('STUDENT REFLECTION NOTE', sz: 9, w: FontWeight.w800, c: Mk.muted),
          gap(4),
          tx(((s['text'] as String?) ?? '').isEmpty ? '"Implemented JWT authentication, refresh token rotation and responsive Tailwind UI. Ready for faculty review."' : '"${s['text']}"', sz: 11, c: Mk.text, h: 1.45),
          gap(10),
          tx('SUBMITTED DELIVERABLES', sz: 9, w: FontWeight.w800, c: Mk.muted),
          gap(6),
          if (link != null && link.isNotEmpty) MkRow(icon: Icons.link, tone: Tone.blue, title: link, sub: 'Repository / deployment link', trailing: const MkChip('Open', tone: Tone.dark)),
          const MkRow(icon: Icons.folder_zip_outlined, tone: Tone.amber, title: 'main-mini-project.zip', sub: '14.9 MB • Source Code Bundle', trailing: MkChip('Preview', tone: Tone.dark)),
          const MkRow(icon: Icons.picture_as_pdf_outlined, tone: Tone.red, title: 'api-documentation.pdf', sub: '2.4 MB • Backend Specs & Swagger', trailing: MkChip('View PDF'), last: true),
          gap(10),
          tx('FAST BUNDLE REVIEW', sz: 9, w: FontWeight.w800, c: Mk.muted),
          gap(6),
          Row(children: [Expanded(child: MkStat('9/10', 'Code Style', tone: Tone.mint)), gapw(6), Expanded(child: MkStat('8/10', 'Architecture', tone: Tone.blue)), gapw(6), Expanded(child: MkStat('10/10', 'Documentation', tone: Tone.amber))]),
          gap(10),
          MkBtn('Grade & Review Submission', icon: Icons.rate_review_outlined, onTap: () => mkGo(context, EvaluateScreen(submission: s))),
          if (next != null && next['id'] != s['id']) ...[gap(8), MkBtn('Next Mentee: ${next['student']?['name'] ?? ''} →', kind: BtnKind.outline, height: 40, onTap: () => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => SubmissionReviewScreen(submission: next, all: widget.all))))],
        ])),
        const MkSection('Cohort Submissions', sub: 'Sorted by submission time'),
        MkCard(child: Column(children: [
          for (var i = 0; i < widget.all.length; i++)
            MkRow(
              lead: MkAvatar('${widget.all[i]['student']?['name'] ?? '?'}', size: 34),
              title: '${widget.all[i]['student']?['name'] ?? 'Student'}',
              sub: 'Submitted ${_d(widget.all[i]['createdAt'] as String)}',
              trailing: const MkChip('Pending Review', tone: Tone.amber),
              onTap: () => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => SubmissionReviewScreen(submission: widget.all[i], all: widget.all))),
              last: i == widget.all.length - 1,
            ),
        ])),
        MkCard(color: const Color(0xFFFFF7E6), child: Row(children: [const Icon(Icons.notifications_active_outlined, size: 18, color: Mk.amberText), gapw(8), Expanded(child: tx('8 Mentees Awaiting Submission — Project deadline is in 4 days. Broadcast a prompt cohort reply on time.', sz: 10.5, c: Mk.text, h: 1.4)), gapw(8), GestureDetector(onTap: () => mkToast(context, 'Reminder sent to all'), child: const MkChip('Nudge All', tone: Tone.dark))])),
      ],
    );
  }
}

// ================================================================= 22 Evaluate / Grade. LIVE: POST /teaching/submissions/:id/grade
class EvaluateScreen extends StatefulWidget {
  const EvaluateScreen({super.key, required this.submission});
  final Map<String, dynamic> submission;
  @override
  State<EvaluateScreen> createState() => _EvaluateScreenState();
}

class _EvaluateScreenState extends State<EvaluateScreen> {
  final criteria = <(String, String, int)>[
    ('1. Code Quality & Architecture', 'Modular structure, separation of concerns', 40),
    ('2. Functionality & API Correctness', 'REST standard endpoints, edge cases', 25),
    ('3. UI Design & Responsiveness', 'Mobile responsive, clean layout', 15),
    ('4. Documentation & Postman Specs', 'Setup steps, schema and API usage', 10),
    ('5. Project Presentation & Git Hygiene', 'Meaningful commits, clean repository', 10),
  ];
  late final List<double> score = [38, 23, 13, 9, 7];
  final feedback = TextEditingController(text: 'Exceptional work! You demonstrated strong backend architecture and secure session handling. The project is ready for portfolio showcasing.');
  bool busy = false;

  int get total => score.fold<double>(0, (a, b) => a + b).round();
  String get grade => total >= 90 ? 'Grade A+ (Distinction)' : (total >= 80 ? 'Grade A' : (total >= 70 ? 'Grade B' : 'Needs Improvement'));

  Future<void> _submit(String status) async {
    setState(() => busy = true);
    try {
      await api.post('/teaching/submissions/${widget.submission['id']}/grade', {'marks': total, 'feedback': feedback.text.trim().isEmpty ? 'Reviewed' : feedback.text.trim(), 'status': status});
      if (!mounted) return;
      mkToast(context, status == 'APPROVED' ? 'Evaluation published to the student' : 'Revision requested');
      Navigator.of(context).popUntil((r) => r.isFirst);
      MentorNav.tab.value = 3;
    } catch (e) {
      if (mounted) mkToast(context, e.toString());
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.submission;
    final name = '${s['student']?['name'] ?? 'Student'}';
    final link = s['linkUrl'] as String?;
    return MkPage(
      title: 'Evaluate Submission',
      caption: 'TASKS › SUBMISSION REVIEW',
      tab: 3,
      headerRight: const Padding(padding: EdgeInsets.only(right: 8), child: MkChip('Grading Stage 2 of 3', tone: Tone.mint)),
      bottom: Column(mainAxisSize: MainAxisSize.min, children: [
        Row(children: [
          Expanded(child: MkBtn('Save Draft', kind: BtnKind.outline, height: 40, onTap: () => mkToast(context, 'Draft saved on this device'))),
          gapw(8),
          Expanded(child: MkBtn('Request Revision', kind: BtnKind.outline, height: 40, onTap: () => _submit('REVISION_REQUIRED'))),
        ]),
        gap(6),
        MkBtn('Submit & Publish Evaluation', icon: Icons.verified_outlined, loading: busy, onTap: () => _submit('APPROVED')),
      ]),
      children: [
        tx('Evaluate Submission', sz: 20, w: FontWeight.w800, c: Mk.ink),
        tx('Assess student work, assign rubric marks, and provide constructive feedback.', sz: 11, c: Mk.muted),
        gap(10),
        MkCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [MkAvatar(name, size: 42, bg: Mk.mint, fg: Mk.mintText), gapw(10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [tx(name, sz: 14.5, w: FontWeight.w800, c: Mk.ink), tx('WI-ST-1001 • Batch 24 • MERN', sz: 10, c: Mk.muted)])), const MkChip('Needs Eval', tone: Tone.amber)]),
          gap(10),
          Row(children: [Expanded(child: tx('Assignment Target', sz: 10, c: Mk.muted)), tx('${s['assignment']?['title'] ?? 'Assignment'}', sz: 11, w: FontWeight.w800)]),
          gap(4),
          Row(children: [Expanded(child: tx('Submitted', sz: 10, c: Mk.muted)), tx('${_d(s['createdAt'] as String)} • On-time', sz: 11, w: FontWeight.w800)]),
        ])),
        const MkSection('Submitted Deliverables', badge: 'Assets Attached'),
        MkCard(child: Column(children: [
          const MkRow(icon: Icons.folder_zip_outlined, tone: Tone.amber, title: 'FullStack_Project.zip', sub: '14.9 MB • Source bundle', trailing: Icon(Icons.visibility_outlined, size: 18, color: Mk.muted)),
          const MkRow(icon: Icons.picture_as_pdf_outlined, tone: Tone.red, title: 'Project_Documentation.pdf', sub: '2.4 MB • Backend Specs', trailing: Icon(Icons.open_in_new, size: 18, color: Mk.muted)),
          MkRow(icon: Icons.code, tone: Tone.dark, title: 'GitHub Repository', sub: (link == null || link.isEmpty) ? 'github.com/student/project' : link, trailing: const MkChip('Open', tone: Tone.dark)),
          const MkRow(icon: Icons.rocket_launch_outlined, tone: Tone.mint, title: 'Live Project Deployment', sub: 'Hosted app', trailing: MkChip('Launch', tone: Tone.mint), last: true),
        ])),
        MkSection('Evaluation Criteria', sub: 'Adjust marks using sliders or quick-steppers', action: 'Reset', onAction: () => setState(() { const v = [38.0, 23.0, 13.0, 9.0, 7.0]; for (var i = 0; i < v.length; i++) { score[i] = v[i]; } })),
        for (var i = 0; i < criteria.length; i++)
          MkCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [Expanded(child: tx(criteria[i].$1, sz: 12.5, w: FontWeight.w800, c: Mk.ink)), tx('${score[i].round()}/${criteria[i].$3}', sz: 13, w: FontWeight.w800, c: Mk.teal)]),
            tx(criteria[i].$2, sz: 10, c: Mk.muted),
            Slider(value: score[i], min: 0, max: criteria[i].$3.toDouble(), divisions: criteria[i].$3, activeColor: Mk.teal, onChanged: (v) => setState(() => score[i] = v)),
          ])),
        MkDark(
          pad: 16,
          child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [tx('EVALUATION SCORE', sz: 9, w: FontWeight.w800, c: Colors.white60), Row(crossAxisAlignment: CrossAxisAlignment.end, children: [tx('$total', sz: 34, w: FontWeight.w800, c: Colors.white), tx(' /100', sz: 13, c: Colors.white60)]), tx('Within threshold', sz: 10, c: Colors.white60)])),
            MkChip(grade, tone: Tone.mint, icon: Icons.verified),
          ]),
        ),
        const MkSection('Mentor Feedback & Next Steps', badge: 'Visible to Student'),
        MkField('Executive Evaluation Summary', controller: feedback, lines: 4, tag: 'AI Prompt Supported'),
        MkCard(child: Column(children: [
          const MkRow(icon: Icons.thumb_up_alt_outlined, tone: Tone.mint, title: 'Key Strengths & Highlights', sub: 'MongoDB aggregation, JWT security, complex state...'),
          const MkRow(icon: Icons.trending_up, tone: Tone.amber, title: 'Areas for Growth & Polish', sub: 'Add unit tests with Jest/Supertest, improve mobile layout.'),
          const MkRow(icon: Icons.flag_outlined, tone: Tone.blue, title: 'Recommended Next Track', sub: 'Proceed to Node.js SSR module or Microservices track.', last: true),
        ])),
        MkRow(icon: Icons.history, tone: Tone.grey, title: 'Submission History (Attempt 1 of 2)', last: true),
      ],
    );
  }
}
