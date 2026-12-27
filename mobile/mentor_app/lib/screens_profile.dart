import 'package:flutter/material.dart';
import 'package:weintern_core/weintern_core.dart';
import 'mk.dart';
import 'screens_batches.dart';
import 'screens_classes.dart';
import 'screens_tasks.dart';
import 'services.dart';

// ================================================================= 23 Notifications. LIVE: GET /notifications
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<Map<String, dynamic>>? items;
  String? error;
  int filter = 0;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final r = await api.get('/notifications') as List;
      if (mounted) setState(() { items = r.map((e) => Map<String, dynamic>.from(e as Map)).toList(); error = null; });
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    }
  }

  (IconData, Tone) _look(String k) => switch (k) {
        'batch' => (Icons.groups_rounded, Tone.dark),
        'class' => (Icons.videocam_outlined, Tone.mint),
        'submission' => (Icons.rate_review_outlined, Tone.blue),
        'enroll' => (Icons.person_add_alt_1_outlined, Tone.purple),
        'verification' => (Icons.verified_outlined, Tone.mint),
        _ => (Icons.notifications_none, Tone.grey),
      };

  Future<void> _open(Map<String, dynamic> n) async {
    try { await api.patch('/notifications/${n['id']}/read', {}); } catch (_) {}
    if (mounted) setState(() => n['read'] = true);
    if (!mounted) return;
    switch ('${n['kind']}') {
      case 'batch':
      case 'enroll':
        mkGoTab(context, 1);
      case 'class':
        mkGoTab(context, 2);
      case 'submission':
        mkGoTab(context, 3);
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final all = items ?? [];
    final unread = all.where((n) => n['read'] != true).length;
    final shown = all.where((n) => filter == 0 || (filter == 1 && n['read'] != true) || (filter == 2 && ('${n['kind']}' == 'class')) || (filter == 3 && ('${n['kind']}' == 'submission'))).toList();
    return MkPage(
      title: 'Notifications',
      tab: 4,
      onRefresh: load,
      children: [
        Row(children: [tx('Activity Feed', sz: 17, w: FontWeight.w800, c: Mk.ink), gapw(8), if (unread > 0) MkChip('$unread New', tone: Tone.red), const Spacer(), GestureDetector(onTap: () async { try { await api.patch('/notifications/read-all', {}); } catch (_) {} load(); }, child: const MkChip('Mark Read', tone: Tone.dark, icon: Icons.done_all))]),
        gap(12),
        MkPills(['All (${all.length})', 'Unread ($unread)', 'Classes', 'Students'], filter, (i) => setState(() => filter = i)),
        gap(12),
        if (items == null && error == null) const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator())),
        if (error != null) Padding(padding: const EdgeInsets.all(20), child: Text(error!)),
        if (items != null && shown.isEmpty) Padding(padding: const EdgeInsets.all(30), child: Center(child: tx('Nothing here yet', c: Mk.muted))),
        for (final n in shown)
          MkCard(
            onTap: () => _open(n),
            color: n['read'] == true ? const Color(0xFFFAFBFC) : Colors.white,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                MkIconBox(_look('${n['kind']}').$1, tone: _look('${n['kind']}').$2, size: 34),
                gapw(10),
                Expanded(child: tx('${n['title']}', sz: 13, w: FontWeight.w800, c: Mk.ink)),
                tx(_ago(n['createdAt'] as String), sz: 9.5, c: Mk.muted),
                gapw(4),
                if (n['read'] != true) const Icon(Icons.circle, size: 8, color: Mk.teal),
              ]),
              gap(6),
              tx('${n['body']}', sz: 11, c: Mk.text, h: 1.4),
            ]),
          ),
      ],
    );
  }

  String _ago(String iso) {
    final d = DateTime.now().difference(DateTime.parse(iso));
    if (d.inMinutes < 1) return 'now';
    if (d.inMinutes < 60) return '${d.inMinutes}m ago';
    if (d.inHours < 24) return '${d.inHours}h ago';
    return '${d.inDays}d ago';
  }
}
// ================================================================= 24 Mentor Profile (tab). LIVE: name/email, batches and mentees
class MentorProfileScreen extends StatefulWidget {
  const MentorProfileScreen({super.key});
  @override
  State<MentorProfileScreen> createState() => _MentorProfileScreenState();
}

