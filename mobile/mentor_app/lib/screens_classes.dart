import 'package:flutter/material.dart';
import 'package:weintern_core/weintern_core.dart';
import 'mk.dart';
import 'screens_batches.dart';
import 'services.dart';

const _mon = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
const _wd = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _wdLong = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

String _t(DateTime t) {
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  return '$h:${t.minute.toString().padLeft(2, '0')} ${t.hour >= 12 ? 'PM' : 'AM'}';
}

bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

Future<List<Map<String, dynamic>>> _sessions() async {
  final r = await api.get('/teaching/sessions') as List;
  return r.map((e) => Map<String, dynamic>.from(e as Map)).toList();
}

// ================================================================= 14 Classes & Schedule (tab). LIVE: GET /teaching/sessions
class ClassesScheduleScreen extends StatefulWidget {
  const ClassesScheduleScreen({super.key});
  @override
  State<ClassesScheduleScreen> createState() => _ClassesScheduleScreenState();
}

class _ClassesScheduleScreenState extends State<ClassesScheduleScreen> {
  List<Map<String, dynamic>>? items;
  String? error;
  DateTime sel = DateTime.now();
  int view = 0;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final r = await _sessions();
      if (mounted) setState(() { items = r; error = null; });
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    }
  }

  DateTime _s(Map<String, dynamic> s) => DateTime.parse(s['startsAt'] as String).toLocal();
  DateTime _e(Map<String, dynamic> s) => DateTime.parse(s['endsAt'] as String).toLocal();

  @override
  Widget build(BuildContext context) {
    final all = items ?? [];
    final day = all.where((s) => _sameDay(_s(s), sel)).toList()..sort((a, b) => _s(a).compareTo(_s(b)));
    final now = DateTime.now();
    final done = day.where((s) => _e(s).isBefore(now)).length;
    final up = day.where((s) => _s(s).isAfter(now)).length;
    final mins = day.fold<int>(0, (a, s) => a + _e(s).difference(_s(s)).inMinutes);
    final mon = sel.subtract(Duration(days: sel.weekday - 1));
    return MkPage(
      title: 'Classes & Schedule',
      back: false,
      onRefresh: load,
      headerRight: Padding(padding: const EdgeInsets.only(right: 10), child: MkChip('${_sameDay(sel, now) ? 'Today' : _wd[sel.weekday - 1]}, ${sel.day} ${_mon[sel.month - 1].substring(0, 3)} ${sel.year}', tone: Tone.blue, icon: Icons.event)),
      children: [
        tx('My Classes', sz: 22, w: FontWeight.w800, c: Mk.ink),
        tx('Manage your teaching schedule & live cohorts', sz: 11, c: Mk.muted),
        gap(12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 2.2,
          children: [
            MkStat('${day.length}', 'Scheduled today', icon: Icons.event_note, tone: Tone.dark),
            MkStat('$done', '${day.where((s) => _e(s).isBefore(now)).fold<int>(0, (a, s) => a + _e(s).difference(_s(s)).inMinutes)} mins delivered', icon: Icons.check_circle_outline, tone: Tone.mint),
            MkStat('$up', 'Next starts soon', icon: Icons.schedule, tone: Tone.blue),
            MkStat('${(mins / 60).toStringAsFixed(1)}h', 'Teaching Time', icon: Icons.timer_outlined, tone: Tone.amber),
          ],
        ),
        gap(12),
        MkCard(child: Column(children: [
          Row(children: [
            GestureDetector(onTap: () => setState(() => sel = sel.subtract(const Duration(days: 7))), child: const Icon(Icons.chevron_left, size: 20)),
            gapw(6),
            tx('${_mon[sel.month - 1]} ${sel.year}', sz: 13.5, w: FontWeight.w800, c: Mk.ink),
            gapw(6),
            GestureDetector(onTap: () => setState(() => sel = sel.add(const Duration(days: 7))), child: const Icon(Icons.chevron_right, size: 20)),
            const Spacer(),
            SizedBox(width: 110, child: MkTabs(const ['Day', 'Week'], view, (i) => setState(() => view = i))),
          ]),
          gap(10),
          Row(children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => sel = mon.add(Duration(days: i))),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(color: _sameDay(mon.add(Duration(days: i)), sel) ? Mk.ink : Colors.transparent, borderRadius: BorderRadius.circular(12)),
                    child: Column(children: [
                      tx(_wd[i], sz: 9.5, c: _sameDay(mon.add(Duration(days: i)), sel) ? Colors.white70 : Mk.muted),
                      tx('${mon.add(Duration(days: i)).day}', sz: 14, w: FontWeight.w800, c: _sameDay(mon.add(Duration(days: i)), sel) ? Colors.white : Mk.ink),
                      Icon(Icons.circle, size: 5, color: all.any((s) => _sameDay(_s(s), mon.add(Duration(days: i)))) ? Mk.tealLight : Colors.transparent),
                    ]),
                  ),
                ),
              ),
          ]),
        ])),
        MkSection("Today's Sessions", badge: '${day.length} Classes', action: 'Export Agenda', onAction: () => mkToast(context, 'Agenda export coming soon')),
        if (items == null && error == null) const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator())),
        if (error != null) Padding(padding: const EdgeInsets.all(20), child: Text(error!)),
        if (items != null && day.isEmpty) Padding(padding: const EdgeInsets.all(30), child: Center(child: tx('No classes on this day', c: Mk.muted))),
        for (final s in day) _card(s),
        MkSection('Instructor Toolkit', action: 'Customize'),
        Row(children: [
          for (final a in [('Doubt Session', 'Instant link', Icons.help_outline, Tone.blue), ('Share Files', 'PDF / ZIP', Icons.folder_open, Tone.amber), ('Google Sync', 'Connected', Icons.sync, Tone.mint)])
            Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 3), child: GestureDetector(onTap: () => mkToast(context, a.$1), child: Container(padding: const EdgeInsets.symmetric(vertical: 12), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: Mk.line)), child: Column(children: [MkIconBox(a.$3, tone: a.$4, size: 32), gap(5), tx(a.$1, sz: 10.5, w: FontWeight.w800), tx(a.$2, sz: 9, c: Mk.muted)]))))),
        ]),
        gap(12),
        MkCard(color: const Color(0xFFFFF7E6), child: Row(children: [const Icon(Icons.lightbulb_outline, size: 18, color: Mk.amberText), gapw(8), Expanded(child: tx('COHORT ENGAGEMENT TIP: Kickstart today\'s live session with a 5-minute warm-up poll on custom topics to double interactive response.', sz: 10.5, c: Mk.text, h: 1.4))])),
      ],
    );
  }

  Widget _card(Map<String, dynamic> s) {
    final st = _s(s);
    final en = _e(s);
    final now = DateTime.now();
    final live = now.isAfter(st) && now.isBefore(en);
    final past = en.isBefore(now);
    final course = '${s['course']['title']}';
    return MkCard(
      onTap: () => mkGo(context, ClassDetailsScreen(session: s)),
      color: live ? const Color(0xFFF2FAF7) : Colors.white,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(past ? Icons.check_circle : (live ? Icons.fiber_manual_record : Icons.schedule), size: 14, color: past ? Mk.teal : (live ? Mk.redText : Mk.muted)),
          gapw(6),
          tx('${_t(st)} - ${_t(en)} (${en.difference(st).inMinutes}m)', sz: 10.5, w: FontWeight.w700),
          const Spacer(),
          MkChip(past ? 'Completed' : (live ? 'LIVE NOW' : 'Upcoming'), tone: past ? Tone.mint : (live ? Tone.red : Tone.blue)),
        ]),
        gap(8),
        tx('BATCH ${course.split(' ').first.toUpperCase()} • COHORT A', sz: 9, w: FontWeight.w800, c: Mk.muted),
        tx(course, sz: 14.5, w: FontWeight.w800, c: Mk.ink),
        tx('${s['topic']}', sz: 11, c: Mk.muted),
        gap(10),
        if (live)
          Row(children: [
            Expanded(flex: 3, child: MkBtn('Join Class (Live)', icon: Icons.play_arrow_rounded, height: 40, onTap: () => mkGo(context, LiveClassroomScreen(session: s)))),
            gapw(8),
            Expanded(flex: 2, child: MkBtn('Details', kind: BtnKind.outline, height: 40, onTap: () => mkGo(context, ClassDetailsScreen(session: s)))),
          ])
        else if (past)
          Row(children: [
            Expanded(child: MkBtn('Attendance', kind: BtnKind.outline, icon: Icons.fact_check_outlined, height: 38, onTap: () => mkGo(context, AttendanceScreen(session: s)))),
            gapw(8),
            Expanded(child: MkBtn('Recording', kind: BtnKind.outline, icon: Icons.videocam_outlined, height: 38, onTap: () => mkToast(context, 'Recording appears here once processed'))),
          ])
        else
          Row(children: [
            Expanded(child: MkBtn('Prepare Notes', kind: BtnKind.outline, icon: Icons.edit_note, height: 38, onTap: () => mkToast(context, 'Notes editor opens here'))),
            gapw(8),
            Expanded(child: MkBtn('Syllabus', kind: BtnKind.outline, icon: Icons.menu_book_outlined, height: 38, onTap: () => mkGo(context, ClassDetailsScreen(session: s)))),
          ]),
      ]),
    );
  }
}

