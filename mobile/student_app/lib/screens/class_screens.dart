import 'dart:async';
import 'package:flutter/material.dart';
import '../app/services.dart';
import '../app/theme.dart';
import '../ui/kit.dart';
import '../widgets/common.dart';

Future<List<Map<String, dynamic>>> fetchSessions() async {
  final r = await api.get('/teaching/sessions') as List;
  return r.map((e) => Map<String, dynamic>.from(e as Map)).toList();
}

// 27 / 34 Live Classes (also the Classes tab). LIVE data: GET /teaching/sessions
class LiveClassesScreen extends StatefulWidget {
  const LiveClassesScreen({super.key, this.embedded = false});
  final bool embedded;
  @override
  State<LiveClassesScreen> createState() => _LiveClassesScreenState();
}

class _LiveClassesScreenState extends State<LiveClassesScreen> {
  List<Map<String, dynamic>>? items;
  String? error;
  int tab = 0;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final r = await fetchSessions();
      if (mounted) setState(() { items = r; error = null; });
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    }
  }

  bool _up(Map<String, dynamic> s) => DateTime.parse(s['endsAt'] as String).isAfter(DateTime.now());

  Widget _tile(Map<String, dynamic> s) {
    final st = DateTime.parse(s['startsAt'] as String).toLocal();
    final en = DateTime.parse(s['endsAt'] as String).toLocal();
    final now = DateTime.now();
    final live = now.isAfter(st) && now.isBefore(en);
    final upcoming = now.isBefore(st);
    return Tile(
      title: '${s['topic']}',
      sub: '${s['course']['title']}\n${fmtDay(st)} • ${fmtTime(st)} - ${fmtTime(en)}',
      icon: Icons.videocam_rounded,
      tags: live ? ['Live now'] : [],
      onTap: () => go(context, ClassDetailsScreen(session: s)),
      trailing: live
          ? Mini('Join', () => go(context, ClassDetailsScreen(session: s)))
          : upcoming
              ? Mini('Remind', () => toast(context, 'Reminder set'), outlined: true)
              : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final up = (items ?? []).where(_up).toList();
    final past = (items ?? []).where((s) => !_up(s)).toList();
    final shown = tab == 0 ? up : past;
    return Pg(
      'Live Classes',
      back: !widget.embedded,
      actions: [IconButton(icon: const Icon(Icons.calendar_month_outlined), onPressed: () => go(context, const CalendarScreen()))],
      body: Column(children: [
        if (widget.embedded)
          LinkRow([
            ('Calendar', Icons.calendar_month_outlined, () => go(context, const CalendarScreen())),
            ('Recordings', Icons.play_circle_outline, () => go(context, const RecordingsScreen())),
            ('Attendance', Icons.fact_check_outlined, () => go(context, const AttendanceScreen())),
            ('Feedback', Icons.star_border, () => go(context, const FeedbackScreen())),
          ]),
        const SizedBox(height: 6),
        PillTabs(['Upcoming (${up.length})', 'Past (${past.length})'], tab, (i) => setState(() => tab = i)),
        const SizedBox(height: 8),
        Expanded(
          child: RefreshIndicator(
            onRefresh: load,
            child: items == null
                ? ListView(children: [Padding(padding: const EdgeInsets.all(40), child: Center(child: error != null ? Text(error!) : const CircularProgressIndicator()))])
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    children: shown.isEmpty ? [const Padding(padding: EdgeInsets.all(40), child: Center(child: Text('No classes here yet')))] : [for (final s in shown) _tile(s)],
                  ),
          ),
        ),
      ]),
    );
  }
}