class _MentorProfileScreenState extends State<MentorProfileScreen> {
  Map<String, dynamic>? d;

  @override
  void initState() {
    super.initState();
    api.get('/teaching/mentor/dashboard').then((r) { if (mounted) setState(() => d = Map<String, dynamic>.from(r as Map)); }).catchError((_) {});
  }

  @override
  Widget build(BuildContext context) {
    final name = (auth.user?['name'] as String?) ?? 'Mentor';
    final email = (auth.user?['email'] as String?) ?? '';
    final batches = ((d?['batches'] as List?) ?? []).cast<Map<String, dynamic>>();
    return MkPage(
      title: 'Mentor Profile',
      back: false,
      headerRight: GestureDetector(onTap: () => mkGo(context, const SettingsScreen()), child: const Padding(padding: EdgeInsets.only(right: 12), child: Icon(Icons.settings_outlined, size: 22, color: Mk.ink))),
      children: [
        const Row(children: [MkChip('Verified Faculty', tone: Tone.mint, icon: Icons.verified), SizedBox(width: 6), MkChip('Tier-1 Mentor', tone: Tone.blue)]),
        gap(10),
        MkCard(child: Column(children: [
          Row(children: [
            MkAvatar(name, size: 56, bg: Mk.navy, fg: Colors.white),
            gapw(12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [tx(name, sz: 17, w: FontWeight.w800, c: Mk.ink), tx('MT-1024 • Full Stack Development Mentor', sz: 10.5, c: Mk.muted), gap(4), const MkChip('Active Faculty • Term 04', tone: Tone.mint, icon: Icons.circle)])),
            GestureDetector(onTap: () => mkGo(context, const EditProfileScreen()), child: const MkChip('Edit', tone: Tone.dark, icon: Icons.edit_outlined)),
          ]),
          gap(12),
          Row(children: [tx('Profile Score: Elite', sz: 11, w: FontWeight.w700), const Spacer(), tx('96%', sz: 11, w: FontWeight.w800, c: Mk.teal)]),
          gap(4),
          MkBar(0.96, h: 7),
          gap(4),
          tx('1 verification pending (Institutional Bio) • Complete', sz: 9.5, c: Mk.muted),
        ])),
        Row(children: [Expanded(child: MkStat('${(d?['activeBatches'] ?? 0).toString().padLeft(2, '0')}', 'Batches • Active', icon: Icons.layers_outlined, tone: Tone.mint)), gapw(8), Expanded(child: MkStat('${d?['totalStudents'] ?? 0}', 'Students • Total', icon: Icons.groups_outlined, tone: Tone.amber))]),
        gap(8),
        const Row(children: [Expanded(child: MkStat('85', 'Classes • Delivered', icon: Icons.videocam_outlined, tone: Tone.blue)), SizedBox(width: 8), Expanded(child: MkStat('240+', 'Reviewed • Tasks', icon: Icons.fact_check_outlined, tone: Tone.purple))]),
        gap(12),
        const MkSection('Professional Summary', sub: 'Faculty Docket'),
        MkCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          tx('Passionate Full Stack Engineer & Mentor with 2+ years of industry experience specializing in modern web architectures, distributed Node.js backends, and MERN ecosystems. Dedicated to nurturing the next generation of tech talent.', sz: 11, c: Mk.text, h: 1.45),
          gap(8),
          const MkRow(icon: Icons.work_outline, tone: Tone.blue, title: 'Industry Experience', sub: '2+ Years (ProdEng)'),
          const MkRow(icon: Icons.layers_outlined, tone: Tone.mint, title: 'Primary Focus', sub: 'MERN & API Architecture'),
          const MkRow(icon: Icons.verified_user_outlined, tone: Tone.amber, title: 'Cohort Status', sub: 'Active & Accepting Cohorts', last: true),
        ])),
        const MkSection('Performance Analytics', sub: 'Term-to-Date'),
        MkDark(pad: 16, child: Column(children: [
          Row(children: [const Icon(Icons.star_rounded, size: 34, color: Mk.amber), gapw(10), tx('4.9', sz: 28, w: FontWeight.w800, c: Colors.white), tx(' / 5.0', sz: 12, c: Colors.white60), const Spacer(), const MkChip('Top 5%', tone: Tone.mint)]),
          tx('Based on 112 student reviews', sz: 10, c: Colors.white60),
          gap(10),
          Row(children: [Expanded(child: MkGlass(child: Column(children: [tx('94.2%', sz: 14, w: FontWeight.w800, c: Colors.white), tx('Avg Attendance', sz: 8.5, c: Colors.white60)]))), gapw(6), Expanded(child: MkGlass(child: Column(children: [tx('< 24h', sz: 14, w: FontWeight.w800, c: Colors.white), tx('Grading SLA', sz: 8.5, c: Colors.white60)]))), gapw(6), Expanded(child: MkGlass(child: Column(children: [tx('98%', sz: 14, w: FontWeight.w800, c: Colors.white), tx('Punctuality', sz: 8.5, c: Colors.white60)])))]),
        ])),
        MkSection('Teaching Information', action: 'View All', onAction: () => mkGoTab(context, 1)),
        MkCard(child: Column(children: [
          for (var i = 0; i < batches.take(3).length; i++) MkRow(icon: Icons.layers_outlined, tone: Tone.blue, title: '${batches[i]['title']}', sub: '${batches[i]['students']} Mentees • Weekdays 10:00 AM', onTap: () => mkGo(context, BatchDetailsScreen(batch: batches[i], index: i))),
          if (batches.isEmpty) tx('No batches assigned yet', c: Mk.muted),
          MkRow(icon: Icons.timer_outlined, tone: Tone.mint, title: 'Cumulative Logged Teaching Hours', trailing: tx('142 Hrs', sz: 11, w: FontWeight.w800, c: Mk.teal), last: true),
        ])),
        const MkSection('Technical Stack & Tools'),
        const Wrap(spacing: 6, runSpacing: 6, children: [MkChip('React.js', tone: Tone.blue), MkChip('Node.js', tone: Tone.mint), MkChip('Express.js'), MkChip('MongoDB', tone: Tone.mint), MkChip('JavaScript (ES6+)', tone: Tone.amber), MkChip('REST APIs', tone: Tone.blue), MkChip('Git & GitHub'), MkChip('Tailwind CSS', tone: Tone.blue), MkChip('Redis'), MkChip('Docker Basics')]),
        gap(12),
        const MkSection('Institutional & Contact'),
        MkCard(child: Column(children: [
          MkRow(icon: Icons.mail_outline, tone: Tone.blue, title: 'Official Email', sub: email.isEmpty ? 'mentor@weintern.com' : email),
          const MkRow(icon: Icons.phone_outlined, tone: Tone.mint, title: 'Contact', sub: '+91 98765 ••••10 ✓'),
          const MkRow(icon: Icons.location_on_outlined, tone: Tone.amber, title: 'Base Station', sub: 'Bangalore, IN (Remote)'),
          const MkRow(icon: Icons.apartment_outlined, tone: Tone.purple, title: 'Department', sub: 'Computer Science & Web'),
          const MkRow(icon: Icons.calendar_today_outlined, tone: Tone.blue, title: 'Faculty Since', sub: 'August 2024', last: true),
        ])),
        const MkSection('Verification Status', badge: 'Audited'),
        MkCard(child: Column(children: [
          const MkRow(icon: Icons.check_circle, tone: Tone.mint, title: 'Govt ID & Identity Verification', trailing: MkChip('VERIFIED', tone: Tone.mint)),
          const MkRow(icon: Icons.check_circle, tone: Tone.mint, title: 'Academic Credentials (B.Tech)', trailing: MkChip('VERIFIED', tone: Tone.mint)),
          const MkRow(icon: Icons.check_circle, tone: Tone.mint, title: 'Industry Background & Tax Info', trailing: MkChip('VERIFIED', tone: Tone.mint), last: true),
          gap(6),
          tx('ISO 27001 Certified • Weintern Academic Compliant', sz: 9, c: Mk.muted),
        ])),
        const MkSection('Account & Preferences'),
        MkCard(child: Column(children: [
          MkRow(icon: Icons.folder_open, tone: Tone.blue, title: 'Uploaded Documents & Credentials', onTap: () => mkToast(context, 'Documents vault opens here')),
          MkRow(icon: Icons.event_available, tone: Tone.mint, title: 'Availability & Calendar Sync Rules', onTap: () => mkGo(context, const SettingsScreen())),
          MkRow(icon: Icons.notifications_active_outlined, tone: Tone.amber, title: 'Notification & WhatsApp Alert Setup', onTap: () => mkGo(context, const SettingsScreen())),
          MkRow(icon: Icons.lock_outline, tone: Tone.purple, title: 'Security & Change Password', onTap: () => mkGo(context, const SettingsScreen())),
          MkRow(icon: Icons.support_agent, tone: Tone.blue, title: 'Faculty Support & Mentor Handbook', onTap: () => mkGo(context, const HelpSupportScreen()), last: true),
        ])),
        GestureDetector(onTap: () => auth.logout(), child: Container(height: 46, alignment: Alignment.center, decoration: BoxDecoration(color: const Color(0xFFFDEDEA), borderRadius: BorderRadius.circular(13)), child: tx('Log Out of Mentor Account', sz: 13, w: FontWeight.w800, c: Mk.redText))),
        gap(8),
        tx('Weintern Mentor App v3.4.2 • Build 1098', sz: 9.5, c: Mk.muted, al: TextAlign.center),
      ],
    );
  }
}

