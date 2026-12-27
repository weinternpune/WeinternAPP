import 'dart:async';
import 'package:flutter/material.dart';
import 'package:weintern_core/weintern_core.dart';
import 'mk.dart';
import 'screens_profile.dart';
import 'services.dart';

/// What the mentor typed during profile setup (sent when documents are submitted).
class MentorOnboardingData {
  static final Map<String, dynamic> data = {};
}

// ================================================================= 01 Splash
class MentorSplash extends StatelessWidget {
  const MentorSplash({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Mk.ink,
        body: Column(children: [
          Expanded(
            child: Container(
              color: Colors.white,
              child: Stack(children: [
                Positioned(
                  top: -70,
                  left: -60,
                  child: Container(width: 250, height: 170, decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF1B2742), Color(0xFF3C6866)]), borderRadius: BorderRadius.only(bottomRight: Radius.circular(140)))),
                ),
                Column(children: [
                  const SizedBox(height: 96),
                  Center(child: Image.asset('assets/images/logo.png', width: 190, filterQuality: FilterQuality.high)),
                  gap(4),
                  tx('Teach • Guide • Inspire', sz: 12, c: Mk.ink, w: FontWeight.w600),
                  gap(8),
                  tx('Mentor App', sz: 13, w: FontWeight.w800, c: Mk.teal),
                  const Spacer(),
                  Image.asset('assets/images/splash_art.png', width: double.infinity, fit: BoxFit.fitWidth, filterQuality: FilterQuality.high),
                ]),
              ]),
            ),
          ),
          Container(
            height: 118,
            width: double.infinity,
            color: Mk.ink,
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white70)),
              gap(12),
              tx('Loading your mentor space...', sz: 12, c: Colors.white),
              gap(4),
              tx('v1.0.0', sz: 10, c: Colors.white54),
            ]),
          ),
        ]),
      );
}

// ================================================================= 02 Login & OTP
class LoginOtpScreen extends StatefulWidget {
  const LoginOtpScreen({super.key});
  @override
  State<LoginOtpScreen> createState() => _LoginOtpScreenState();
}

class _LoginOtpScreenState extends State<LoginOtpScreen> {
  int step = 0; // 0 = mobile number, 1 = verify code
  int mode = 0; // 0 = Mobile OTP, 1 = Mentor ID (email + password)
  final phone = TextEditingController(text: '9876543210');
  final code = TextEditingController();
  final email = TextEditingController(text: 'mentor@weintern.test');
  final pass = TextEditingController();
  String? dev;
  bool busy = false;

  Future<void> _run(Future<void> Function() f) async {
    setState(() => busy = true);
    try {
      await f();
    } catch (e) {
      if (mounted) mkToast(context, e.toString());
    }
    if (mounted) setState(() => busy = false);
  }

  Future<void> _send() => _run(() async {
        final p = phone.text.trim();
        if (!RegExp(r'^[6-9]\d{9}$').hasMatch(p)) throw ApiException('Enter a valid 10-digit mobile number');
        final r = await api.post('/auth/otp/login/send', {'phone': p, 'app': 'mentor'}) as Map;
        if (mounted) setState(() { step = 1; dev = r['devCode'] as String?; });
      });

  Future<void> _verify() => _run(() async {
        if (code.text.trim().length != 6) throw ApiException('Enter the 6-digit code');
        final r = await api.post('/auth/otp/login/verify', {'phone': phone.text.trim(), 'code': code.text.trim(), 'app': 'mentor'}) as Map;
        await api.saveToken(r['token'] as String);
        auth.setSession(Map<String, dynamic>.from(r['user'] as Map));
      });

  Future<void> _idLogin() => _run(() => auth.login(email.text, pass.text));