// 28 / 35 Calendar
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});
  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  static const _months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
  DateTime month = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime sel = DateTime.now();
  List<Map<String, dynamic>> items = [];

  @override
  void initState() {
    super.initState();
    fetchSessions().then((r) { if (mounted) setState(() => items = r); }).catchError((_) {});
  }

  bool _same(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;
  List<Map<String, dynamic>> _on(DateTime d) => items.where((s) => _same(DateTime.parse(s['startsAt'] as String).toLocal(), d)).toList();

  @override
  Widget build(BuildContext context) {
    final lead = DateTime(month.year, month.month, 1).weekday % 7;
    final days = DateTime(month.year, month.month + 1, 0).day;
    final today = _on(sel);
    return Pg(
      'Calendar',
      body: Lst([
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          IconButton(icon: const Icon(Icons.chevron_left), onPressed: () => setState(() => month = DateTime(month.year, month.month - 1))),
          Text('${_months[month.month - 1]} ${month.year}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          IconButton(icon: const Icon(Icons.chevron_right), onPressed: () => setState(() => month = DateTime(month.year, month.month + 1))),
        ]),
        Row(children: [for (final d in ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']) Expanded(child: Center(child: Text(d, style: const TextStyle(fontSize: 11, color: AppColors.muted))))]),
        const SizedBox(height: 6),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (var i = 0; i < lead; i++) const SizedBox(),
            for (var d = 1; d <= days; d++)
              GestureDetector(
                onTap: () => setState(() => sel = DateTime(month.year, month.month, d)),
                child: Container(
                  margin: const EdgeInsets.all(3),
                  decoration: BoxDecoration(shape: BoxShape.circle, color: _same(sel, DateTime(month.year, month.month, d)) ? AppColors.teal : null),
                  alignment: Alignment.center,
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text('$d', style: TextStyle(fontWeight: FontWeight.w600, color: _same(sel, DateTime(month.year, month.month, d)) ? Colors.white : AppColors.navy)),
                    if (_on(DateTime(month.year, month.month, d)).isNotEmpty) Container(width: 5, height: 5, decoration: BoxDecoration(shape: BoxShape.circle, color: _same(sel, DateTime(month.year, month.month, d)) ? Colors.white : AppColors.teal)),
                  ]),
                ),
              ),
          ],
        ),
        H("${fmtDay(sel) == 'Today' ? "Today's" : fmtDay(sel)} Classes"),
        if (today.isEmpty) const Padding(padding: EdgeInsets.all(16), child: Text('No classes on this day', style: TextStyle(color: AppColors.muted))),
        for (final s in today)
          Tile(
            title: '${s['topic']}',
            sub: '${fmtTime(DateTime.parse(s['startsAt'] as String).toLocal())} • ${s['course']['title']}',
            icon: Icons.videocam_rounded,
            trailing: Mini('Join', () => go(context, ClassDetailsScreen(session: s))),
          ),
      ]),
    );
  }
}

// 36 Class Details
class ClassDetailsScreen extends StatelessWidget {
  const ClassDetailsScreen({super.key, required this.session});
  final Map<String, dynamic> session;
  @override
  Widget build(BuildContext context) {
    final st = DateTime.parse(session['startsAt'] as String).toLocal();
    final en = DateTime.parse(session['endsAt'] as String).toLocal();
    return Pg(
      'Class Details',
      bottom: PrimaryButton(label: 'Join Class', onPressed: () => go(context, LiveClassroomScreen(topic: '${session['topic']}'))),
      body: Lst([
        Container(
          height: 160,
          decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF12306B), Color(0xFF3F8797)]), borderRadius: BorderRadius.circular(16)),
          child: const Center(child: Icon(Icons.play_circle_fill_rounded, color: Colors.white, size: 54)),
        ),
        const SizedBox(height: 12),
        Text('${session['topic']}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        Wrap(spacing: 10, children: [const Tag('Live Class'), Text('${fmtDay(st)} • ${fmtTime(st)} - ${fmtTime(en)}', style: const TextStyle(fontSize: 12, color: AppColors.muted))]),
        const H('About this class'),
        Text('Part of ${session['course']['title']}. Join the live session to learn with your mentor and ask questions in chat.', style: const TextStyle(color: AppColors.muted, height: 1.4)),
        const H('Instructor'),
        const Tile(title: 'Your Mentor', sub: 'Senior mentor • WeIntern', icon: Icons.person_outline), // TODO(prd): mentor profile from API
      ]),
    );
  }
}

// 37 Live Classroom (video provider SDK is not connected: this is the interface)
class LiveClassroomScreen extends StatefulWidget {
  const LiveClassroomScreen({super.key, required this.topic});
  final String topic;
  @override
  State<LiveClassroomScreen> createState() => _LiveClassroomScreenState();
}