// ================================================================= 15 Class Details
class ClassDetailsScreen extends StatelessWidget {
  const ClassDetailsScreen({super.key, required this.session});
  final Map<String, dynamic> session;
  @override
  Widget build(BuildContext context) {
    final st = session['startsAt'] == null ? DateTime.now() : DateTime.parse(session['startsAt'] as String).toLocal();
    final en = session['endsAt'] == null ? st.add(const Duration(minutes: 90)) : DateTime.parse(session['endsAt'] as String).toLocal();
    final course = '${session['course']?['title'] ?? session['courseTitle'] ?? 'Class'}';
    final mins = en.difference(st).inMinutes;
    return MkPage(
      title: 'Class Details',
      caption: 'WEINTERN MENTOR',
      tab: 2,
      bottom: MkBtn('Broadcast to Batch Channel', kind: BtnKind.black, icon: Icons.campaign_outlined, onTap: () => mkToast(context, 'Broadcast composer opens here')),
      children: [
        MkDark(
          pad: 16,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [const MkChip('Starts in 10m', tone: Tone.red, icon: Icons.circle), const Spacer(), const MkChip('LIVE STUDIO', tone: Tone.dark)]),
            gap(8),
            tx('COHORT A • FULL STACK TRACK', sz: 9, w: FontWeight.w800, c: Colors.white60),
            tx(course, sz: 20, w: FontWeight.w800, c: Colors.white),
            tx('${session['topic']}', sz: 11, c: Colors.white70),
            gap(12),
            Row(children: [
              Expanded(child: MkGlass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [tx('DATE', sz: 8, w: FontWeight.w800, c: Colors.white60), tx('${st.day} ${_mon[st.month - 1].substring(0, 3)} ${st.year}', sz: 11.5, w: FontWeight.w800, c: Colors.white)]))),
              gapw(6),
              Expanded(child: MkGlass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [tx('TIME (IST)', sz: 8, w: FontWeight.w800, c: Colors.white60), tx('${_t(st)} – ${_t(en)}', sz: 11, w: FontWeight.w800, c: Colors.white)]))),
            ]),
            gap(6),
            Row(children: [
              Expanded(child: MkGlass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [tx('DURATION', sz: 8, w: FontWeight.w800, c: Colors.white60), tx('$mins Minutes', sz: 11.5, w: FontWeight.w800, c: Colors.white)]))),
              gapw(6),
              Expanded(child: MkGlass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [tx('PLATFORM', sz: 8, w: FontWeight.w800, c: Colors.white60), tx('Meet Studio HD', sz: 11.5, w: FontWeight.w800, c: Colors.white)]))),
            ]),
            gap(12),
            Row(children: [Expanded(child: MkBtn('Join Live Class', icon: Icons.videocam_outlined, onTap: () => mkGo(context, LiveClassroomScreen(session: session)))), gapw(8), GestureDetector(onTap: () => mkGo(context, ScheduleClassScreen(editing: session)), child: Container(width: 46, height: 46, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(13)), child: const Icon(Icons.edit_outlined, color: Colors.white)))]),
          ]),
        ),
        MkSection('Class Readiness', action: 'Manage Attendance →', onAction: () => mkGo(context, AttendanceScreen(session: session))),
        Row(children: [
          const Expanded(child: MkStat('32', 'Enrolled Students', icon: Icons.groups_outlined, tone: Tone.blue)),
          gapw(6),
          const Expanded(child: MkStat('28', 'Expected Confirmed', icon: Icons.check_circle_outline, tone: Tone.mint)),
          gapw(6),
          const Expanded(child: MkStat('4', 'Absent Pending', icon: Icons.person_off_outlined, tone: Tone.red)),
        ]),
        gap(12),
        const MkSection('Session Overview'),
        MkCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          tx('In this session, students will learn the fundamentals of Node.js, understand server-side JavaScript execution, and explore the architectural patterns of Express.js to build scalable backend services.', sz: 11, c: Mk.text, h: 1.45),
          gap(8),
          tx('KEY LEARNING OBJECTIVES', sz: 9, w: FontWeight.w800, c: Mk.muted),
          gap(4),
          for (final o in const ['Understand Node.js event-driven runtime architecture and non-blocking I/O.', 'Master server-side JavaScript execution, V8 engine processes, and the async event loop.', 'Build modular Express.js routing, chained middleware, and structured RESTful endpoints.'])
            Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [const Icon(Icons.check_circle_outline, size: 14, color: Mk.teal), gapw(6), Expanded(child: tx(o, sz: 10.5, c: Mk.text, h: 1.35))])),
        ])),
        const MkSection('Chronological Agenda', badge: '4 Milestones'),
        MkCard(child: Column(children: [
          MkRow(icon: Icons.play_circle_outline, tone: Tone.mint, title: 'Introduction & Session Goals', sub: '10:00 AM • 15 Min • Warm-up'),
          MkRow(icon: Icons.memory, tone: Tone.blue, title: 'Node.js Fundamentals & Event Loop', sub: '10:15 AM • 30 Min • Deep Dive'),
          MkRow(icon: Icons.code, tone: Tone.amber, title: 'Express.js Setup & Custom Middleware', sub: '10:45 AM • 30 Min • Hands-on'),
          MkRow(icon: Icons.question_answer_outlined, tone: Tone.purple, title: 'Live Q&A & Assignment Briefing', sub: '11:15 AM • 15 Min • Wrap-up', last: true),
        ])),
        MkSection('Enrolled Students', badge: '32', action: 'View Roster', onAction: () => mkToast(context, 'Open the batch to see the roster')),
        MkCard(child: Row(children: [for (final n in const ['Rahul S', 'Priya V', 'Arjun P', 'Sneha S']) Padding(padding: const EdgeInsets.only(right: 8), child: MkAvatar(n, size: 38)), const MkChip('+27 Others')])),
        MkSection('Class Resources', action: '+ Upload', onAction: () => mkToast(context, 'File upload needs the storage service')),
        MkCard(child: Column(children: [
          MkRow(icon: Icons.picture_as_pdf_outlined, tone: Tone.red, title: 'NodeJS Introduction.pdf', sub: '4.2 MB • Reading Deck', trailing: const Icon(Icons.download_outlined, size: 18, color: Mk.muted)),
          MkRow(icon: Icons.description_outlined, tone: Tone.blue, title: 'Express.js Notes & Cheatsheet.pdf', sub: '2.8 MB • Cheatsheet', trailing: const Icon(Icons.download_outlined, size: 18, color: Mk.muted)),
          MkRow(icon: Icons.slideshow, tone: Tone.amber, title: 'Backend Development Slides.pptx', sub: '12.5 MB • Presentation', trailing: const Icon(Icons.download_outlined, size: 18, color: Mk.muted), last: true),
        ])),
        Row(children: [
          Expanded(child: MkBtn('Mark Attendance', kind: BtnKind.outline, icon: Icons.fact_check_outlined, onTap: () => mkGo(context, AttendanceScreen(session: session)))),
          gapw(8),
          Expanded(child: MkBtn('Batch Roster', kind: BtnKind.outline, icon: Icons.groups_outlined, onTap: () => mkGoTab(context, 1))),
        ]),
      ],
    );
  }
}

