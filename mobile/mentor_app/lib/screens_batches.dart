import 'package:flutter/material.dart';
import 'package:weintern_core/weintern_core.dart';
import 'home_dashboard.dart';
import 'home_design.dart';
import 'mk.dart';
import 'screens_classes.dart';
import 'screens_tasks.dart';
import 'services.dart';

String _code(String title, int i) {
  final w = title.split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
  final a = w.isEmpty ? 'BAT' : w.first.toUpperCase().substring(0, w.first.length < 4 ? w.first.length : 4);
  return 'WB-$a-${(i + 1).toString().padLeft(2, '0')}';
}

int _demoPct(String t) => 40 + (t.length * 7) % 55; // TODO(prd): real syllabus progress per batch

// ================================================================= 08 Executive Home
class ExecutiveHomeScreen extends StatelessWidget {
  const ExecutiveHomeScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        body: HomeDashboard(onGoTab: (i) => mkGoTab(context, i), executive: true),
        bottomNavigationBar: HdBottomBar(index: 0, onTap: (i) => mkGoTab(context, i), items: kMentorNavItems),
      );
}

// ================================================================= 09 My Batches (tab)
class MyBatchesScreen extends StatefulWidget {
  const MyBatchesScreen({super.key});
  @override
  State<MyBatchesScreen> createState() => _MyBatchesScreenState();
}

class _MyBatchesScreenState extends State<MyBatchesScreen> {
  Map<String, dynamic>? d;
  String? error;
  int filter = 0;
  String q = '';

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final r = await api.get('/teaching/mentor/dashboard');
      if (mounted) setState(() { d = Map<String, dynamic>.from(r as Map); error = null; });
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final all = ((d?['batches'] as List?) ?? []).cast<Map<String, dynamic>>();
    final shown = all.where((b) => q.isEmpty || '${b['title']} ${b['category']}'.toLowerCase().contains(q.toLowerCase())).toList();
    final act = (d?['activeBatches'] as int?) ?? 0;
    return MkPage(
      title: 'My Batches',
      back: false,
      onRefresh: load,
      children: [
        Row(children: [tx('Manage live sessions, mentees & syllabus progression', sz: 11, c: Mk.muted).wrapExpanded(), const MkChip("Cohort '26", tone: Tone.dark)]),
        gap(12),
        Row(children: [
          Expanded(child: MkStat(act.toString().padLeft(2, '0'), 'Active Batches', icon: Icons.groups_rounded, tone: Tone.blue, sub: 'Live')),
          gapw(8),
          Expanded(child: MkStat('${d?['totalStudents'] ?? 0}', 'Total Mentees', icon: Icons.school_rounded, tone: Tone.mint)),
          gapw(8),
          Expanded(child: MkStat('00', 'Completed', icon: Icons.verified_outlined, tone: Tone.amber, sub: 'Done')),
        ]),
        gap(12),
        MkSearch("Search batch name, stack, or ID...", filter: true, onChanged: (v) => setState(() => q = v)),
        MkPills(['All ${all.length}', 'Active ${all.length}', 'Upcoming 0', 'Completed 0'], filter, (i) => setState(() => filter = i)),
        gap(12),
        if (d == null && error == null) const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator())),
        if (error != null) Padding(padding: const EdgeInsets.all(20), child: Text(error!)),
        if (d != null && (filter > 1 || shown.isEmpty)) Padding(padding: const EdgeInsets.all(30), child: Center(child: tx('No batches here', c: Mk.muted))),
        if (filter <= 1)
          for (var i = 0; i < shown.length; i++) _card(shown[i], i),
      ],
    );
  }

  Widget _card(Map<String, dynamic> b, int i) {
    final title = '${b['title']}';
    final pct = _demoPct(title);
    return MkCard(
      onTap: () => mkGo(context, BatchDetailsScreen(batch: b, index: i)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          MkChip(i == 0 ? 'LIVE IN 42M' : 'ACTIVE', tone: i == 0 ? Tone.red : Tone.mint, icon: Icons.circle),
          gapw(8),
          tx(_code(title, i), sz: 10, w: FontWeight.w700, c: Mk.muted),
          const Spacer(),
          MkChip(i == 0 ? 'Cohort A • Lead' : 'Cohort B • Primary', tone: Tone.blue),
        ]),
        gap(10),
        Row(children: [
          MkIconBox(Icons.layers_outlined, tone: Tone.dark, size: 40),
          gapw(10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [tx('${b['category']}'.toUpperCase(), sz: 9, w: FontWeight.w800, c: Mk.muted), tx(title, sz: 15, w: FontWeight.w800, c: Mk.ink, max: 1)])),
          const Icon(Icons.more_vert, size: 18, color: Mk.muted),
        ]),
        gap(10),
        Row(children: [const Icon(Icons.flag_outlined, size: 13, color: Mk.muted), gapw(5), Expanded(child: tx('Next: Redux Toolkit & RTK Query', sz: 10.5, w: FontWeight.w600, c: Mk.text)), tx('$pct%', sz: 10.5, w: FontWeight.w800, c: Mk.teal)]),
        gap(5),
        MkBar(pct / 100),
        gap(10),
        Row(children: [
          Expanded(child: Row(children: [const Icon(Icons.groups_outlined, size: 14, color: Mk.muted), gapw(5), tx('${b['students']} Mentees', sz: 11, w: FontWeight.w600)])),
          Expanded(child: Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6), decoration: BoxDecoration(color: Mk.amber, borderRadius: BorderRadius.circular(8)), child: Row(children: [const Icon(Icons.schedule, size: 13, color: Mk.amberText), gapw(5), tx('Today, 4:00 PM', sz: 10.5, w: FontWeight.w700, c: Mk.amberText)]))),
        ]),
        gap(10),
        Row(children: [
          Expanded(child: MkBtn('Enter Studio', kind: BtnKind.teal, icon: Icons.play_arrow_rounded, height: 40, onTap: () => mkGo(context, LiveClassroomScreen(session: {'topic': title, 'courseTitle': title})))),
          gapw(8),
          Expanded(child: MkBtn('View Batch', kind: BtnKind.outline, trailing: Icons.arrow_forward, height: 40, onTap: () => mkGo(context, BatchDetailsScreen(batch: b, index: i)))),
        ]),
      ]),
    );
  }
}