  Widget _modePill(String t, int i) => Expanded(
        child: GestureDetector(
          onTap: () => setState(() { mode = i; step = 0; }),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 9),
            alignment: Alignment.center,
            decoration: BoxDecoration(color: mode == i ? Colors.white : Colors.transparent, borderRadius: BorderRadius.circular(10), border: mode == i ? Border.all(color: Mk.line) : null),
            child: tx(t, sz: 11.5, w: FontWeight.w700, c: mode == i ? Mk.ink : Mk.muted),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Scaffold(
      backgroundColor: Colors.white,
      body: ListView(padding: EdgeInsets.zero, children: [
        Container(
          height: top + 110,
          decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF1B2742), Color(0xFF2E4666)]), borderRadius: BorderRadius.only(bottomRight: Radius.circular(70))),
          padding: EdgeInsets.fromLTRB(16, top + 10, 16, 0),
          alignment: Alignment.topLeft,
          child: GestureDetector(
            onTap: () => setState(() => step = 0),
            child: Container(width: 34, height: 34, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle), child: const Icon(Icons.arrow_back_rounded, size: 18, color: Mk.ink)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(children: [
            Transform.translate(offset: const Offset(0, -26), child: Image.asset('assets/images/logo.png', width: 120)),
            tx('Teach • Guide • Inspire', sz: 11, c: Mk.muted),
            gap(14),
            tx('Welcome, Mentor!', sz: 22, w: FontWeight.w800, c: Mk.ink),
            gap(4),
            tx('Access your student batches, live sessions & portfolio reviews.', sz: 11.5, c: Mk.muted, al: TextAlign.center),
            gap(16),
            MkTabs(const ['1. Mobile Login', '2. OTP Verify'], step, (i) { if (i == 0 || dev != null) setState(() => step = i); }),
            gap(12),
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(color: const Color(0xFFF0F3F7), borderRadius: BorderRadius.circular(12)),
              child: Row(children: [_modePill('Mobile OTP', 0), _modePill('Mentor ID', 1)]),
            ),
            gap(14),
            if (mode == 1) ...[
              MkField('Mentor ID (email)', controller: email, type: TextInputType.emailAddress),
              MkField('Password', controller: pass),
              MkBtn('Sign in', kind: BtnKind.black, trailing: Icons.arrow_forward, loading: busy, height: 50, onTap: _idLogin),
            ] else if (step == 0) ...[
              Align(alignment: Alignment.centerLeft, child: tx('Registered Mobile Number', sz: 11, w: FontWeight.w700, c: Mk.muted)),
              gap(6),
              Row(children: [
                Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14), decoration: BoxDecoration(border: Border.all(color: Mk.line), borderRadius: BorderRadius.circular(12)), child: tx('IN +91', sz: 12.5, w: FontWeight.w700)),
                gapw(8),
                Expanded(child: Container(padding: const EdgeInsets.symmetric(horizontal: 12), decoration: BoxDecoration(border: Border.all(color: Mk.line), borderRadius: BorderRadius.circular(12)), child: TextField(controller: phone, maxLength: 10, keyboardType: TextInputType.phone, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700), decoration: const InputDecoration(border: InputBorder.none, counterText: '', hintText: '10-digit number')))),
              ]),
              gap(8),
              Row(children: [const Icon(Icons.info_outline, size: 13, color: Mk.muted), gapw(5), Expanded(child: tx('We will send a 6-digit confirmation code via SMS or WhatsApp.', sz: 10.5, c: Mk.muted))]),
              gap(14),
              MkBtn('Get Verification Code', kind: BtnKind.black, trailing: Icons.arrow_forward, loading: busy, height: 50, onTap: _send),
            ] else ...[
              Align(alignment: Alignment.centerLeft, child: tx('Enter the 6-digit code sent to +91 ${phone.text}', sz: 11.5, w: FontWeight.w700, c: Mk.muted)),
              gap(8),
              MkField('Verification code', controller: code, type: TextInputType.number),
              if (dev != null) Container(width: double.infinity, margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(9), decoration: BoxDecoration(color: Mk.amber, borderRadius: BorderRadius.circular(10)), child: tx('Dev mode code: $dev', sz: 11.5, c: Mk.amberText)),
              MkBtn('Verify & Sign in', kind: BtnKind.black, trailing: Icons.arrow_forward, loading: busy, height: 50, onTap: _verify),
              gap(6),
              TextButton(onPressed: _send, child: const Text('Resend code')),
            ],
            gap(16),
            MkCard(
              color: const Color(0xFFF4F7FA),
              child: Row(children: [
                const MkIconBox(Icons.verified_user_outlined, tone: Tone.mint),
                gapw(10),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [tx('Official Faculty Access', sz: 12, w: FontWeight.w800, c: Mk.ink), tx('Protected portal for authorized cohort leaders, mentors & evaluators.', sz: 10.5, c: Mk.muted)])),
              ]),
            ),
            gap(4),
            tx('Trouble logging in? Contact Mentor Support', sz: 11, w: FontWeight.w700, c: Mk.teal),
            gap(8),
            tx('By signing in, you agree to Weintern\'s Mentor Guidelines & Honor Code.', sz: 10, c: Mk.muted, al: TextAlign.center),
          ]),
        ),
      ]),
    );
  }
}