// ================================================================= 16 Schedule / Reschedule Class. LIVE: POST /teaching/sessions
class ScheduleClassScreen extends StatefulWidget {
  const ScheduleClassScreen({super.key, this.editing});
  final Map<String, dynamic>? editing; // when set, the form opens as "Reschedule" with that session's title
  @override
  State<ScheduleClassScreen> createState() => _ScheduleClassScreenState();
}

class _ScheduleClassScreenState extends State<ScheduleClassScreen> {
  late final title = TextEditingController(text: widget.editing == null ? '' : '${widget.editing!['topic']}');
  final agenda = TextEditingController();
  final link = TextEditingController(text: 'https://meet.google.com/win-mer-xyz');
  List<Map<String, dynamic>> batches = [];
  String? batchId;
  int format = 0;
  int room = 0;
  DateTime date = DateTime.now().add(const Duration(days: 1));
  TimeOfDay start = const TimeOfDay(hour: 10, minute: 0);
  TimeOfDay end = const TimeOfDay(hour: 11, minute: 30);
  bool wa = true;
  bool remind = true;
  bool cal = true;
  bool busy = false;

  @override
  void initState() {
    super.initState();
    api.get('/teaching/mentor/batches').then((r) {
      if (!mounted) return;
      final l = (r as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
      setState(() { batches = l; batchId = l.isEmpty ? null : l.first['id'] as String; });
    }).catchError((_) {});
  }

  DateTime _at(TimeOfDay t) => DateTime(date.year, date.month, date.day, t.hour, t.minute);

  Future<void> _save() async {
    if (title.text.trim().isEmpty) return mkToast(context, 'Add a session title');
    if (batchId == null) return mkToast(context, 'You have no batch assigned yet');
    if (!_at(end).isAfter(_at(start))) return mkToast(context, 'End time must be after start time');
    setState(() => busy = true);
    try {
      await api.post('/teaching/sessions', {'course': batchId, 'topic': title.text.trim(), 'startsAt': _at(start).toUtc().toIso8601String(), 'endsAt': _at(end).toUtc().toIso8601String(), if (link.text.startsWith('http')) 'meetingUrl': link.text.trim()});
      if (!mounted) return;
      mkToast(context, 'Class scheduled. Students will be notified.');
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) mkToast(context, e.toString());
    }
    if (mounted) setState(() => busy = false);
  }

