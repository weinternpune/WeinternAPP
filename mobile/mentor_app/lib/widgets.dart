import 'package:flutter/material.dart';
import 'theme.dart';

/// Text logo. Replace with Image.asset('assets/logo.png') when you have the file.
class MentorLogo extends StatelessWidget {
  const MentorLogo({super.key});
  @override
  Widget build(BuildContext context) => const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(clipBehavior: Clip.none, children: [
            Padding(
              padding: EdgeInsets.only(top: 10, right: 26),
              child: Text.rich(TextSpan(
                style: TextStyle(fontSize: 31, fontWeight: FontWeight.w900, color: M.navy, letterSpacing: -1),
                children: [
                  TextSpan(text: 'W'),
                  TextSpan(text: 'e', style: TextStyle(color: M.tealBar)),
                  TextSpan(text: 'intern'),
                ],
              )),
            ),
            Positioned(right: 0, top: 0, child: Icon(Icons.trending_up, size: 26, color: M.amber)),
          ]),
          Text('Learn • Intern • Grow', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: M.navy)),
        ],
      );
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.action, this.onAction});
  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(0, 22, 0, 12),
        child: Row(children: [
          Container(width: 4, height: 22, decoration: BoxDecoration(color: M.tealBar, borderRadius: BorderRadius.circular(3))),
          const SizedBox(width: 10),
          Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: M.navy)),
          const Spacer(),
          if (action != null)
            GestureDetector(
              onTap: onAction,
              child: Row(children: [
                Text(action!, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: M.navy2)),
                const SizedBox(width: 4),
                const Icon(Icons.arrow_forward, size: 16, color: M.navy2),
              ]),
            ),
        ]),
      );
}

class StatCard extends StatelessWidget {
  const StatCard({super.key, required this.icon, required this.color, required this.tint, required this.value, required this.label, required this.onTap});
  final IconData icon;
  final Color color;
  final Color tint;
  final String value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [Colors.white, Colors.white, tint], stops: const [0.0, 0.4, 1.0], begin: Alignment.centerLeft, end: Alignment.centerRight),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white, width: 1.5),
            boxShadow: softShadow,
          ),
          child: Row(children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [color, Color.lerp(color, Colors.black, 0.18)!], begin: Alignment.topLeft, end: Alignment.bottomRight),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: M.navy, height: 1.1)),
                Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: M.muted, fontWeight: FontWeight.w600)),
              ]),
            ),
            const Icon(Icons.chevron_right_rounded, size: 22, color: M.navy),
          ]),
        ),
      );
}

class GradientButton extends StatelessWidget {
  const GradientButton({super.key, required this.label, required this.icon, required this.onTap, this.width});
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final double? width;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Ink(
            width: width,
            height: 46,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF5A9A9C), Color(0xFF3B7C82)], begin: Alignment.topCenter, end: Alignment.bottomCenter),
              borderRadius: BorderRadius.circular(14),
              boxShadow: const [BoxShadow(color: Color(0x553B7C82), blurRadius: 12, offset: Offset(0, 5))],
            ),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(icon, color: Colors.white, size: 24),
              const SizedBox(width: 6),
              Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
            ]),
          ),
        ),
      );
}