// ================================================================= 03 Profile Setup (dark page)
class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});
  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  late final name = TextEditingController(text: (auth.user?['name'] as String?) ?? '');
  late final mail = TextEditingController(text: (auth.user?['email'] as String?) ?? '');
  final mobile = TextEditingController(text: '+91 98765 43210');
  int gender = 0;
  int years = 1;
  String domain = 'Computer Science & AI Applications';
  static const _years = [('3–5 Years', 'Senior Faculty & Internship Guide'), ('5+ Years Senior Specialist', 'Department Lead / Industry Mentor'), ('1–2 Years Associate', 'Project Reviewer & Lab Assistant')];

  void _next() {
    MentorOnboardingData.data
      ..['fullName'] = name.text.trim()
      ..['email'] = mail.text.trim()
      ..['mobile'] = mobile.text.trim()
      ..['gender'] = ['Male', 'Female', 'Other'][gender]
      ..['experience'] = _years[years].$1
      ..['domain'] = domain;
    mkGo(context, const DocVerificationScreen());
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Scaffold(
      backgroundColor: Mk.ink,
      body: ListView(padding: EdgeInsets.fromLTRB(16, top + 12, 16, 28), children: [
        Center(child: Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7), decoration: BoxDecoration(border: Border.all(color: Colors.white24), borderRadius: BorderRadius.circular(18)), child: tx('Level tier 2 selected', sz: 11.5, w: FontWeight.w700, c: Colors.white))),
        gap(14),
        MkDark(
          pad: 16,
          child: Column(children: [
            Row(children: [MkChip('Step 1 of 2 • 50%', tone: Tone.dark), const Spacer(), const MkChip('★ 4.9 Verified', tone: Tone.mint)]),
            gap(14),
            Container(width: 72, height: 72, decoration: const BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [Color(0xFF7FD4F5), Color(0xFF3F7BD6)])), child: const Icon(Icons.person_rounded, size: 40, color: Colors.white)),
            gap(8),
            tx('Tap avatar to upload professional headshot', sz: 10, c: Colors.white70),
            gap(6),
            tx('${name.text.isEmpty ? 'Dr. Aditi Sharma' : name.text} ✓', sz: 19, w: FontWeight.w800, c: Colors.white),
            gap(8),
            Wrap(spacing: 6, children: const [MkChip('AI & Fullstack Lead'), MkChip('IIT Alum'), MkChip('Top 1% Faculty')]),
            gap(12),
            Row(children: [
              Expanded(child: MkGlass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [tx('TRACK RECORD', sz: 8.5, w: FontWeight.w800, c: Colors.white60), tx('1,240+ Mentees', sz: 13, w: FontWeight.w800, c: Colors.white)]))),
              gapw(8),
              Expanded(child: MkGlass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [tx('EVALUATION MODE', sz: 8.5, w: FontWeight.w800, c: Colors.white60), tx('Fast 24h Review', sz: 13, w: FontWeight.w800, c: Colors.white)]))),
            ]),
          ]),
        ),
        gap(8),
        tx('PERSONAL & ACADEMIC', sz: 9.5, w: FontWeight.w800, c: Colors.white54),
        tx('Basic Information', sz: 14, w: FontWeight.w800, c: Colors.white),
        gap(10),
        MkField('Full name', controller: name, tag: 'OFFICIAL ID NAME', icon: Icons.person_outline),
        MkField('Official email', controller: mail, tag: 'VERIFIED', icon: Icons.mail_outline),
        MkField('Mobile number', controller: mobile, tag: 'OTP OK', icon: Icons.phone_outlined),
        MkCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          tx('GENDER IDENTIFICATION', sz: 9, w: FontWeight.w800, c: Mk.muted),
          gap(8),
          MkTabs(const ['Male', 'Female', 'Other'], gender, (i) => setState(() => gender = i)),
        ])),
        tx('YEARS OF MENTORSHIP / TEACHING', sz: 9.5, w: FontWeight.w800, c: Colors.white54),
        gap(8),
        for (var i = 0; i < _years.length; i++)
          GestureDetector(
            onTap: () => setState(() => years = i),
            child: Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(13), border: Border.all(color: years == i ? const Color(0xFF3F7BD6) : Mk.line, width: years == i ? 2 : 1)),
              child: Row(children: [
                Icon(years == i ? Icons.radio_button_checked : Icons.radio_button_unchecked, size: 18, color: years == i ? Mk.blueText : Mk.muted),
                gapw(10),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [tx(_years[i].$1, sz: 12.5, w: FontWeight.w800, c: Mk.ink), tx(_years[i].$2, sz: 10.5, c: Mk.muted)])),
              ]),
            ),
          ),
        gap(4),
        MkCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          tx('PRIMARY TEACHING DOMAIN', sz: 9, w: FontWeight.w800, c: Mk.muted),
          DropdownButton<String>(
            value: domain,
            isExpanded: true,
            underline: const SizedBox(),
            items: [for (final d in ['Computer Science & AI Applications', 'Web & Mobile Engineering', 'Data Science', 'Design & Product', 'Cloud & DevOps']) DropdownMenuItem(value: d, child: Text(d, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)))],
            onChanged: (v) => setState(() => domain = v ?? domain),
          ),
        ])),
        gap(6),
        GestureDetector(
          onTap: _next,
          child: Container(height: 50, alignment: Alignment.center, decoration: BoxDecoration(borderRadius: BorderRadius.circular(25), border: Border.all(color: Colors.white54)), child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [tx('Continue to Step 2 (Expertise)', sz: 13, w: FontWeight.w700, c: Colors.white), gapw(8), const Icon(Icons.arrow_forward, size: 16, color: Colors.white)])),
        ),
      ]),
    );
  }
}