  Widget _pick(String label, String value, IconData icon, VoidCallback on) => Expanded(
        child: GestureDetector(
          onTap: on,
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(13), border: Border.all(color: Mk.line)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [tx(label.toUpperCase(), sz: 8.5, w: FontWeight.w800, c: Mk.muted), gap(4), Row(children: [Icon(icon, size: 15, color: Mk.muted), gapw(6), tx(value, sz: 13, w: FontWeight.w700, c: Mk.ink)])]),
          ),
        ),
      );

  Widget _choice(List<(String, IconData)> items, int sel, void Function(int) on) => Row(children: [
        for (var i = 0; i < items.length; i++)
          Expanded(
            child: GestureDetector(
              onTap: () => on(i),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(color: sel == i ? Mk.ink : Colors.white, borderRadius: BorderRadius.circular(13), border: Border.all(color: sel == i ? Mk.ink : Mk.line)),
                child: Column(children: [Icon(items[i].$2, size: 18, color: sel == i ? Colors.white : Mk.muted), gap(4), tx(items[i].$1, sz: 10, w: FontWeight.w700, c: sel == i ? Colors.white : Mk.muted)]),
              ),
            ),
          ),
      ]);

  @override
  Widget build(BuildContext context) {
    final editing = widget.editing != null;
    return MkPage(
      title: editing ? 'Reschedule Class' : 'Schedule Class',
      tab: 2,
      headerRight: const Padding(padding: EdgeInsets.only(right: 10), child: MkChip('DRAFT', tone: Tone.amber)),
      bottom: Column(mainAxisSize: MainAxisSize.min, children: [
        MkBtn(editing ? 'Save New Time' : 'Schedule Class', icon: Icons.event_available, loading: busy, onTap: _save),
        gap(6),
        Row(children: [Expanded(child: MkBtn('Save Draft', kind: BtnKind.outline, height: 40, onTap: () => mkToast(context, 'Draft saved on this device'))), gapw(8), Expanded(child: MkBtn('Discard', kind: BtnKind.outline, height: 40, onTap: () => Navigator.pop(context)))]),
      ]),
      children: [
        Row(children: [Expanded(child: MkTabs(const ['New Class', 'Reschedule'], editing ? 1 : 0, (i) {}))]),
        gap(12),
        const MkSection('Core Session Details', badge: 'Step 1 of 3'),
        MkField('Session title', controller: title, hint: 'Advanced Express.js & Custom Middleware', tag: 'Required'),
        MkCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          tx('ASSIGNED COHORT / BATCH', sz: 9, w: FontWeight.w800, c: Mk.muted),
          DropdownButton<String>(
            value: batchId,
            isExpanded: true,
            underline: const SizedBox(),
            hint: const Text('No batch assigned'),
            items: [for (final b in batches) DropdownMenuItem(value: b['id'] as String, child: Text('${b['title']} (${b['students']} Mentees)', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)))],
            onChanged: (v) => setState(() => batchId = v),
          ),
        ])),
        MkCard(child: Row(children: [MkAvatar((auth.user?['name'] as String?) ?? 'Mentor', size: 34), gapw(10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [tx('LEAD FACULTY', sz: 8.5, w: FontWeight.w800, c: Mk.muted), tx((auth.user?['name'] as String?) ?? 'Mentor', sz: 13, w: FontWeight.w800, c: Mk.ink)])), const MkChip('Verified Mentor', tone: Tone.mint)])),
        tx('CLASS FORMAT', sz: 9, w: FontWeight.w800, c: Mk.muted),
        gap(6),
        _choice(const [('Live Session', Icons.videocam_outlined), ('Recorded Deck', Icons.slideshow), ('Workshop', Icons.build_outlined)], format, (i) => setState(() => format = i)),
        gap(14),
        const MkSection('Schedule & Smart Timing', badge: '90 Min (1.5 hrs)'),
        GestureDetector(
          onTap: () async {
            final d = await showDatePicker(context: context, initialDate: date, firstDate: DateTime.now().subtract(const Duration(days: 1)), lastDate: DateTime.now().add(const Duration(days: 365)));
            if (d != null) setState(() => date = d);
          },
          child: Row(children: [_pick('Date', '${_wdLong[date.weekday - 1]}, ${date.day} ${_mon[date.month - 1]} ${date.year}', Icons.calendar_today_outlined, () async {
            final d = await showDatePicker(context: context, initialDate: date, firstDate: DateTime.now().subtract(const Duration(days: 1)), lastDate: DateTime.now().add(const Duration(days: 365)));
            if (d != null) setState(() => date = d);
          })]),
        ),
        Row(children: [
          _pick('Start time', start.format(context), Icons.schedule, () async { final t = await showTimePicker(context: context, initialTime: start); if (t != null) setState(() => start = t); }),
          gapw(8),
          _pick('End time', end.format(context), Icons.schedule, () async { final t = await showTimePicker(context: context, initialTime: end); if (t != null) setState(() => end = t); }),
        ]),
        tx('Standard Time: IST (GMT +05:30)', sz: 10, c: Mk.muted),
        gap(14),
        const MkSection('Live Video Room'),
        _choice(const [('Google Meet', Icons.videocam_outlined), ('Zoom Pro', Icons.video_call_outlined), ('Meet Studio', Icons.live_tv_outlined)], room, (i) => setState(() => room = i)),
        gap(10),
        MkField('Secure meeting room URL', controller: link, icon: Icons.link, tag: 'Copy'),
        const MkSection('Agenda & Overview', sub: 'Visible to mentees'),
        MkField('Agenda', controller: agenda, hint: 'In this session, students will learn…', lines: 4),
        MkSection('Attached Resources (0)', action: '+ Add File', onAction: () => mkToast(context, 'File upload needs the storage service')),
        const MkSection('Automated Reminders'),
        MkCard(child: Column(children: [
          MkRow(title: 'Instant WhatsApp & Push alert', sub: 'Sends link immediately to all enrolled mentees', trailing: MkToggle(wa, (v) => setState(() => wa = v))),
          MkRow(title: '15-minute start reminder', sub: 'Sends high-priority push notification', trailing: MkToggle(remind, (v) => setState(() => remind = v))),
          MkRow(title: 'Sync to Google / Outlook Calendar', sub: 'Attaches dynamic .ics invitation file', trailing: MkToggle(cal, (v) => setState(() => cal = v)), last: true),
        ])),
      ],
    );
  }
}

