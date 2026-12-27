import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Colours measured from the reference image (pixel samples).
class Hd {
  static const ink = Color(0xFF020828); // headings, numbers
  static const navy = Color(0xFF0A1F5C);
  static const label = Color(0xFF0B1030); // card labels, small text
  static const name = Color(0xFF323C60); // user name under the greeting
  static const blue = Color(0xFF030F6B); // "Explore All", "View All"
  static const slate = Color(0xFF3D4B74); // inactive nav icons
  static const slateText = Color(0xFF37405F); // inactive nav labels
  static const active = Color(0xFF022187); // active nav icon
  static const activeText = Color(0xFF14288A);
  static const underline = Color(0xFF3959B7);
  static const tealBar = Color(0xFF0895A6);
  static const amber = Color(0xFFF4A62A);
  static const muted = Color(0xFF64748B);
  static const border = Color(0xFFDCE5F0);
  static const bgTop = Color(0xFFF9FAFE);
  static const bgBottom = Color(0xFFF3F4F9);
  // kept for older code
  static const navy2 = Color(0xFF1E3C8F);
  static const teal = Color(0xFF0895A6);
}

const hdShadow = [BoxShadow(color: Color(0x1A1B3A8F), blurRadius: 18, offset: Offset(0, 6))];

// ---------------------------------------------------------------- header
/// Logo image cut from the reference (assets/images/logo.png).
class HdLogo extends StatelessWidget {
  const HdLogo({super.key});
  @override
  Widget build(BuildContext context) => Image.asset('assets/images/logo.png', width: 164.6, filterQuality: FilterQuality.high);
}

/// Navy circle with cyan rim, cap and books cut from the reference (assets/images/hero.png).
/// Use as a direct child of a Stack.
Widget hdHero() => Positioned(
      top: 0,
      right: 0,
      child: Image.asset('assets/images/hero.png', width: 159.5, filterQuality: FilterQuality.high),
    );

/// Whole top block: hero art, logo, bell with badge, avatar, greeting and name.
class HdHeader extends StatelessWidget {
  const HdHeader({super.key, required this.greeting, required this.name, required this.initials, required this.badge, required this.onBell, required this.onAvatar});
  final String greeting;
  final String name;
  final String initials;
  final int badge;
  final VoidCallback onBell;
  final VoidCallback onAvatar;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 130,
        child: Stack(clipBehavior: Clip.none, children: [
          hdHero(),
          const Positioned(left: 18.8, top: 18.3, child: HdLogo()),
          Positioned(
            right: 72.4,
            top: 41.4,
            child: GestureDetector(
              onTap: onBell,
              child: SizedBox(
                width: 29,
                height: 29,
                child: Stack(clipBehavior: Clip.none, children: [
                  const Icon(Icons.notifications_none_rounded, size: 29, color: Colors.white),
                  if (badge > 0)
                    Positioned(
                      right: 0,
                      top: 1,
                      child: Container(
                        constraints: const BoxConstraints(minWidth: 13, minHeight: 13),
                        alignment: Alignment.center,
                        padding: const EdgeInsets.all(1.5),
                        decoration: const BoxDecoration(color: Color(0xFFF71F27), shape: BoxShape.circle),
                        child: Text(badge > 9 ? '9+' : '$badge', style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w800, height: 1.1)),
                      ),
                    ),
                ]),
              ),
            ),
          ),
          Positioned(
            right: 12,
            top: 34.4,
            child: GestureDetector(
              onTap: onAvatar,
              child: Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF0A2A6C),
                  border: Border.all(color: const Color(0xFFD7DCE3), width: 2.4),
                ),
                child: Text(initials, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
              ),
            ),
          ),
          Positioned(
            left: 20,
            top: 91,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(greeting, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Hd.ink, height: 1.2)),
              Text(name, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w500, color: Hd.name, height: 1.3)),
            ]),
          ),
        ]),
      );
}