// ================================================================= 04 Doc Verification
class DocVerificationScreen extends StatefulWidget {
  const DocVerificationScreen({super.key});
  @override
  State<DocVerificationScreen> createState() => _DocVerificationScreenState();
}

class _DocVerificationScreenState extends State<DocVerificationScreen> {
  int idKind = 0;
  int degKind = 0;
  String? idFile = 'aadhaar_card_masked.pdf';
  String? degFile;
  String? cvFile;
  bool declare = false;
  bool busy = false;

  void _pick(String kind) {
    // TODO(prd): real file picker + upload to private storage. For now the file is only marked as attached.
    setState(() {
      if (kind == 'id') idFile = 'identity_proof.pdf';
      if (kind == 'deg') degFile = 'degree_certificate.pdf';
      if (kind == 'cv') cvFile = 'curriculum_vitae.pdf';
    });
    mkToast(context, 'File upload needs the storage service. Marked as attached for now.');
  }

  Future<void> _submit() async {
    if (idFile == null || degFile == null) return mkToast(context, 'Identity proof and educational degree are mandatory');
    if (!declare) return mkToast(context, 'Please accept the declaration first');
    setState(() => busy = true);
    try {
      await api.patch('/mentor/onboarding', {'profile': {...MentorOnboardingData.data, 'documents': {'identity': idFile, 'degree': degFile, 'cv': cvFile}}});
      await auth.restore();
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    } catch (e) {
      if (mounted) mkToast(context, e.toString());
    }
    if (mounted) setState(() => busy = false);
  }