// ================================================================= 25 Edit Profile. LIVE: PATCH /mentor/profile
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final name = TextEditingController(text: (auth.user?['name'] as String?) ?? '');
  final mail = TextEditingController(text: (auth.user?['email'] as String?) ?? '');
  final phone = TextEditingController(text: '+91 98765 43210');
  final loc = TextEditingController(text: 'Bangalore, Karnataka, IN');
  final bio = TextEditingController(text: 'Passionate Full Stack Engineer & Mentor with 2+ years of industry experience specializing in modern web architectures, distributed Node.js backends, and MERN ecosystems.');
  final desig = TextEditingController(text: 'Full Stack Development Mentor');
  final linked = TextEditingController(text: 'https://linkedin.com/in/mentor-weintern');
  final skills = <String>['React.js', 'Node.js', 'Express.js', 'MongoDB', 'REST APIs', 'Tailwind CSS', 'Git & GitHub'];
  int mode = 0;
  bool busy = false;

  Future<void> _save() async {
    setState(() => busy = true);
    try {
      await api.patch('/mentor/profile', {'name': name.text.trim(), 'profile': {'location': loc.text.trim(), 'bio': bio.text.trim(), 'designation': desig.text.trim(), 'linkedin': linked.text.trim(), 'skills': skills, 'deliveryMode': ['Online Live', 'Hybrid', 'In-Person'][mode]}});
      await auth.restore();
      if (!mounted) return;
      mkToast(context, 'Profile updated');
      Navigator.pop(context);
    } catch (e) {
      if (mounted) mkToast(context, e.toString());
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) => MkPage(
        title: 'Edit Profile',
        tab: 4,
        headerRight: const Padding(padding: EdgeInsets.only(right: 8), child: MkChip('Saved 1m ago', tone: Tone.mint)),
        bottom: Column(mainAxisSize: MainAxisSize.min, children: [MkBtn('Save Profile Changes', kind: BtnKind.black, icon: Icons.save_outlined, loading: busy, onTap: _save), gap(4), GestureDetector(onTap: () => Navigator.pop(context), child: tx('Discard Changes', sz: 12, w: FontWeight.w700, c: Mk.muted))]),
        children: [
          tx('Keep your mentor details current', sz: 11, c: Mk.muted),
          gap(10),
          MkCard(child: Column(children: [
            Stack(children: [MkAvatar(name.text.isEmpty ? 'M' : name.text, size: 84, bg: Mk.navy, fg: Colors.white), Positioned(right: 0, top: 0, child: const MkChip('Lead', tone: Tone.mint))]),
            gap(10),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [GestureDetector(onTap: () => mkToast(context, 'Photo upload needs the storage service'), child: const MkChip('Upload New', tone: Tone.dark, icon: Icons.upload)), gapw(8), const MkChip('Remove')]),
            gap(6),
            tx('JPG, PNG or WEBP • Max 5MB • 1:1 Aspect ratio', sz: 9.5, c: Mk.muted),
          ])),
          const MkSection('Personal Information', badge: 'Basic Bio'),
          MkField('Full Name', controller: name),
          MkField('Email Address', controller: mail, tag: 'Primary & Verified', readOnly: true),
          MkField('Contact Number', controller: phone, readOnly: true, icon: Icons.lock_outline),
          MkField('Base Location', controller: loc, icon: Icons.location_on_outlined),
          MkField('Mentor Bio', controller: bio, lines: 4, tag: '${bio.text.length}/500'),
          const MkSection('Professional Details'),
          MkField('Primary Designation', controller: desig),
          MkField('LinkedIn Profile URL', controller: linked, icon: Icons.link),
          tx('SKILLS & COMPETENCIES', sz: 9, w: FontWeight.w800, c: Mk.muted),
          gap(6),
          Wrap(spacing: 6, runSpacing: 6, children: [for (final s in skills) GestureDetector(onTap: () => setState(() => skills.remove(s)), child: MkChip('$s  ✕', tone: Tone.blue)), GestureDetector(onTap: () => mkToast(context, 'Type a skill in the bio for now'), child: const MkChip('+ Skill', tone: Tone.dark))]),
          gap(12),
          const MkSection('Teaching Information'),
          tx('PREFERRED DELIVERY MODE', sz: 9, w: FontWeight.w800, c: Mk.muted),
          gap(6),
          MkTabs(const ['Online Live', 'Hybrid', 'In-Person'], mode, (i) => setState(() => mode = i)),
          gap(10),
          const MkCard(child: Column(children: [MkRow(icon: Icons.layers_outlined, tone: Tone.mint, title: 'MERN Stack Accelerated (B...', trailing: MkChip('Active', tone: Tone.mint)), MkRow(icon: Icons.layers_outlined, tone: Tone.amber, title: 'Advanced Node.js & Micr...', trailing: MkChip('Upcoming', tone: Tone.amber), last: true)])),
          const MkRow(icon: Icons.schedule, tone: Tone.blue, title: 'Weekly Availability', trailing: Text('12 – 15 Hours / Week', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)), last: true),
          const MkSection('Credentials & Audits', badge: 'All Verified'),
          const MkCard(child: Column(children: [
            MkRow(icon: Icons.badge_outlined, tone: Tone.mint, title: 'Government ID (Aadhaar/Passport)', trailing: MkChip('Verified', tone: Tone.mint)),
            MkRow(icon: Icons.school_outlined, tone: Tone.mint, title: 'B.Tech Degree & Transcripts', trailing: MkChip('Verified', tone: Tone.mint)),
            MkRow(icon: Icons.work_outline, tone: Tone.mint, title: 'Industry Experience Verification', trailing: MkChip('Verified', tone: Tone.mint), last: true),
          ])),
          tx('All updates reflect immediately in your cohort directory and mentee dashboards.', sz: 9.5, c: Mk.muted, al: TextAlign.center),
        ],
      );
}