extension _ExpandText on Widget {
  Widget wrapExpanded() => Expanded(child: this);
}

// ================================================================= 10 Batch Details
class BatchDetailsScreen extends StatefulWidget {
  const BatchDetailsScreen({super.key, required this.batch, this.index = 0});
  final Map<String, dynamic> batch;
  final int index;
  @override
  State<BatchDetailsScreen> createState() => _BatchDetailsScreenState();
}

class _BatchDetailsScreenState extends State<BatchDetailsScreen> {
  int tab = 0;
  List<Map<String, dynamic>> students = [];

  @override
  void initState() {
    super.initState();
    api.get('/teaching/mentor/batches/${widget.batch['id']}/students').then((r) {
      if (mounted) setState(() => students = (r as List).map((e) => Map<String, dynamic>.from(e as Map)).toList());
    }).catchError((_) {});
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.batch;
    final title = '${b['title']}';
    final code = _code(title, widget.index);
    final pct = _demoPct(title);
    final n = (b['students'] as int?) ?? students.length;
    return MkPage(
      title: 'Batch Details',
      caption: '$code  •  LEAD FACULTY CONSOLE',
      tab: 1,
      bottom: MkBtn('Broadcast to Cohort Channel', kind: BtnKind.black, icon: Icons.campaign_outlined, onTap: () => mkToast(context, 'Broadcast composer opens here')),
      children: [
        MkDark(
          pad: 16,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [const MkChip('Active Cohort • Cohort A', tone: Tone.mint, icon: Icons.circle), const Spacer(), const Icon(Icons.school_outlined, color: Colors.white70)]),
            gap(6),
            tx(code, sz: 10, c: Colors.white60),
            tx(title, sz: 20, w: FontWeight.w800, c: Colors.white),
            tx('${b['category']} • Full course', sz: 11, c: Colors.white70),
            gap(12),
            Row(children: [
              Expanded(child: MkGlass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [tx('TIMELINE', sz: 8, w: FontWeight.w800, c: Colors.white60), tx('10 Oct – 10 Jan', sz: 11, w: FontWeight.w800, c: Colors.white)]))),
              gapw(6),
              Expanded(child: MkGlass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [tx('MY ROLE', sz: 8, w: FontWeight.w800, c: Colors.white60), tx('Lead Mentor', sz: 11, w: FontWeight.w800, c: Colors.white)]))),
              gapw(6),
              Expanded(child: MkGlass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [tx('CURRICULUM', sz: 8, w: FontWeight.w800, c: Colors.white60), tx('12 Wks • 24 Lec', sz: 11, w: FontWeight.w800, c: Colors.white)]))),
            ]),
            gap(12),
            Row(children: [tx('Overall Syllabus Completion', sz: 10.5, c: Colors.white70), const Spacer(), tx('$pct% (13/20)', sz: 10.5, w: FontWeight.w800, c: Colors.white)]),
            gap(5),
            MkBar(pct / 100, color: Mk.amber),
          ]),
        ),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 2.2,
          children: [
            MkStat('$n', 'Enrolled • Active', icon: Icons.groups_rounded, tone: Tone.dark),
            const MkStat('18 / 24', 'Lectures', icon: Icons.slideshow, tone: Tone.blue),
            const MkStat('6', 'Upcoming Classes', icon: Icons.event, tone: Tone.amber),
            const MkStat('96.8%', 'Avg Attendance', icon: Icons.fact_check_outlined, tone: Tone.mint),
          ],
        ),
        gap(12),
        MkDark(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [tx('Next Scheduled Session', sz: 11.5, w: FontWeight.w800, c: Colors.white), const Spacer(), const MkChip('Starts in 42m', tone: Tone.red)]),
            gap(8),
            tx('Advanced React Hooks: Custom Hooks & Performance Profiler', sz: 13.5, w: FontWeight.w800, c: Colors.white),
            tx('Today, 4:00 PM - 5:00 PM (60m)', sz: 10.5, c: Colors.white70),
            gap(8),
            Row(children: [tx('+30   $n Mentees In Queue', sz: 10.5, c: Colors.white70), const Spacer(), tx('Lec 19/24', sz: 10.5, w: FontWeight.w700, c: Colors.white)]),
            gap(10),
            MkBtn('Join Live Studio', icon: Icons.play_arrow_rounded, onTap: () => mkGo(context, LiveClassroomScreen(session: {'topic': title, 'courseTitle': title}))),
          ]),
        ),
        MkSection('Mentor Fast Actions', action: 'All Tools →', onAction: () => mkToast(context, 'More tools coming soon')),
        Row(children: [
          for (final a in [('Mentees', Icons.groups_outlined, Tone.blue), ('Schedule', Icons.event_available, Tone.mint), ('Attendance', Icons.fact_check_outlined, Tone.amber), ('Assign Task', Icons.assignment_outlined, Tone.purple)])
            Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 3), child: GestureDetector(
              onTap: () {
                if (a.$1 == 'Mentees') mkGo(context, StudentRosterScreen(batch: b, index: widget.index));
                if (a.$1 == 'Schedule') mkGo(context, const ScheduleClassScreen());
                if (a.$1 == 'Attendance') mkGo(context, AttendanceScreen(session: {'topic': title, 'course': {'id': b['id'], 'title': title}}));
                if (a.$1 == 'Assign Task') mkGoTab(context, 3);
              },
              child: Container(padding: const EdgeInsets.symmetric(vertical: 12), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: Mk.line)), child: Column(children: [MkIconBox(a.$2, tone: a.$3, size: 32), gap(5), tx(a.$1, sz: 10, w: FontWeight.w700)])),
            ))),
        ]),
        gap(12),
        MkTabs(['Overview', 'Students $n', 'Classes 24', 'Tasks 8'], tab, (i) => setState(() => tab = i)),
        gap(12),
        if (tab == 0) ...[
          MkCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [const MkIconBox(Icons.menu_book_outlined, tone: Tone.blue), gapw(10), Expanded(child: tx('Curriculum Progression', sz: 13, w: FontWeight.w800, c: Mk.ink)), tx('13 / 20 Modules', sz: 10.5, c: Mk.muted)]),
            gap(8),
            MkBar(0.65),
            gap(6),
            tx('Current: Mod 14 - Redux Toolkit & RTK Query • 7 Left', sz: 10.5, c: Mk.muted),
          ])),
          MkCard(
            color: const Color(0xFFFFF7E6),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [const MkChip('PINNED COHORT NOTICE', tone: Tone.amber, icon: Icons.push_pin_outlined), const Spacer(), tx('3h ago', sz: 10, c: Mk.muted)]),
              gap(6),
              tx('Reminder: The upcoming session requires prior review of RTK Query boilerplate. Share GitHub repositories before the live code-along.', sz: 11, c: Mk.text, h: 1.4),
              gap(8),
              Row(children: [tx('Acknowledge', sz: 11, w: FontWeight.w800, c: Mk.teal), gapw(14), tx('Edit Notice', sz: 11, w: FontWeight.w700, c: Mk.muted)]),
            ]),
          ),
          MkSection('Enrolled Mentees', badge: '$n', action: 'View All', onAction: () => mkGo(context, StudentRosterScreen(batch: b, index: widget.index))),
          MkCard(child: Column(children: [
            for (var i = 0; i < students.take(3).length; i++)
              MkRow(lead: MkAvatar('${students[i]['name']}', size: 34), title: '${students[i]['name']}', sub: '${students[i]['progressPct']}% progress', trailing: const Icon(Icons.chat_bubble_outline, size: 16, color: Mk.muted), last: i == students.take(3).length - 1),
            if (students.isEmpty) tx('No mentees enrolled yet', c: Mk.muted),
          ])),
          const MkSection('Cohort Activity Log', action: 'Export Log'),
          MkCard(child: Column(children: [
            MkRow(icon: Icons.check_circle_outline, title: 'Lecture 18 Completed: Intro to Redux Toolkit', sub: '2 hours ago • Duration: 62 mins', tone: Tone.mint),
            MkRow(icon: Icons.fact_check_outlined, title: 'Attendance Marked: 30/32 Students Present', sub: 'Today, 11:30 AM • 93.7% Attendance rate', tone: Tone.blue),
            MkRow(icon: Icons.assignment_turned_in_outlined, title: 'Assignment 11: 28 Mentees Submitted', sub: 'Yesterday, 9:00 PM • 4 Pending review', tone: Tone.amber, last: true),
          ])),
        ],
        if (tab == 1) MkCard(child: Column(children: [for (var i = 0; i < students.length; i++) MkRow(lead: MkAvatar('${students[i]['name']}', size: 34), title: '${students[i]['name']}', sub: '${students[i]['email']}', trailing: tx('${students[i]['progressPct']}%', sz: 11, w: FontWeight.w800, c: Mk.teal), last: i == students.length - 1), if (students.isEmpty) tx('No mentees enrolled yet', c: Mk.muted)])),
        if (tab == 2) MkBtn('Open class schedule', kind: BtnKind.outline, icon: Icons.calendar_month_rounded, onTap: () => mkGoTab(context, 2)),
        if (tab == 3) MkBtn('Open task management', kind: BtnKind.outline, icon: Icons.assignment_turned_in_rounded, onTap: () => mkGoTab(context, 3)),
      ],
    );
  }
}