  Widget _kinds(List<String> items, int sel, void Function(int) on) => Wrap(spacing: 6, runSpacing: 6, children: [
        for (var i = 0; i < items.length; i++)
          GestureDetector(onTap: () => on(i), child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7), decoration: BoxDecoration(color: sel == i ? Mk.ink : Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: sel == i ? Mk.ink : Mk.line)), child: tx(items[i], sz: 11, w: FontWeight.w700, c: sel == i ? Colors.white : Mk.muted))),
      ]);

  @override
  Widget build(BuildContext context) {
    final name = (auth.user?['name'] as String?) ?? 'Mentor';
    return MkPage(
      title: 'Doc Verification',
      caption: 'FACULTY HUB',
      bottom: Column(mainAxisSize: MainAxisSize.min, children: [MkBtn('Submit for Verification', trailing: Icons.arrow_forward, loading: busy, onTap: _submit), gap(4), tx('You can update profile details anytime • Weintern Protected', sz: 9.5, c: Mk.muted)]),
      children: [
        MkDark(
          child: Column(children: [
            Row(children: [const MkChip('Step 2 of 2 • 100%', tone: Tone.dark), const Spacer(), const MkChip('★ 4.9 Verified', tone: Tone.mint)]),
            gap(10),
            Row(children: [
              MkAvatar(name, size: 44, bg: const Color(0xFFDDF0EA), fg: Mk.mintText),
              gapw(10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [tx(name, sz: 15, w: FontWeight.w800, c: Colors.white), gap(4), const Wrap(spacing: 5, runSpacing: 4, children: [MkChip('AI & Fullstack Lead'), MkChip('IIT Alum'), MkChip('Top 1% Faculty')])])),
            ]),
            gap(10),
            Row(children: [
              Expanded(child: MkGlass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [tx('TRACK RECORD', sz: 8.5, w: FontWeight.w800, c: Colors.white60), tx('1,240+ Mentees', sz: 12.5, w: FontWeight.w800, c: Colors.white)]))),
              gapw(8),
              Expanded(child: MkGlass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [tx('VERIFICATION STATUS', sz: 8.5, w: FontWeight.w800, c: Colors.white60), tx('Fast 24h Review', sz: 12.5, w: FontWeight.w800, c: Colors.white)]))),
            ]),
          ]),
        ),
        Row(children: [
          Expanded(child: MkStat('Done', 'Profile Info Completed', icon: Icons.check_circle, tone: Tone.mint)),
          gapw(8),
          Expanded(child: MkStat('Done', 'Experience Completed', icon: Icons.check_circle, tone: Tone.blue)),
          gapw(8),
          Expanded(child: MkStat('2 of 2', 'Documents Step 2 of 2', icon: Icons.folder_open, tone: Tone.mint)),
        ]),
        gap(14),
        const MkSection('Verify Credentials & Degrees', sub: 'REQUIRED DOCUMENTS', badge: 'Under 24h'),
        MkCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [const MkIconBox(Icons.badge_outlined, tone: Tone.blue), gapw(10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [tx('1. Identity Proof', sz: 13, w: FontWeight.w800, c: Mk.ink), tx('Government-issued valid ID', sz: 10.5, c: Mk.muted)])), const MkChip('MANDATORY', tone: Tone.red)]),
          gap(10),
          _kinds(const ['Aadhaar Card', 'PAN Card', 'Passport'], idKind, (i) => setState(() => idKind = i)),
          gap(10),
          if (idFile != null)
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: const Color(0xFFF4F7FA), borderRadius: BorderRadius.circular(12), border: Border.all(color: Mk.line)),
              child: Column(children: [
                Row(children: [const MkIconBox(Icons.picture_as_pdf_outlined, tone: Tone.red, size: 32), gapw(8), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [tx(idFile!, sz: 11.5, w: FontWeight.w700, c: Mk.ink), tx('1.8 MB • Uploaded', sz: 10, c: Mk.mintText)])), const Icon(Icons.visibility_outlined, size: 17, color: Mk.muted), gapw(10), GestureDetector(onTap: () => setState(() => idFile = null), child: const Icon(Icons.delete_outline, size: 17, color: Mk.redText))]),
                gap(6),
                Row(children: [const Icon(Icons.lock_outline, size: 12, color: Mk.muted), gapw(4), tx('256-bit AES Encrypted Vault', sz: 10, c: Mk.muted), const Spacer(), GestureDetector(onTap: () => _pick('id'), child: tx('Replace File', sz: 10.5, w: FontWeight.w700, c: Mk.teal))]),
              ]),
            )
          else
            MkBtn('Attach identity proof', kind: BtnKind.outline, icon: Icons.upload_file, onTap: () => _pick('id')),
        ])),
        MkCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [const MkIconBox(Icons.school_outlined, tone: Tone.amber), gapw(10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [tx('2. Educational Degree', sz: 13, w: FontWeight.w800, c: Mk.ink), tx('PhD / Masters / Highest Qualification', sz: 10.5, c: Mk.muted)])), const MkChip('MANDATORY', tone: Tone.red)]),
          gap(10),
          _kinds(const ['Degree Certificate', 'Provisional', 'Faculty ID Card'], degKind, (i) => setState(() => degKind = i)),
          gap(10),
          GestureDetector(
            onTap: () => _pick('deg'),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: const Color(0xFFF7FAFB), borderRadius: BorderRadius.circular(12), border: Border.all(color: Mk.tealLight)),
              child: Column(children: [
                Icon(degFile == null ? Icons.cloud_upload_outlined : Icons.check_circle, size: 30, color: Mk.teal),
                gap(4),
                tx(degFile ?? 'Upload Educational Proof', sz: 12.5, w: FontWeight.w800, c: Mk.ink),
                tx('PDF, JPG, or PNG • Max size 5 MB', sz: 10, c: Mk.muted),
                gap(8),
                const MkChip('Choose Document', tone: Tone.mint, icon: Icons.attach_file),
              ]),
            ),
          ),
          gap(6),
          tx('Please ensure the University seal and degree title are clearly readable.', sz: 10, c: Mk.amberText),
        ])),
        MkCard(child: Row(children: [
          const MkIconBox(Icons.description_outlined, tone: Tone.purple),
          gapw(10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [tx('3. Professional CV', sz: 13, w: FontWeight.w800, c: Mk.ink), tx(cvFile ?? 'No file selected yet • PDF only (max 5 MB)', sz: 10.5, c: Mk.muted)])),
          const MkChip('OPTIONAL'),
          gapw(8),
          GestureDetector(onTap: () => _pick('cv'), child: const MkChip('Attach CV', tone: Tone.dark)),
        ])),
        MkCard(child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Checkbox(value: declare, activeColor: Mk.teal, onChanged: (v) => setState(() => declare = v ?? false)),
          Expanded(child: Padding(padding: const EdgeInsets.only(top: 10), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [tx('I declare that all submitted credentials are authentic and represent my genuine academic credentials.', sz: 11, w: FontWeight.w600, c: Mk.ink), gap(4), tx('Subject to Weintern Mentor Honor Code & Academic Integrity Guidelines.', sz: 10, c: Mk.muted)]))),
        ])),
        tx('Reviewed exclusively by authorized academic verifiers.', sz: 10, c: Mk.muted, al: TextAlign.center),
      ],
    );
  }
}