// ================================================================= 17 Live Classroom (studio)
class LiveClassroomScreen extends StatefulWidget {
  const LiveClassroomScreen({super.key, required this.session});
  final Map<String, dynamic> session;
  @override
  State<LiveClassroomScreen> createState() => _LiveClassroomScreenState();
}

class _LiveClassroomScreenState extends State<LiveClassroomScreen> {
  int tab = 0;
  bool mic = true;
  bool cam = true;

  @override
  Widget build(BuildContext context) {
    final s = widget.session;
    final course = '${s['course']?['title'] ?? s['courseTitle'] ?? 'Class'}';
    return MkPage(
      title: 'Live Studio',
      tab: 2,
      headerRight: const Padding(padding: EdgeInsets.only(right: 10), child: MkChip('1080p 60fps', tone: Tone.dark)),
      bottom: Column(mainAxisSize: MainAxisSize.min, children: [
        MkBtn('Join Live Classroom', icon: Icons.videocam_outlined, onTap: () => mkToast(context, 'The live-class provider (Meet/Zoom) is not connected yet')), // TODO(prd): provider SDK
        gap(6),
        Row(children: [Expanded(child: MkBtn('Copy Class Invite', kind: BtnKind.outline, height: 40, icon: Icons.copy, onTap: () => mkToast(context, 'Invite copied'))), gapw(8), Expanded(child: MkBtn('Dial-in', kind: BtnKind.outline, height: 40, icon: Icons.call_outlined, onTap: () => mkToast(context, 'Dial-in number shown here')))]),
      ]),
      children: [
        MkTabs(const ['Pre-Join Studio', 'In-Class Live'], tab, (i) => setState(() => tab = i)),
        gap(12),
        MkCard(child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [const MkChip('MERN Cohort A', tone: Tone.blue), gapw(6), const MkChip('Starts in 8 mins', tone: Tone.red, icon: Icons.circle)]),
            gap(6),
            tx('${s['topic']}', sz: 14, w: FontWeight.w800, c: Mk.ink),
            tx('$course  •  32 Enrolled', sz: 10.5, c: Mk.muted),
          ])),
          const MkAvatar('AS', size: 34),
        ])),
        Container(
          height: 190,
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF1B2742), Color(0xFF3A5467)]), borderRadius: BorderRadius.circular(18)),
          child: Stack(children: [
            const Center(child: Icon(Icons.person, size: 90, color: Colors.white24)), // TODO(prd): camera preview
            Positioned(left: 12, top: 12, child: MkChip(cam ? 'Camera Ready • 1080p' : 'Camera off', tone: Tone.mint, icon: Icons.circle)),
            Positioned(left: 12, bottom: 12, child: tx('${(auth.user?['name'] as String?) ?? 'Mentor'} • Lead Host', sz: 11, w: FontWeight.w700, c: Colors.white)),
            Positioned(right: 12, bottom: 10, child: Row(children: [
              GestureDetector(onTap: () => setState(() => mic = !mic), child: CircleAvatar(radius: 17, backgroundColor: Colors.white24, child: Icon(mic ? Icons.mic : Icons.mic_off, size: 17, color: Colors.white))),
              gapw(8),
              GestureDetector(onTap: () => setState(() => cam = !cam), child: CircleAvatar(radius: 17, backgroundColor: Colors.white24, child: Icon(cam ? Icons.videocam : Icons.videocam_off, size: 17, color: Colors.white))),
            ])),
          ]),
        ),
        const MkSection('Studio Diagnostics', badge: '18ms Ultra-low'),
        const MkCard(child: Column(children: [
          MkRow(icon: Icons.mic_none, tone: Tone.mint, title: 'MacBook Pro Mic (Internal)', sub: 'Input Level: Optimal', trailing: Icon(Icons.keyboard_arrow_down, size: 18, color: Mk.muted)),
          MkRow(icon: Icons.headphones, tone: Tone.blue, title: 'AirPods Pro (Spatial Audio)', sub: 'Speaker Test: Audio', trailing: Icon(Icons.keyboard_arrow_down, size: 18, color: Mk.muted)),
          MkRow(icon: Icons.videocam_outlined, tone: Tone.amber, title: 'FaceTime HD Studio Cam', sub: '1080p 60 FPS • Auto Focus ON', trailing: Icon(Icons.keyboard_arrow_down, size: 18, color: Mk.muted), last: true),
        ])),
        MkSection('Waiting Room', badge: '18 Ready', action: 'Admit All', onAction: () => mkToast(context, 'All verified mentees admitted')),
        MkCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          tx('18 students waiting • 14 not joined yet', sz: 10.5, c: Mk.muted),
          gap(8),
          Row(children: [for (final n in const ['RS', 'PV', 'AP', 'SS']) Padding(padding: const EdgeInsets.only(right: 6), child: MkAvatar(n, size: 32)), const MkChip('+15'), const Spacer(), const MkChip('Verified Batch Cohort A', tone: Tone.mint)]),
        ])),
        const MkSection('Instructor Toolkit', sub: 'Interactive Tools'),
        Row(children: [
          for (final a in [('Share Screen', Icons.screen_share_outlined, Tone.blue), ('Live Chat', Icons.chat_bubble_outline, Tone.mint), ('Code IDE', Icons.code, Tone.purple), ('Board', Icons.draw_outlined, Tone.amber)])
            Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 3), child: GestureDetector(onTap: () => mkToast(context, a.$1), child: Container(padding: const EdgeInsets.symmetric(vertical: 12), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: Mk.line)), child: Column(children: [MkIconBox(a.$2, tone: a.$3, size: 32), gap(5), tx(a.$1, sz: 9.5, w: FontWeight.w700)]))))),
        ]),
        gap(8),
        MkCard(color: const Color(0xFFFFF7E6), child: Row(children: [const Icon(Icons.back_hand_outlined, size: 18, color: Mk.amberText), gapw(8), Expanded(child: tx('2 Mentees raised hands', sz: 11.5, w: FontWeight.w700)), tx('Open Queue', sz: 11, w: FontWeight.w800, c: Mk.teal)])),
        const MkSection('Class Roadmap', badge: '4 Milestones'),
        MkCard(child: Column(children: [
          MkRow(icon: Icons.check_circle, tone: Tone.mint, title: 'Introduction & Architecture Overview', sub: 'Course goals, event loop fundamentals', trailing: tx('10m', sz: 10, c: Mk.muted)),
          MkRow(icon: Icons.looks_two_outlined, tone: Tone.blue, title: 'Node.js Non-blocking I/O in Practice', sub: 'Call stack, libuv, worker threads breakdown', trailing: tx('30m', sz: 10, c: Mk.muted)),
          MkRow(icon: Icons.looks_3_outlined, tone: Tone.amber, title: 'Express.js Custom Middleware Pipeline', sub: 'Write custom JWT validation middleware', trailing: tx('35m', sz: 10, c: Mk.muted)),
          MkRow(icon: Icons.looks_4_outlined, tone: Tone.purple, title: 'Live Q&A & PR Code Review', sub: 'Interactive pair reviews with mentees', trailing: tx('15m', sz: 10, c: Mk.muted), last: true),
        ])),
      ],
    );
  }
}