// ================================================================= 26 Settings
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final on = <String, bool>{'New Batch Assignments': true, 'Class & Schedule Reminders': true, 'Student Submissions & PRs': true, 'Mentee Mentorship Chats': true, 'Attendance Threshold Warning': true, 'Platform News & Faculty Briefs': false};
  int appearance = 0;

  @override
  Widget build(BuildContext context) {
    final name = (auth.user?['name'] as String?) ?? 'Mentor';
    return MkPage(
      title: 'Settings',
      tab: 4,
      headerRight: const Padding(padding: EdgeInsets.only(right: 8), child: MkChip('v3.4.2 • Cloud Synced', tone: Tone.mint)),
      children: [
        tx('Manage credentials, preferences & security', sz: 11, c: Mk.muted),
        gap(10),
        MkCard(child: Row(children: [MkAvatar(name, size: 46, bg: Mk.navy, fg: Colors.white), gapw(10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: [tx(name, sz: 14.5, w: FontWeight.w800, c: Mk.ink), gapw(6), tx('MT-1024', sz: 9, c: Mk.muted)]), tx('Full Stack Development Mentor', sz: 10.5, c: Mk.muted), tx('${(auth.user?['email'] as String?) ?? ''}', sz: 10, c: Mk.muted), gap(4), const MkChip('96% Completed • Tier-1 Faculty', tone: Tone.mint)])), GestureDetector(onTap: () => mkGo(context, const EditProfileScreen()), child: tx('Update ›', sz: 11, w: FontWeight.w800, c: Mk.teal))])),
        const MkSection('Account Settings'),
        MkCard(child: Column(children: [
          MkRow(icon: Icons.person_outline, tone: Tone.blue, title: 'Personal Information', sub: 'Name, email, contact details & bio', onTap: () => mkGo(context, const EditProfileScreen())),
          MkRow(icon: Icons.school_outlined, tone: Tone.mint, title: 'Institutional Credentials', sub: 'Degree certificates, B.Tech...', trailing: const MkChip('Verified', tone: Tone.mint), onTap: () => mkToast(context, 'Credentials vault opens here')),
          MkRow(icon: Icons.layers_outlined, tone: Tone.purple, title: 'Cohort Allocation & Track', sub: 'MERN Stack, Frontend & B...', trailing: const MkChip('3 Active', tone: Tone.blue), onTap: () => mkGoTab(context, 1)),
          MkRow(icon: Icons.account_balance_wallet_outlined, tone: Tone.amber, title: 'Payout & Tax Information', sub: 'PAN card, bank account & monthly...', onTap: () => mkToast(context, 'Payout settings open here'), last: true),
        ])),
        const MkSection('Notification Preferences', sub: 'Configure cohort real-time alerts'),
        const Wrap(spacing: 6, children: [MkChip('Push Alerts', tone: Tone.mint, icon: Icons.notifications_none), MkChip('Email Digest', tone: Tone.grey, icon: Icons.mail_outline), MkChip('WhatsApp', tone: Tone.grey, icon: Icons.chat_outlined)]),
        gap(10),
        MkCard(child: Column(children: [
          for (final k in on.keys.toList()) MkRow(title: k, sub: 'Instant alert on newly allocated student...', trailing: MkToggle(on[k]!, (v) => setState(() => on[k] = v)), last: k == on.keys.last),
        ])),
        const MkSection('Security & Privacy'),
        MkCard(child: Column(children: [
          MkRow(icon: Icons.lock_outline, tone: Tone.blue, title: 'Password', sub: 'Last updated 42 days ago', trailing: tx('Update', sz: 11, w: FontWeight.w800, c: Mk.teal)),
          const MkRow(icon: Icons.shield_outlined, tone: Tone.mint, title: 'Two-Factor Authentication', sub: 'Authenticator App & SMS', trailing: MkChip('Enabled', tone: Tone.mint)),
          MkRow(icon: Icons.devices, tone: Tone.amber, title: 'Active Devices', sub: 'iPhone 15 Pro • Bangalore, IN', trailing: tx('Manage (2)', sz: 11, w: FontWeight.w800, c: Mk.teal)),
          const MkRow(icon: Icons.timer_outlined, tone: Tone.purple, title: 'Session Auto-Lock', sub: 'Inactivity protection limit', trailing: Text('30 Minutes', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)), last: true),
        ])),
        const MkSection('App Preferences'),
        MkCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          tx('APPEARANCE MODE', sz: 9, w: FontWeight.w800, c: Mk.muted),
          gap(6),
          MkTabs(const ['Light', 'Dark', 'System'], appearance, (i) { setState(() => appearance = i); if (i != 0) mkToast(context, 'Dark mode is coming soon'); }),
          gap(8),
          const MkRow(title: 'Language', trailing: Text('English (US)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700))),
          const MkRow(title: 'Time Zone', trailing: Text('IST (UTC+05:30)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700))),
          const MkRow(title: 'Landing Screen', trailing: Text('Home Dashboard', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)), last: true),
        ])),
        const MkSection('Support & Faculty Guidelines'),
        MkCard(child: Column(children: [
          MkRow(title: 'Mentor Handbook & Rubrics', trailing: const Icon(Icons.open_in_new, size: 16, color: Mk.muted), onTap: () => mkToast(context, 'Handbook opens here')),
          MkRow(title: 'Faculty Helpdesk & Priority Chat', trailing: const Icon(Icons.chat_bubble_outline, size: 16, color: Mk.muted), onTap: () => mkGo(context, const HelpSupportScreen())),
          MkRow(title: 'Report Academic Misconduct / Issue', trailing: const Icon(Icons.flag_outlined, size: 16, color: Mk.muted), onTap: () => mkGo(context, const HelpSupportScreen())),
          MkRow(title: 'Terms of Mentorship & Honor Code', trailing: const Icon(Icons.gavel, size: 16, color: Mk.muted), onTap: () => mkToast(context, 'Terms open here'), last: true),
        ])),
        GestureDetector(onTap: () => auth.logout(), child: Container(height: 46, alignment: Alignment.center, decoration: BoxDecoration(color: const Color(0xFFFDEDEA), borderRadius: BorderRadius.circular(13)), child: tx('Sign Out of Mentor Account', sz: 13, w: FontWeight.w800, c: Mk.redText))),
        gap(6),
        tx('Sign out from this phone or revoke all other authenticated devices.', sz: 9.5, c: Mk.muted, al: TextAlign.center),
        gap(6),
        tx('Weintern Mentor • Release 3.4.2 • Build 1098', sz: 9, c: Mk.muted, al: TextAlign.center),
      ],
    );
  }
}