// ---------------------------------------------------------------- section title
class HdSection extends StatelessWidget {
  const HdSection(this.title, {super.key, this.action, this.onAction, this.top = 16});
  final String title;
  final String? action;
  final VoidCallback? onAction;
  final double top;
  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(0, top, 0, 10),
        child: Row(children: [
          Container(width: 4, height: 18, decoration: BoxDecoration(color: Hd.tealBar, borderRadius: BorderRadius.circular(3))),
          const SizedBox(width: 10),
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Hd.ink)),
          const Spacer(),
          if (action != null)
            GestureDetector(
              onTap: onAction,
              child: Row(children: [
                Text(action!, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Hd.blue)),
                const SizedBox(width: 4),
                const Icon(Icons.arrow_forward, size: 16, color: Hd.blue),
              ]),
            ),
        ]),
      );
}

// ---------------------------------------------------------------- stat card
/// [color] is the middle tone of the icon circle; [tint] is the soft glow in the bottom-left corner.
class HdStatCard extends StatelessWidget {
  const HdStatCard({super.key, required this.icon, required this.color, required this.tint, required this.value, required this.label, required this.onTap});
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
          height: 50,
          padding: const EdgeInsets.only(left: 12, right: 8),
          decoration: BoxDecoration(
            gradient: RadialGradient(center: const Alignment(-0.8, 1.2), radius: 1.1, colors: [tint, Colors.white], stops: const [0.0, 0.85]),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white, width: 1.2),
            boxShadow: hdShadow,
          ),
          child: Row(children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [Color.lerp(color, Colors.white, 0.2)!, color, Color.lerp(color, Colors.black, 0.45)!], stops: const [0.0, 0.5, 1.0], begin: Alignment.topLeft, end: Alignment.bottomRight),
                shape: BoxShape.circle,
                border: Border.all(color: Color.lerp(color, Colors.white, 0.7)!.withAlpha(210), width: 1.6),
                boxShadow: [BoxShadow(color: color.withAlpha(80), blurRadius: 8, offset: const Offset(0, 3))],
              ),
              child: Icon(icon, color: Colors.white, size: 21),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(value, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: Hd.ink, height: 1.05)),
                Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5, color: Hd.label, fontWeight: FontWeight.w500, height: 1.15)),
              ]),
            ),
            const Icon(Icons.chevron_right_rounded, size: 20, color: Hd.ink),
          ]),
        ),
      );
}

// ---------------------------------------------------------------- upcoming class
/// Dark navy header strip with the white class card overlapping it.
class HdUpcoming extends StatelessWidget {
  const HdUpcoming({super.key, required this.child, required this.onViewAll});
  final Widget child;
  final VoidCallback onViewAll;
  @override
  Widget build(BuildContext context) => Stack(children: [
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: 52,
          child: Container(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF032866), Color(0xFF022458), Color(0xFF0B4288), Color(0xFF021B45), Color(0xFF021A44)],
                stops: [0.0, 0.55, 0.72, 0.79, 1.0],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(border: Border.all(color: Colors.white, width: 1.3), borderRadius: BorderRadius.circular(6)),
                child: const Icon(Icons.calendar_month_rounded, size: 15, color: Colors.white),
              ),
              const SizedBox(width: 10),
              const Text('Upcoming Class', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
              const Spacer(),
              GestureDetector(
                onTap: onViewAll,
                child: const Row(children: [
                  Text('View All', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                  SizedBox(width: 4),
                  Icon(Icons.arrow_forward, size: 16, color: Colors.white),
                ]),
              ),
            ]),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 36),
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: hdShadow),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(children: [
                Positioned(
                  right: -70,
                  top: -50,
                  child: Container(
                    width: 250,
                    height: 250,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(center: Alignment(0.45, -0.35), radius: 0.7, colors: [Color(0xFF76DEEC), Color(0xFFBDEEF5), Color(0x00D7F4F9)], stops: [0.0, 0.45, 1.0]),
                    ),
                  ),
                ),
                Padding(padding: const EdgeInsets.all(12), child: child),
              ]),
            ),
          ),
        ),
      ]);
}