class _LiveClassroomScreenState extends State<LiveClassroomScreen> {
  Timer? _t;
  int secs = 0;
  bool mic = true, cam = true, tabChat = true;
  final msg = TextEditingController();
  final chat = <(String, String)>[('Amit Verma', 'Great explanation!'), ('Rohit Singh', "It's very clear now."), ('Priya Sharma', 'Can you explain the next topic?')];

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 1), (_) => setState(() => secs++));
  }

  @override
  void dispose() {
    _t?.cancel();
    msg.dispose();
    super.dispose();
  }

  String get _clock => '${(secs ~/ 3600).toString().padLeft(2, '0')}:${((secs % 3600) ~/ 60).toString().padLeft(2, '0')}:${(secs % 60).toString().padLeft(2, '0')}';

  Widget _ctl(IconData i, bool on, VoidCallback f, {Color? bg}) => GestureDetector(
        onTap: f,
        child: Container(width: 46, height: 46, decoration: BoxDecoration(shape: BoxShape.circle, color: bg ?? (on ? AppColors.tint : const Color(0xFFE8ECEF))), child: Icon(i, color: bg != null ? Colors.white : AppColors.tealDark)),
      );

  @override
  Widget build(BuildContext context) => Pg(
        'Live Classroom',
        body: Column(children: [
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            height: 190,
            decoration: BoxDecoration(color: const Color(0xFF0F1F3C), borderRadius: BorderRadius.circular(14)),
            child: Stack(children: [
              const Center(child: Icon(Icons.person, size: 72, color: Colors.white24)), // TODO(prd): live-class provider video view
              Positioned(left: 10, top: 10, child: Text(_clock, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700))),
              Positioned(right: 10, top: 10, child: Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), color: kRed, child: const Text('Live', style: TextStyle(color: Colors.white, fontSize: 11)))),
              Positioned(left: 10, bottom: 10, child: Text(widget.topic, style: const TextStyle(color: Colors.white70))),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              _ctl(mic ? Icons.mic : Icons.mic_off, mic, () => setState(() => mic = !mic)),
              const SizedBox(width: 14),
              _ctl(cam ? Icons.videocam : Icons.videocam_off, cam, () => setState(() => cam = !cam)),
              const SizedBox(width: 14),
              _ctl(Icons.screen_share_outlined, true, () => toast(context, 'Screen sharing needs the live-class provider')),
              const SizedBox(width: 14),
              _ctl(Icons.call_end, true, () => Navigator.pop(context), bg: kRed),
            ]),
          ),
          PillTabs(const ['Chat', 'Participants'], tabChat ? 0 : 1, (i) => setState(() => tabChat = i == 0)),
          Expanded(
            child: tabChat
                ? Column(children: [
                    Expanded(child: Lst([for (final m in chat) Tile(title: m.$1, sub: m.$2, icon: Icons.person_outline)])),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                      child: Row(children: [
                        Expanded(child: Field(msg, 'Type a message...')),
                        IconButton(icon: const Icon(Icons.send, color: AppColors.teal), onPressed: () { if (msg.text.trim().isNotEmpty) setState(() { chat.add(('You', msg.text.trim())); msg.clear(); }); }),
                      ]),
                    ),
                  ])
                : Lst(const [Tile(title: 'Mentor (Host)', icon: Icons.school_outlined), Tile(title: 'Amit Verma', icon: Icons.person_outline), Tile(title: 'Rohit Singh', icon: Icons.person_outline), Tile(title: 'You', icon: Icons.person_outline)]),
          ),
        ]),
      );
}

// 29 / 39 Class Recordings (demo)
class RecordingsScreen extends StatefulWidget {
  const RecordingsScreen({super.key});
  @override
  State<RecordingsScreen> createState() => _RecordingsScreenState();
}

