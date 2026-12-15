import 'package:flutter/material.dart';
import 'package:weintern_core/weintern_core.dart';
import '../app/routes.dart';
import '../app/services.dart';
import '../app/theme.dart';
import '../widgets/common.dart';

class _Opt {
  const _Opt(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// 9 steps: 1 education, 2 skills, 3 college, 4 background, 5 interests,
/// 6 experience, 7 career goal, 8 language, 9 resume (optional).
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _total = 9;
  final _pc = PageController();
  final _college = TextEditingController();
  int _i = 0;
  bool _busy = false;

  String? education, gradYear, background, experience, careerGoal;
  String lang = 'en';
  final Set<String> skills = {};
  final Set<String> interests = {};

  static const _education = [
    _Opt('10th Pass', Icons.looks_one_outlined),
    _Opt('12th Pass', Icons.looks_two_outlined),
    _Opt('Diploma', Icons.workspace_premium_outlined),
    _Opt('Graduate', Icons.school_outlined),
    _Opt('Post Graduate', Icons.account_balance_outlined),
    _Opt('Other', Icons.more_horiz),
  ];
  static const _skills = ['Python', 'Java', 'C++', 'HTML', 'CSS', 'JavaScript', 'React', 'Angular', 'Node.js', 'SQL', 'Data Analysis', 'Machine Learning'];
  static const _years = ['2025', '2026', '2027', '2028', '2029', '2030'];
  static const _background = [
    _Opt('Technical', Icons.computer_outlined),
    _Opt('Non-Technical', Icons.palette_outlined),
  ];
  static const _interests = ['Full Stack', 'AI / ML', 'Python', 'Java', 'Data Science', 'Cybersecurity', 'App Development', 'Cloud', 'UI/UX', 'Digital Marketing'];
  static const _experience = [
    _Opt('Beginner', Icons.eco_outlined),
    _Opt('Intermediate', Icons.trending_up),
    _Opt('Advanced', Icons.rocket_launch_outlined),
  ];
  static const _goals = [
    _Opt('Software Development', Icons.code),
    _Opt('Data Science', Icons.bar_chart),
    _Opt('UI/UX Design', Icons.design_services_outlined),
    _Opt('Cloud Computing', Icons.cloud_outlined),
    _Opt('Cybersecurity', Icons.shield_outlined),
    _Opt('Other', Icons.more_horiz),
  ];
  static const _langs = [_Opt('English', Icons.language), _Opt('हिंदी', Icons.translate)];

  @override
  void dispose() {
    _pc.dispose();
    _college.dispose();
    super.dispose();
  }

  bool get _canNext {
    switch (_i) {
      case 0:
        return education != null;
      case 1:
        return skills.isNotEmpty;
      case 2:
        return _college.text.trim().length >= 2 && gradYear != null;
      case 3:
        return background != null;
      case 4:
        return interests.isNotEmpty;
      case 5:
        return experience != null;
      case 6:
        return careerGoal != null;
      default:
        return true;
    }
  }

  void _go(int to) {
    setState(() => _i = to);
    _pc.animateToPage(to, duration: const Duration(milliseconds: 280), curve: Curves.easeOut);
  }

  Future<void> _next() async {
    if (_i < _total - 1) {
      FocusScope.of(context).unfocus();
      _go(_i + 1);
      return;
    }
    setState(() => _busy = true);
    try {
      await api.patch('/auth/profile', {
        'education': education,
        'skills': skills.toList(),
        'college': _college.text.trim(),
        'graduationYear': gradYear,
        'background': background,
        'interests': interests.toList(),
        'experience': experience,
        'careerGoal': careerGoal,
        'language': lang,
      });
      if (lang == 'hi' && locale.lang != 'hi') locale.toggle();
      await auth.restore();
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, Routes.home, (r) => false);
    } catch (e) {
      if (mounted) showMsg(context, e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // ---- building blocks
  Widget _page(String title, String sub, Widget body) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, height: 1.25)),
          const SizedBox(height: 8),
          Text(sub, style: const TextStyle(color: AppColors.muted, fontSize: 14)),
          const SizedBox(height: 20),
          Expanded(child: SingleChildScrollView(child: body)),
        ]),
      );

  Widget _single(List<_Opt> opts, String? value, void Function(String) pick) => Column(children: [
        for (final o in opts)
          GestureDetector(
            onTap: () => setState(() => pick(o.label)),
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              decoration: BoxDecoration(
                color: value == o.label ? AppColors.tint : Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: value == o.label ? AppColors.teal : AppColors.border, width: value == o.label ? 1.6 : 1),
              ),
              child: Row(children: [
                Icon(o.icon, size: 20, color: AppColors.tealDark),
                const SizedBox(width: 12),
                Expanded(child: Text(o.label, style: const TextStyle(fontSize: 15))),
                Icon(value == o.label ? Icons.radio_button_checked : Icons.radio_button_unchecked, color: value == o.label ? AppColors.tealDark : AppColors.border),
              ]),
            ),
          ),
      ]);

  Widget _chips(List<String> items, Set<String> selected) => Wrap(spacing: 10, runSpacing: 12, children: [
        for (final s in items)
          GestureDetector(
            onTap: () => setState(() => selected.contains(s) ? selected.remove(s) : selected.add(s)),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: selected.contains(s) ? AppColors.teal : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: selected.contains(s) ? AppColors.teal : AppColors.border),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text(s, style: TextStyle(color: selected.contains(s) ? Colors.white : AppColors.navy, fontWeight: FontWeight.w500)),
                if (selected.contains(s)) ...[const SizedBox(width: 6), const Icon(Icons.check_circle, size: 16, color: Colors.white)],
              ]),
            ),
          ),
      ]);

  Widget _collegeStep() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        AppTextField(controller: _college, hint: 'College / Institution name', icon: Icons.apartment_outlined, onChanged: (_) => setState(() {})),
        const SizedBox(height: 6),
        const Text('Graduation year', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        Wrap(spacing: 10, runSpacing: 12, children: [
          for (final y in _years)
            ChoiceChip(
              label: Text(y),
              selected: gradYear == y,
              selectedColor: AppColors.teal,
              labelStyle: TextStyle(color: gradYear == y ? Colors.white : AppColors.navy),
              onSelected: (_) => setState(() => gradYear = y),
            ),
        ]),
      ]);

  Widget _resumeStep() => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
        child: const Column(children: [
          Icon(Icons.description_outlined, size: 44, color: AppColors.teal),
          SizedBox(height: 10),
          Text('Resume upload is coming soon', style: TextStyle(fontWeight: FontWeight.w700)),
          SizedBox(height: 6),
          Text('You can add or build a resume later from your profile.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted)),
          // TODO(prd): file_picker + upload to the backend
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final last = _i == _total - 1;
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 24, 0),
            child: Row(children: [
              IconButton(onPressed: _i == 0 ? null : () => _go(_i - 1), icon: Icon(Icons.arrow_back, color: _i == 0 ? Colors.transparent : AppColors.navy)),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(value: (_i + 1) / _total, minHeight: 6, backgroundColor: AppColors.tint, color: AppColors.teal),
                ),
              ),
              const SizedBox(width: 10),
              Text('${_i + 1}/$_total', style: const TextStyle(fontSize: 12, color: AppColors.muted)),
            ]),
          ),
          Expanded(
            child: PageView(
              controller: _pc,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _page('What is your current education level?', 'Select the highest level of education you have completed.', _single(_education, education, (v) => education = v)),
                _page('What are your key skills?', 'Select the skills you have knowledge in.', _chips(_skills, skills)),
                _page('Where do you study?', 'Tell us about your college or institution.', _collegeStep()),
                _page('What is your background?', 'This helps us suggest the right courses.', _single(_background, background, (v) => background = v)),
                _page('What do you want to learn?', 'Pick the topics you are interested in.', _chips(_interests, interests)),
                _page('How would you rate your experience?', 'Choose the level that fits you best.', _single(_experience, experience, (v) => experience = v)),
                _page('What are your career goals?', 'Select your preferred career path.', _single(_goals, careerGoal, (v) => careerGoal = v)),
                _page('Preferred language', 'You can change this any time in Settings.', _single(_langs, lang == 'hi' ? 'हिंदी' : 'English', (v) => lang = v == 'हिंदी' ? 'hi' : 'en')),
                _page('Add your resume', 'Optional. You can skip this step.', _resumeStep()),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
            child: PrimaryButton(label: last ? 'Finish' : 'Next', loading: _busy, onPressed: _canNext ? _next : null),
          ),
        ]),
      ),
    );
  }
}