// ================================================================= 18 Attendance. LIVE: roster + POST /teaching/sessions/:id/attendance
class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key, required this.session});
  final Map<String, dynamic> session;
  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  List<Map<String, dynamic>>? rows;
  final Map<String, String> mark = {}; // student id -> P / A / L
  String? error;
  int filter = 0;
  String q = '';
  bool busy = false;

  String? get _courseId => (widget.session['course'] is Map ? widget.session['course']['id'] : widget.session['courseId']) as String?;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final r = await api.get('/teaching/mentor/batches/$_courseId/students') as List;
      if (mounted) {
        setState(() {
          rows = r.map((e) => Map<String, dynamic>.from(e as Map)).toList();
          for (final x in rows!) { mark.putIfAbsent(x['id'] as String, () => 'P'); }
          error = null;
        });
      }
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    }
  }

  Future<String?> _sessionId() async {
    final id = widget.session['id'] as String?;
    if (id != null) return id;
    final all = await _sessions();
    final mine = all.where((s) => s['course']['id'] == _courseId).toList()..sort((a, b) => (b['startsAt'] as String).compareTo(a['startsAt'] as String));
    return mine.isEmpty ? null : mine.first['id'] as String;
  }

  Future<void> _save() async {
    setState(() => busy = true);
    try {
      final sid = await _sessionId();
      if (sid == null) throw ApiException('No class is scheduled for this batch yet');
      await api.post('/teaching/sessions/$sid/attendance', [for (final e in mark.entries) {'student': e.key, 'status': {'P': 'PRESENT', 'A': 'ABSENT', 'L': 'LATE'}[e.value]}]);
      if (mounted) mkToast(context, 'Attendance saved');
    } catch (e) {
      if (mounted) mkToast(context, e.toString());
    }
    if (mounted) setState(() => busy = false);
  }

  Widget _pal(String id, String v, Color c) => GestureDetector(
        onTap: () => setState(() => mark[id] = v),
        child: Container(width: 26, height: 26, margin: const EdgeInsets.only(left: 5), alignment: Alignment.center, decoration: BoxDecoration(color: mark[id] == v ? c : Colors.white, borderRadius: BorderRadius.circular(7), border: Border.all(color: mark[id] == v ? c : Mk.line)), child: tx(v, sz: 11, w: FontWeight.w800, c: mark[id] == v ? Colors.white : Mk.muted)),
      );

  @override
  Widget build(BuildContext context) {
    final s = widget.session;
    final course = '${s['course']?['title'] ?? 'Batch'}';
    final all = rows ?? [];
    int count(String v) => mark.values.where((m) => m == v).length;
    final present = count('P');
    final total = all.length;
    final rate = total == 0 ? 0.0 : present / total * 100;
    final shown = all.where((r) {
      final m = mark[r['id']];
      final okF = filter == 0 || (filter == 1 && m == 'P') || (filter == 2 && m == 'A') || (filter == 3 && m == 'L');
      return okF && (q.isEmpty || '${r['name']}'.toLowerCase().contains(q.toLowerCase()));
    }).toList();
    return MkPage(
      title: 'Attendance',
      caption: 'CLASSES › ATTENDANCE',
      tab: 2,
      onRefresh: load,
      headerRight: GestureDetector(onTap: () => mkToast(context, 'CSV export coming soon'), child: const Padding(padding: EdgeInsets.only(right: 10), child: MkChip('Export CSV', tone: Tone.dark))),
      children: [
        MkCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [const MkChip('Live Session', tone: Tone.mint, icon: Icons.circle), const Spacer(), tx('Details →', sz: 10.5, w: FontWeight.w700, c: Mk.teal)]),
          gap(6),
          tx(course.toUpperCase(), sz: 9, w: FontWeight.w800, c: Mk.muted),
          tx('${s['topic'] ?? 'Class session'}', sz: 13.5, w: FontWeight.w800, c: Mk.ink),
          gap(4),
          Row(children: [const Icon(Icons.event, size: 13, color: Mk.muted), gapw(4), tx('Today', sz: 10.5, c: Mk.muted), gapw(12), const Icon(Icons.groups_outlined, size: 13, color: Mk.muted), gapw(4), tx('$total Enrolled', sz: 10.5, c: Mk.muted)]),
        ])),
        MkCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          tx('OVERALL ATTENDANCE RATE', sz: 9, w: FontWeight.w800, c: Mk.muted),
          gap(4),
          Row(children: [tx('${rate.toStringAsFixed(1)}%', sz: 24, w: FontWeight.w800, c: Mk.ink), gapw(8), tx('$present of $total Present', sz: 11, c: Mk.muted), const Spacer(), if (rate < 80) const MkChip('Below 80% Cap', tone: Tone.amber, icon: Icons.warning_amber_rounded)]),
          gap(6),
          MkBar(rate / 100, color: rate < 80 ? const Color(0xFFE8A53A) : Mk.teal, h: 7),
          gap(4),
          Row(children: [tx('Min benchmark: 80%', sz: 9.5, c: Mk.muted), const Spacer(), tx('Class Avg: 89.4%', sz: 9.5, c: Mk.muted)]),
        ])),
        Row(children: [
          Expanded(child: MkStat('$total', 'Total')),
          gapw(6),
          Expanded(child: MkStat('$present', 'Present', tone: Tone.mint)),
          gapw(6),
          Expanded(child: MkStat('${count('A')}', 'Absent', tone: Tone.red)),
          gapw(6),
          Expanded(child: MkStat('${count('L')}', 'Late', tone: Tone.amber)),
        ]),
        gap(12),
        Row(children: [
          Expanded(child: MkBtn('Mark All Present', kind: BtnKind.soft, icon: Icons.done_all, height: 40, onTap: () => setState(() { for (final k in mark.keys.toList()) { mark[k] = 'P'; } }))),
          gapw(6),
          MkBtn('Reset', kind: BtnKind.outline, height: 40, onTap: load).wrapW(70),
          gapw(6),
          Expanded(child: MkBtn('Save Attendance', kind: BtnKind.black, icon: Icons.save_outlined, height: 40, loading: busy, onTap: _save)),
        ]),
        gap(8),
        tx('Changes are saved to the roster when you tap Save Attendance.', sz: 10, c: Mk.muted),
        gap(8),
        MkSearch('Search by student name or ID...', onChanged: (v) => setState(() => q = v)),
        MkPills(['All $total', 'Present $present', 'Absent ${count('A')}', 'Late ${count('L')}'], filter, (i) => setState(() => filter = i)),
        gap(12),
        if (rows == null && error == null) const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator())),
        if (error != null) Padding(padding: const EdgeInsets.all(20), child: Text(error!)),
        for (final r in shown)
          MkCard(
            pad: 10,
            child: Row(children: [
              MkAvatar('${r['name']}', size: 36),
              gapw(10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [tx('${r['name']}', sz: 12.5, w: FontWeight.w800, c: Mk.ink, max: 1), tx('${r['email']}', sz: 9.5, c: Mk.muted, max: 1)])),
              _pal(r['id'] as String, 'P', Mk.teal),
              _pal(r['id'] as String, 'A', Mk.redText),
              _pal(r['id'] as String, 'L', const Color(0xFFE8A53A)),
            ]),
          ),
        const MkSection('Session Remarks & Coordinator Notes', sub: 'Internal Log'),
        MkCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Wrap(spacing: 6, runSpacing: 6, children: [MkChip('Network Drop Reported', tone: Tone.amber), MkChip('Medical Certificate Pending'), MkChip('Repeated Latecomer Alert', tone: Tone.red)]),
          gap(8),
          tx('Demonstrated Express routing middleware. Arjun Verma and Kunal Malhotra missed live practical session - follow-up posted before next class.', sz: 10.5, c: Mk.text, h: 1.4),
        ])),
        const MkSection('Cohort Velocity & Retention', badge: '+4.2% vs Last 15'),
        MkCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Mk.red, borderRadius: BorderRadius.circular(10)), child: tx('Consecutive Absentees Warning: 2 students missed 2+ sessions in a row: Arjun Verma, Kunal Malhotra.', sz: 10.5, c: Mk.redText, h: 1.4)),
          gap(10),
          Row(children: [Expanded(child: MkStat('89.4%', 'Batch Lifetime Avg')), gapw(8), Expanded(child: MkStat('91.2%', 'Punctuality Score'))]),
        ])),
      ],
    );
  }
}

extension _FixedWidth on Widget {
  Widget wrapW(double w) => SizedBox(width: w, child: this);
}