class _RecordingsScreenState extends State<RecordingsScreen> {
  int tab = 0;
  static const _tabs = ['All (12)', 'Completed (8)', 'In Progress (4)'];
  static const _r = [
    ('React.js Fundamentals', '12 Nov • 1h 25m', 1),
    ('JavaScript Advanced', '10 Nov • 1h 46m', 0),
    ('UI/UX Design Principles', '08 Nov • 1h 32m', 1),
    ('Node.js & Express', '06 Nov • 2h 10m', 0),
    ('Database Management', '04 Nov • 1h 15m', 1),
  ];
  @override
  Widget build(BuildContext context) => Pg(
        'Class Recordings',
        body: Column(children: [
          PillTabs(_tabs, tab, (i) => setState(() => tab = i)),
          const SizedBox(height: 8),
          Expanded(
            child: Lst([
              for (final r in _r.where((r) => tab == 0 || (tab == 1 ? r.$3 == 1 : r.$3 == 0)))
                Tile(title: r.$1, sub: r.$2, icon: Icons.play_circle_fill, color: AppColors.tealDark, onTap: () => toast(context, 'Video player coming soon'), trailing: const Icon(Icons.download_rounded, color: AppColors.tealDark)),
            ]),
          ),
        ]),
      );
}

// 30 / 38 Attendance. LIVE: GET /student/attendance
class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});
  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  Map<String, dynamic>? d;
  String? error;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final r = await api.get('/student/attendance');
      if (mounted) setState(() { d = Map<String, dynamic>.from(r as Map); error = null; });
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final sum = (d?['summary'] as Map?) ?? {};
    final rows = ((d?['rows'] as List?) ?? []).cast<Map<String, dynamic>>();
    final pct = (sum['pct'] as int?) ?? 0;
    return Pg(
      'Attendance',
      body: RefreshIndicator(
        onRefresh: load,
        child: d == null
            ? ListView(children: [Padding(padding: const EdgeInsets.all(40), child: Center(child: error != null ? Text(error!) : const CircularProgressIndicator()))])
            : Lst([
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
                  child: Row(children: [
                    Ring(pct.toDouble(), size: 80),
                    const SizedBox(width: 16),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Overall Attendance', style: TextStyle(color: AppColors.muted)), Text('${(sum['present'] ?? 0) + (sum['late'] ?? 0)} / ${sum['total'] ?? 0} Classes', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800))])),
                    Tag(pct >= 75 ? 'Good' : 'Low', bg: pct >= 75 ? kMint : const Color(0xFFFBE3E3), fg: pct >= 75 ? kMintText : kRed),
                  ]),
                ),
                const SizedBox(height: 12),
                if (rows.isEmpty) const Padding(padding: EdgeInsets.all(30), child: Center(child: Text('No attendance marked yet'))),
                for (final r in rows)
                  Tile(
                    title: '${r['session']?['topic'] ?? 'Class'}',
                    sub: '${r['session']?['course']?['title'] ?? ''}',
                    icon: r['status'] == 'ABSENT' ? Icons.cancel : Icons.check_circle,
                    color: r['status'] == 'PRESENT' ? AppColors.teal : (r['status'] == 'LATE' ? kOrange : kRed),
                    trailing: Tag('${r['status']}'.toLowerCase(), bg: r['status'] == 'PRESENT' ? kMint : (r['status'] == 'LATE' ? const Color(0xFFFFEFD5) : const Color(0xFFFBE3E3)), fg: r['status'] == 'PRESENT' ? kMintText : (r['status'] == 'LATE' ? const Color(0xFF9A5B00) : kRed)),
                  ),
              ]),
      ),
    );
  }
}
// 40 Feedback
class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});
  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  int stars = 5;
  bool sent = false;
  final text = TextEditingController();
  static const _labels = ['', 'Poor', 'Fair', 'Good', 'Very good', 'Excellent'];
  @override
  Widget build(BuildContext context) => Pg(
        'Feedback',
        bottom: sent ? null : PrimaryButton(label: 'Submit', onPressed: () => setState(() => sent = true)), // TODO(prd): POST feedback
        body: Lst([
          if (sent)
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(color: kMint, borderRadius: BorderRadius.circular(14)),
              child: const Column(children: [Icon(Icons.check_circle, color: kMintText, size: 40), SizedBox(height: 6), Text('Thank you!', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17)), Text('Your feedback has been submitted successfully.')]),
            ),
          const H('Rate this class'),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [for (var i = 1; i <= 5; i++) IconButton(iconSize: 34, onPressed: sent ? null : () => setState(() => stars = i), icon: Icon(i <= stars ? Icons.star : Icons.star_border, color: kOrange))]),
          Center(child: Text(_labels[stars], style: const TextStyle(color: AppColors.muted))),
          const H('Share your feedback (Optional)'),
          Field(text, 'Tell us how the session was...', lines: 4),
        ]),
      );
}