class _AtomPainter extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    const cyan = Color(0xFF61DAFB);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s.width * 0.055
      ..color = cyan;
    final ctr = Offset(s.width / 2, s.height / 2);
    for (var i = 0; i < 3; i++) {
      c.save();
      c.translate(ctr.dx, ctr.dy);
      c.rotate(i * math.pi / 3);
      c.drawOval(Rect.fromCenter(center: Offset.zero, width: s.width, height: s.height * 0.38), p);
      c.restore();
    }
    c.drawCircle(ctr, s.width * 0.07, Paint()..color = cyan);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class HdAtom extends StatelessWidget {
  const HdAtom({super.key, this.size = 40});
  final double size;
  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(size, size), painter: _AtomPainter());
}

/// Navy course tile (atom logo for React courses, code icon otherwise).
class HdCourseTile extends StatelessWidget {
  const HdCourseTile({super.key, required this.label, this.react = false});
  final String label;
  final bool react;
  @override
  Widget build(BuildContext context) => Container(
        width: 70,
        height: 68,
        padding: const EdgeInsets.fromLTRB(5, 6, 5, 5),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF074688), Color(0xFF01204D)], begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [BoxShadow(color: Color(0x4D01204D), blurRadius: 8, offset: Offset(0, 4))],
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          react ? const HdAtom(size: 36) : const Icon(Icons.code_rounded, color: Color(0xFF61DAFB), size: 34),
          const SizedBox(height: 4),
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFFF3FCFE), fontSize: 10.5, fontWeight: FontWeight.w700)),
        ]),
      );
}

class HdJoinButton extends StatelessWidget {
  const HdJoinButton({super.key, required this.label, required this.onTap, this.width, this.height = 34});
  final String label;
  final VoidCallback onTap;
  final double? width;
  final double height;
  @override
  Widget build(BuildContext context) => Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Ink(
            width: width,
            height: height,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF01A4A9), Color(0xFF017578)], begin: Alignment.topCenter, end: Alignment.bottomCenter),
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [BoxShadow(color: Color(0x66017578), blurRadius: 10, offset: Offset(0, 4))],
            ),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 22),
              const SizedBox(width: 4),
              Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12.5)),
            ]),
          ),
        ),
      );
}

// ---------------------------------------------------------------- quick action tile
class HdQuickTile extends StatelessWidget {
  const HdQuickTile({super.key, required this.label, required this.icon, required this.bg, required this.fg, required this.onTap});
  final String label; // may contain "\n" for two lines
  final IconData icon;
  final Color bg;
  final Color fg;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          height: 62,
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [Color.lerp(bg, Colors.white, 0.4)!, bg], begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xB3FFFFFF), width: 1.2),
            boxShadow: [BoxShadow(color: bg.withAlpha(150), blurRadius: 10, offset: const Offset(0, 4))],
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, size: 22, color: fg),
            const SizedBox(height: 3),
            Text(label, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w500, color: Hd.label, height: 1.15)),
          ]),
        ),
      );
}

// ---------------------------------------------------------------- bottom navigation
/// Full-width white bar with rounded top corners and an underline under the active tab.
class HdBottomBar extends StatelessWidget {
  const HdBottomBar({super.key, required this.index, required this.onTap, required this.items});
  final int index;
  final void Function(int) onTap;
  final List<(IconData, String)> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        boxShadow: [BoxShadow(color: Color(0x1F1E2A5A), blurRadius: 18, offset: Offset(0, -3))],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.only(top: 9, bottom: 2),
          child: Row(children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onTap(i),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Icon(items[i].$1, size: 25, color: i == index ? Hd.active : Hd.slate),
                    const SizedBox(height: 2),
                    Text(items[i].$2, style: TextStyle(fontSize: 11, fontWeight: i == index ? FontWeight.w800 : FontWeight.w500, color: i == index ? Hd.activeText : Hd.slateText)),
                    const SizedBox(height: 6),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      height: 3.5,
                      width: i == index ? 54 : 0,
                      decoration: BoxDecoration(color: Hd.underline, borderRadius: BorderRadius.circular(3)),
                    ),
                  ]),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}