// ================================================================= 11 Student Roster
class StudentRosterScreen extends StatefulWidget {
  const StudentRosterScreen({super.key, required this.batch, this.index = 0});
  final Map<String, dynamic> batch;
  final int index;
  @override
  State<StudentRosterScreen> createState() => _StudentRosterScreenState();
}

class _StudentRosterScreenState extends State<StudentRosterScreen> {
  List<Map<String, dynamic>>? rows;
  String? error;
  int filter = 0;
  String q = '';

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final r = await api.get('/teaching/mentor/batches/${widget.batch['id']}/students') as List;
      if (mounted) setState(() { rows = r.map((e) => Map<String, dynamic>.from(e as Map)).toList(); error = null; });
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    }
  }

  (String, Tone) _status(int pct) => pct >= 85 ? ('Top Performer', Tone.purple) : (pct < 30 ? ('At Risk', Tone.amber) : ('Active', Tone.mint));

  @override
  Widget build(BuildContext context) {
    final b = widget.batch;
    final all = rows ?? [];
    final top = all.where((r) => (r['progressPct'] as int) >= 85).length;
    final risk = all.where((r) => (r['progressPct'] as int) < 30).length;
    final shown = all.where((r) {
      final p = r['progressPct'] as int;
      final okQ = q.isEmpty || '${r['name']} ${r['email']}'.toLowerCase().contains(q.toLowerCase());
      final okF = filter == 0 || (filter == 1 && p >= 30) || (filter == 2 && p >= 85) || (filter == 3 && p < 30);
      return okQ && okF;
    }).toList();
    return MkPage(
      title: 'Batch Students',
      caption: '${_code('${b['title']}', widget.index)}  •  LEAD FACULTY CONSOLE',
      tab: 1,
      onRefresh: load,
      children: [
        MkDark(
          pad: 16,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [const MkChip('MERN STACK v2.4', tone: Tone.dark), const Spacer(), const MkChip('Live Cohort', tone: Tone.mint, icon: Icons.circle)]),
            gap(8),
            tx('${b['title']}', sz: 19, w: FontWeight.w800, c: Colors.white),
            tx('Cohort A • ${b['category']} Track', sz: 10.5, c: Colors.white70),
            gap(8),
            const Wrap(spacing: 5, runSpacing: 4, children: [MkChip('React.js'), MkChip('Node.js'), MkChip('Express'), MkChip('MongoDB')]),
            gap(10),
            Row(children: [const Icon(Icons.groups_outlined, size: 14, color: Colors.white70), gapw(4), tx('${b['students']} Mentees', sz: 10.5, c: Colors.white70), gapw(14), const Icon(Icons.fact_check_outlined, size: 14, color: Colors.white70), gapw(4), tx('85% Attd.', sz: 10.5, c: Colors.white70), const Spacer(), tx('Mod 14 Live', sz: 10.5, w: FontWeight.w800, c: Mk.amber)]),
          ]),
        ),
        Row(children: [
          Expanded(child: MkStat('${b['students']}', 'Cohort Size', icon: Icons.groups_rounded, tone: Tone.dark)),
          gapw(6),
          Expanded(child: MkStat('${all.length}', 'Enrolled', icon: Icons.person_pin_circle_outlined, tone: Tone.mint)),
          gapw(6),
          Expanded(child: MkStat('$risk', 'At Risk', icon: Icons.warning_amber_rounded, tone: Tone.amber)),
          gapw(6),
          Expanded(child: MkStat('${all.isEmpty ? 0 : (all.fold<int>(0, (a, r) => a + (r['progressPct'] as int)) / all.length).round()}%', 'Avg Progress', icon: Icons.insights, tone: Tone.blue)),
        ]),
        gap(12),
        MkSearch('Search mentee by name, email, or ID...', filter: true, onChanged: (v) => setState(() => q = v)),
        MkPills(['All (${all.length})', 'Active (${all.length - risk})', 'Top Performers ($top)', 'At Risk ($risk)'], filter, (i) => setState(() => filter = i)),
        gap(12),
        if (rows == null && error == null) const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator())),
        if (error != null) Padding(padding: const EdgeInsets.all(20), child: Text(error!)),
        if (rows != null && shown.isEmpty) Padding(padding: const EdgeInsets.all(30), child: Center(child: tx('No mentees found', c: Mk.muted))),
        for (var i = 0; i < shown.length; i++) _row(shown[i], i),
      ],
    );
  }

  Widget _row(Map<String, dynamic> r, int i) {
    final p = r['progressPct'] as int;
    final (label, tone) = _status(p);
    return MkCard(
      color: p < 30 ? const Color(0xFFFFFAF0) : Colors.white,
      onTap: () => mkGo(context, StudentDetailsScreen(student: r, batch: widget.batch)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          MkAvatar('${r['name']}', size: 40, bg: tone == Tone.purple ? Mk.purple : (tone == Tone.amber ? Mk.amber : Mk.mint), fg: tone == Tone.purple ? Mk.purpleText : (tone == Tone.amber ? Mk.amberText : Mk.mintText)),
          gapw(10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: [Flexible(child: tx('${r['name']}', sz: 13.5, w: FontWeight.w800, c: Mk.ink, max: 1)), gapw(6), tx('#WI-ST-${1001 + i}', sz: 9, c: Mk.muted)]), tx('${r['email']}', sz: 10.5, c: Mk.muted, max: 1)])),
          MkChip(label, tone: tone),
        ]),
        gap(10),
        Row(children: [tx('${(p / 5).round()}/20 Modules', sz: 10.5, c: Mk.muted), const Spacer(), tx('$p% Complete', sz: 10.5, w: FontWeight.w800, c: p < 30 ? Mk.amberText : Mk.teal)]),
        gap(4),
        MkBar(p / 100, color: p < 30 ? const Color(0xFFE8A53A) : (p >= 85 ? Mk.navy : Mk.teal)),
        gap(8),
        Row(children: [const Icon(Icons.circle, size: 7, color: Mk.tealLight), gapw(5), tx(p < 30 ? 'Needs intervention' : 'Active today', sz: 10, c: Mk.muted), const Spacer(), const Icon(Icons.chat_bubble_outline, size: 15, color: Mk.muted), gapw(12), tx('View Profile ›', sz: 10.5, w: FontWeight.w800, c: Mk.teal)]),
      ]),
    );
  }
}