// ================================================================= 05 Under Review  /  06 Review (Animated)
class UnderReviewScreen extends StatelessWidget {
  const UnderReviewScreen({super.key});
  @override
  Widget build(BuildContext context) => const _ReviewPage(animated: false);
}

class ReviewAnimatedScreen extends StatelessWidget {
  const ReviewAnimatedScreen({super.key});
  @override
  Widget build(BuildContext context) => const _ReviewPage(animated: true);
}

class _ReviewPage extends StatefulWidget {
  const _ReviewPage({required this.animated});
  final bool animated;
  @override
  State<_ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<_ReviewPage> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat(reverse: true);
  Timer? _poll;

  @override
  void initState() {
    super.initState();
    _poll = Timer.periodic(const Duration(seconds: 15), (_) => auth.restore()); // opens the dashboard by itself once an admin approves
  }

  @override
  void dispose() {
    _poll?.cancel();
    _pulse.dispose();
    super.dispose();
  }

  Widget _milestone(String title, String body, String status, Tone tone, IconData icon, {bool last = false, Widget? extra}) => Padding(
        padding: EdgeInsets.only(bottom: last ? 0 : 12),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          widget.animated && tone == Tone.amber
              ? FadeTransition(opacity: Tween(begin: 0.45, end: 1.0).animate(_pulse), child: MkIconBox(icon, tone: tone, size: 30))
              : MkIconBox(icon, tone: tone, size: 30),
          gapw(10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [Expanded(child: tx(title, sz: 12.5, w: FontWeight.w800, c: Mk.ink)), MkChip(status, tone: tone)]),
            gap(2),
            tx(body, sz: 10.5, c: Mk.muted, h: 1.35),
            if (extra != null) ...[gap(6), extra],
          ])),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final name = (auth.user?['name'] as String?) ?? 'Mentor';
    return Scaffold(
      backgroundColor: Mk.bg,
      appBar: AppBar(
        backgroundColor: Mk.bg,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(icon: const Icon(Icons.close), onPressed: () => widget.animated ? Navigator.of(context).maybePop() : _confirmLogout(context)),
        title: tx('Verification Status', sz: 15, w: FontWeight.w800, c: Mk.ink),
        actions: [IconButton(icon: const Icon(Icons.help_outline, size: 20), onPressed: () => mkGo(context, const HelpSupportScreen()))],
      ),
      body: RefreshIndicator(
        onRefresh: () => auth.restore(), // when an admin approves, the app opens the dashboard by itself
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 6, 16, 28), children: [
          MkDark(
            pad: 16,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [const MkChip('Application Under Review', tone: Tone.dark, icon: Icons.circle), const Spacer(), if (!widget.animated) GestureDetector(onTap: () => mkGo(context, const ReviewAnimatedScreen()), child: tx('Live view', sz: 10.5, w: FontWeight.w700, c: Colors.white70))]),
              gap(6),
              tx('ID: #WI-MNT-8921', sz: 10, c: Colors.white60),
              gap(10),
              Row(children: [
                MkAvatar(name, size: 44, bg: const Color(0xFFDDF0EA), fg: Mk.mintText),
                gapw(10),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [tx('$name ✓', sz: 15, w: FontWeight.w800, c: Colors.white), tx('AI & Fullstack Lead • IIT Alum', sz: 10.5, c: Colors.white70)])),
              ]),
              gap(12),
              Row(children: [
                Expanded(child: MkGlass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [tx('ESTIMATED SLA', sz: 8.5, w: FontWeight.w800, c: Colors.white60), tx('Within 24h', sz: 14, w: FontWeight.w800, c: Colors.white), tx('Target: Today, 06:00 PM', sz: 9.5, c: Colors.white60)]))),
                gapw(8),
                Expanded(child: MkGlass(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  tx('REVIEW STAGE', sz: 8.5, w: FontWeight.w800, c: Colors.white60),
                  tx('2 of 3 • Academic Board', sz: 12, w: FontWeight.w800, c: Colors.white),
                  gap(6),
                  TweenAnimationBuilder<double>(tween: Tween(begin: 0, end: 0.66), duration: Duration(milliseconds: widget.animated ? 1800 : 1), builder: (_, v, __) => MkBar(v, color: Mk.amber)),
                ]))),
              ]),
            ]),
          ),
          const MkSection('Verification Milestones', badge: 'Live Progress'),
          MkCard(child: Column(children: [
            _milestone('Profile Setup & Preferences', 'Contact details, research tags & compensation rate locked.', 'Done', Tone.mint, Icons.check_circle, extra: tx('Verified on 24 Oct, 10:30 AM', sz: 9.5, c: Mk.muted)),
            _milestone('Credentials & Institutional Validation', 'IIT alumni database cross-reference & masked government ID check in progress.', 'In Review', Tone.amber, Icons.sync, extra: const MkChip('Verifier Assigned: Academic Desk #4', icon: Icons.person_outline)),
            _milestone('Mentor Access & Faculty Dashboard', 'Unlocks 1-on-1 bookings, mentee discovery queue, and cohort payouts automatically upon verification approval.', 'Locked', Tone.grey, Icons.lock_outline, last: true),
          ])),
          const MkSection('Submitted Documents', badge: '3 Files'),
          MkCard(child: Column(children: [
            MkRow(icon: Icons.badge_outlined, tone: Tone.blue, title: 'Aadhaar Card (Masked)', sub: '1.8 MB • PDF', trailing: const MkChip('In Review', tone: Tone.amber)),
            MkRow(icon: Icons.school_outlined, tone: Tone.amber, title: 'Degree Certificate', sub: '3.2 MB • PDF', trailing: const MkChip('Checked', tone: Tone.mint)),
            MkRow(icon: Icons.description_outlined, tone: Tone.purple, title: 'Curriculum Vitae', sub: '1.1 MB • PDF', trailing: const MkChip('Queued'), last: true),
            gap(8),
            tx('Protected by 256-bit AES cryptographic encryption. Documents are watermarked and never shared with third parties.', sz: 9.5, c: Mk.muted),
          ])),
          const MkSection('What Happens Next?', sub: 'A streamlined transition into active mentorship.'),
          for (final s in const [('1', 'Academic Registry Audit', 'Our committee confirms your credentials against institutional databases to preserve peer excellence across the platform.'), ('2', 'Instant Approval Dispatch', 'As soon as the review concludes, you\'ll receive a verification badge notification via priority WhatsApp & SMS.'), ('3', '15-Minute Portal Onboarding', 'Unlock the Mentee Match engine, set your calendar sync rules, and receive your first batch of curated mentorship candidates.')])
            MkCard(child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Container(width: 28, height: 28, alignment: Alignment.center, decoration: BoxDecoration(color: Mk.mint, borderRadius: BorderRadius.circular(8)), child: tx(s.$1, sz: 13, w: FontWeight.w800, c: Mk.mintText)), gapw(10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [tx(s.$2, sz: 12.5, w: FontWeight.w800, c: Mk.ink), tx(s.$3, sz: 10.5, c: Mk.muted, h: 1.35)]))])),
          MkBtn('Preview Submitted Profile', kind: BtnKind.outline, icon: Icons.badge_outlined, onTap: () => mkGo(context, const ProfileSetupScreen())),
          gap(10),
          MkBtn(widget.animated ? 'Explore Mentor Playbook & Code of Conduct' : 'Explore Mentor Playbook & Code of Conduct', kind: widget.animated ? BtnKind.black : BtnKind.teal, icon: Icons.menu_book_outlined, onTap: () => mkToast(context, 'Mentor playbook opens here')),
          gap(12),
          MkCard(child: Row(children: [
            const MkIconBox(Icons.headset_mic_outlined, tone: Tone.blue),
            gapw(10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [tx('Questions on your status?', sz: 12.5, w: FontWeight.w800, c: Mk.ink), tx('Desk response time: ~10 minutes', sz: 10.5, c: Mk.muted)])),
            GestureDetector(onTap: () => mkToast(context, 'Support chat opens here'), child: const MkChip('Chat Now', tone: Tone.dark)),
          ])),
          tx('WEINTERN ACADEMIC BOARD\nISO/IEC 27001 Certified • National Verification Framework Compliant', sz: 8.5, w: FontWeight.w700, c: Mk.muted, al: TextAlign.center),
        ]),
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text('You can sign in again any time to check your verification status.'),
        actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('Stay')), TextButton(onPressed: () { Navigator.pop(c); auth.logout(); }, child: const Text('Sign out'))],
      ),
    );
  }
}