// ================================================================= 27 Help & Support (tickets are kept in memory; TODO(prd): support API)
class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});
  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  int filter = 0;
  int prio = 1;
  final subject = TextEditingController();
  final desc = TextEditingController();
  final tickets = <(String, String, String, String, Tone)>[
    ('#WI-TKT-4891', 'Live Studio Screen Share...', 'In Progress', 'Dec 1, 2026 • Updated 2h ago • High Priority', Tone.amber),
    ('#WI-TKT-4820', 'Cohort WB-MERN-01 Attendance...', 'Open', 'Nov 28, 2026 • Updated Yesterday • Medium Priority', Tone.blue),
    ('#WI-TKT-4472', 'Request for Secondary Co-...', 'Resolved', 'Nov 20, 2026 • Closed Dec 2 • Feedback Recorded • 5★', Tone.mint),
  ];

  @override
  Widget build(BuildContext context) {
    final shown = tickets.where((t) => filter == 0 || (filter == 1 && t.$3 == 'In Progress') || (filter == 2 && t.$3 == 'Open') || (filter == 3 && t.$3 == 'Resolved')).toList();
    return MkPage(
      title: 'Help & Support',
      tab: 4,
      headerRight: const Padding(padding: EdgeInsets.only(right: 8), child: MkChip('Live Helpdesk • ~8m reply', tone: Tone.mint, icon: Icons.circle)),
      children: [
        tx("We're here to assist you with cohorts, class scheduling & technical questions.", sz: 11, c: Mk.muted),
        gap(10),
        const MkSearch('Search for help, FAQs, or troubleshoot...'),
        const Wrap(spacing: 6, children: [MkChip('Class Reschedule'), MkChip('Attendance Sync'), MkChip('Gradebook Export')]),
        const MkSection('How can we help?'),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 1.55,
          children: [
            for (final c in [('FAQs', 'Instant answers to cohort queries', Icons.help_outline, Tone.blue), ('Contact Support', '1-on-1 academic operations team', Icons.headset_mic_outlined, Tone.mint), ('Report a Bug', 'Platform glitches & studio errors', Icons.bug_report_outlined, Tone.red), ('Submit Ticket', 'Formalized escalation ticket', Icons.confirmation_number_outlined, Tone.amber)])
              GestureDetector(onTap: () => mkToast(context, c.$1), child: Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: Mk.line)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [MkIconBox(c.$3, tone: c.$4, size: 30), const Spacer(), tx(c.$1, sz: 12.5, w: FontWeight.w800, c: Mk.ink), tx(c.$2, sz: 9.5, c: Mk.muted, max: 2)]))),
          ],
        ),
        const MkSection('Frequently Asked Questions', badge: '8 Curated'),
        for (final f in const [('How can I access my assigned batches?', 'Open the My Batches tab. Batches allocated by the academic desk appear there automatically.'), ('How do I schedule or reschedule a live class?', 'Go to Classes, tap Schedule Class, pick the batch, date and time, then save.'), ('How can I mark and sync student attendance?', 'Open a class, tap Mark Attendance, set P / A / L for each student and save.'), ('How do I create assignments and grade submissions?', 'Use the Tasks tab: Create New Assignment, then open a submission and publish the evaluation.'), ('What should I do for audio/video issues in Live Studio?', 'Run Studio Diagnostics before joining and switch the input device if levels look low.'), ('How can I update my profile and payment info?', 'Profile → Edit Profile for details, Settings → Payout & Tax for payment information.')])
          Container(margin: const EdgeInsets.only(bottom: 8), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: Mk.line)), child: Theme(data: Theme.of(context).copyWith(dividerColor: Colors.transparent), child: ExpansionTile(title: tx(f.$1, sz: 12, w: FontWeight.w700, c: Mk.ink), childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 12), expandedCrossAxisAlignment: CrossAxisAlignment.start, children: [tx(f.$2, sz: 11, c: Mk.muted, h: 1.4)]))),
        gap(4),
        MkSection('My Support Requests', badge: '2 Active'),
        MkPills(const ['All (3)', 'In Progress (1)', 'Open (1)', 'Resolved (1)'], filter, (i) => setState(() => filter = i)),
        gap(10),
        for (final t in shown)
          MkCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [tx(t.$1, sz: 9.5, w: FontWeight.w700, c: Mk.muted), const Spacer(), MkChip(t.$3, tone: t.$5)]),
            gap(4),
            tx(t.$2, sz: 13, w: FontWeight.w800, c: Mk.ink),
            tx(t.$4, sz: 10, c: Mk.muted),
            gap(6),
            tx('View Details ›', sz: 11, w: FontWeight.w800, c: Mk.teal),
          ])),
        const MkSection('Submit a Support Ticket', sub: 'Directly route inquiries to Academic Operations'),
        MkField('Subject', controller: subject, hint: 'e.g., Unable to mark attendance for Batch M...'),
        MkCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [tx('PRIORITY LEVEL', sz: 9, w: FontWeight.w800, c: Mk.muted), gap(6), MkTabs(const ['Low', 'Medium', 'High / Urgent'], prio, (i) => setState(() => prio = i))])),
        MkField('Description', controller: desc, hint: 'Please describe your issue, steps to reproduce, and cohort details...', lines: 4, tag: '0 / 1000'),
        GestureDetector(onTap: () => mkToast(context, 'Attachments need the storage service'), child: Container(width: double.infinity, padding: const EdgeInsets.all(16), margin: const EdgeInsets.only(bottom: 12), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: Mk.tealLight)), child: Column(children: [const Icon(Icons.cloud_upload_outlined, color: Mk.teal), gap(4), tx('Drop crash logs or screenshots here or Browse (10MB)', sz: 10, c: Mk.muted, al: TextAlign.center)]))),
        MkBtn('Submit Support Ticket', icon: Icons.send, onTap: () {
          if (subject.text.trim().isEmpty) return mkToast(context, 'Add a subject first');
          setState(() { tickets.insert(0, ('#WI-TKT-${4900 + tickets.length}', subject.text.trim(), 'Open', 'Just now • ${['Low', 'Medium', 'High'][prio]} Priority', Tone.blue)); subject.clear(); desc.clear(); });
          mkToast(context, 'Ticket created. Our team will reply soon.');
        }),
        gap(8),
        MkBtn('Reset Form', kind: BtnKind.outline, height: 40, onTap: () => setState(() { subject.clear(); desc.clear(); })),
        gap(12),
        MkCard(child: Column(children: [
          Row(children: [const MkIconBox(Icons.shield_outlined, tone: Tone.dark), gapw(10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [tx('Weintern Faculty Assurance', sz: 13, w: FontWeight.w800, c: Mk.ink), tx('Direct Academic Escalation Line', sz: 10, c: Mk.muted)]))]),
          gap(8),
          const MkRow(icon: Icons.mail_outline, tone: Tone.blue, title: 'Email Support (Response SLA: < 15 mins)', sub: 'academic-support@weintern.com'),
          const MkRow(icon: Icons.phone_in_talk_outlined, tone: Tone.red, title: 'Emergency Hotline (Mon-Sat, 8:00 AM - 10:00 PM IST)', sub: '+91 (800) 045-6789'),
          const MkRow(icon: Icons.chat_outlined, tone: Tone.mint, title: 'Instant Faculty Chat', sub: 'Dedicated WhatsApp Desk', last: true),
        ])),
      ],
    );
  }
}