// ================================================================= 12 Student Details  /  13 Student (Exec Pro)
class StudentDetailsScreen extends StatefulWidget {
  const StudentDetailsScreen({super.key, required this.student, required this.batch, this.exec = false});
  final Map<String, dynamic> student;
  final Map<String, dynamic> batch;
  final bool exec;
  @override
  State<StudentDetailsScreen> createState() => _StudentDetailsScreenState();
}

class _StudentDetailsScreenState extends State<StudentDetailsScreen> {
  int tab = 0;

  Widget _pulse(String title, String big, String small, Color c, double v) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: Mk.line)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [tx(title, sz: 9.5, c: Mk.muted), gap(4), tx(big, sz: 19, w: FontWeight.w800, c: c), gap(6), MkBar(v, color: c), gap(4), tx(small, sz: 9.5, c: Mk.muted)]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final s = widget.student;
    final name = '${s['name']}';
    final p = (s['progressPct'] as int?) ?? 0;
    final exec = widget.exec;
    return MkPage(
      title: exec ? 'Student Details' : 'Student Details',
      caption: exec ? 'MENTEE PERFORMANCE CONSOLE' : '${widget.batch['title']}'.toUpperCase(),
      tab: 1,
      headerRight: exec ? null : GestureDetector(onTap: () => mkGo(context, StudentDetailsScreen(student: s, batch: widget.batch, exec: true)), child: const Padding(padding: EdgeInsets.only(right: 10), child: MkChip('Exec Pro', tone: Tone.dark))),
      bottom: Row(children: [
        Expanded(child: MkBtn('Contact', kind: BtnKind.outline, icon: Icons.mail_outline, onTap: () => mkToast(context, 'Opening message to $name'))),
        gapw(8),
        Expanded(child: MkBtn('Attendance', kind: BtnKind.outline, icon: Icons.fact_check_outlined, onTap: () => mkGoTab(context, 2))),
        gapw(8),
        Expanded(child: MkBtn('Assess', icon: Icons.add_circle_outline, onTap: () => mkGoTab(context, 3))),
      ]),
      children: [
        MkDark(
          pad: 16,
          child: Column(children: [
            Row(children: [
              MkAvatar(name, size: 54, bg: const Color(0xFFDDF0EA), fg: Mk.mintText),
              gapw(12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [Flexible(child: tx(name, sz: 17, w: FontWeight.w800, c: Colors.white, max: 1)), gapw(6), tx('#WI-ST-1001', sz: 9, c: Colors.white60)]),
                gap(4),
                Wrap(spacing: 5, runSpacing: 4, children: [const MkChip('Active Mentee', tone: Tone.mint, icon: Icons.circle), tx('${widget.batch['title']}', sz: 10, c: Colors.white70)]),
                tx('Full Stack Web Development Track', sz: 10, c: Colors.white60),
              ])),
            ]),
            gap(12),
            MkGlass(child: Row(children: [const Icon(Icons.mail_outline, size: 14, color: Colors.white70), gapw(8), Expanded(child: tx('${s['email']}', sz: 11, c: Colors.white))])),
            gap(6),
            MkGlass(child: Row(children: [const Icon(Icons.phone_outlined, size: 14, color: Colors.white70), gapw(8), tx('+91 98765 43210', sz: 11, c: Colors.white)])),
            gap(10),
            Row(children: [
              Expanded(child: GestureDetector(onTap: () => mkToast(context, 'Message'), child: MkGlass(child: Center(child: tx('Message', sz: 11, w: FontWeight.w700, c: Colors.white))))),
              gapw(6),
              Expanded(child: GestureDetector(onTap: () => mkToast(context, '1:1 Session'), child: MkGlass(child: Center(child: tx('1:1 Session', sz: 11, w: FontWeight.w700, c: Colors.white))))),
              gapw(6),
              Expanded(child: GestureDetector(onTap: () => mkToast(context, 'Call'), child: MkGlass(child: Center(child: tx('Call/Voice', sz: 11, w: FontWeight.w700, c: Colors.white))))),
            ]),
          ]),
        ),
        if (exec) ...[MkTabs(const ['Overview', 'Curriculum', 'Tasks (18)', 'Notes'], tab, (i) => setState(() => tab = i)), gap(12)],
        MkSection('Performance Pulse', action: 'Updated 2h ago'),
        Row(children: [_pulse('Course Progress', '$p%', 'On Track • ${(p / 5).round()} of 20 modules', Mk.teal, p / 100), gapw(8), _pulse('Attendance', '92%', '23 Present • 2 Absent', Mk.navy2, 0.92)]),
        gap(8),
        Row(children: [_pulse('Assignments', '18/20', '1 Pending • 1 Overdue', Mk.amberText, 0.9), gapw(8), _pulse('Grade Index', '88/100', 'Grade A+ • Top 10% in Batch', Mk.purpleText, 0.88)]),
        gap(12),
        MkCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [tx('Curriculum Roadmap', sz: 13.5, w: FontWeight.w800, c: Mk.ink), const Spacer(), const MkChip('Placement Ready', tone: Tone.mint, icon: Icons.verified)]),
          tx('MERN Full Stack Progression', sz: 10.5, c: Mk.muted),
          gap(10),
          Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: const Color(0xFFF4F7FA), borderRadius: BorderRadius.circular(12)), child: Row(children: [const Icon(Icons.check_circle, size: 17, color: Mk.teal), gapw(8), tx('17 Completed Modules', sz: 11.5, w: FontWeight.w700), const Spacer(), const Icon(Icons.keyboard_arrow_down, size: 18, color: Mk.muted)])),
          gap(10),
          tx('Remaining Milestones   Est. 18 Days', sz: 11, w: FontWeight.w800, c: Mk.ink),
          gap(6),
          for (final m in const [('Microservices Architecture with Node', 'Current'), ('Scalable System Design & Caching', 'Queued'), ('Capstone Production Deployment (CI/CD)', 'Final')])
            Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: Row(children: [const Icon(Icons.radio_button_unchecked, size: 14, color: Mk.muted), gapw(8), Expanded(child: tx(m.$1, sz: 11, c: Mk.text)), MkChip(m.$2, tone: m.$2 == 'Current' ? Tone.mint : Tone.grey)])),
        ])),
        MkCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [tx('Attendance Habit', sz: 13.5, w: FontWeight.w800, c: Mk.ink), gapw(8), const MkChip('Consistent', tone: Tone.mint), const Spacer(), tx('Last 5 Sessions', sz: 10, c: Mk.muted)]),
          gap(10),
          Row(children: [for (final l in ['L14', 'L15', 'L16', 'L17', 'L18']) Padding(padding: const EdgeInsets.only(right: 8), child: Column(children: [Container(width: 30, height: 30, decoration: BoxDecoration(color: Mk.mint, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.check, size: 18, color: Mk.mintText)), gap(3), tx(l, sz: 9, c: Mk.muted)])), const Spacer(), Column(children: [tx('100%', sz: 17, w: FontWeight.w800, c: Mk.teal), tx('Past 2 Weeks', sz: 9, c: Mk.muted)])]),
        ])),
        MkSection('Assignments', sub: '20 Tasks • 18 Submitted', action: 'View All', onAction: () => mkGoTab(context, 3)),
        MkCard(child: Column(children: [
          MkRow(title: 'React Hooks Practice', sub: 'Submitted • 25 Nov 2026', icon: Icons.code, tone: Tone.blue, trailing: tx('92 /100', sz: 13, w: FontWeight.w800, c: Mk.ink)),
          MkRow(title: 'Node API Development', sub: 'Submitted • 22 Nov 2026', icon: Icons.dns_outlined, tone: Tone.mint, trailing: tx('85 /100', sz: 13, w: FontWeight.w800, c: Mk.ink)),
          MkRow(title: 'MongoDB CRUD Project', sub: 'Due: 30 Nov 2026 (5 days left)', icon: Icons.storage_outlined, tone: Tone.amber, trailing: const MkChip('In Progress', tone: Tone.amber), last: true),
        ])),
        const MkSection('Activity Timeline'),
        MkCard(child: Column(children: [
          MkRow(icon: Icons.check_circle_outline, title: 'Completed React Hooks Practice', sub: '2 hours ago • Self Submission', tone: Tone.mint),
          MkRow(icon: Icons.videocam_outlined, title: 'Attended Advanced React Class', sub: 'Today, 11:30 AM • Lecture 18', tone: Tone.blue),
          MkRow(icon: Icons.upload_file, title: 'Submitted Node API Assignment', sub: '22 Nov, 4:15 PM • Scored 85%', tone: Tone.amber, last: true),
        ])),
        MkCard(
          color: const Color(0xFFFFF7E6),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [tx('“ Mentor Observations', sz: 13, w: FontWeight.w800, c: Mk.ink), const Spacer(), tx('Edit', sz: 11, w: FontWeight.w700, c: Mk.teal)]),
            gap(6),
            tx('“$name is progressing consistently and demonstrates a strong conceptual grasp of state architecture in React. Encourage deeper participation in upcoming backend concurrency and microservices lessons.”', sz: 11, c: Mk.text, h: 1.45),
            gap(8),
            Row(children: [const MkAvatar('Dr Aditi', size: 26), gapw(8), tx('Dr. Aditi Sharma • Lead Mentor', sz: 10, c: Mk.muted), const Spacer(), const MkChip('+ Add Note', tone: Tone.dark)]),
          ]),
        ),
      ],
    );
  }
}
