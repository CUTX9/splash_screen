import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ─────────────────────────────────────────────
//  PLANGO Splash Screen
//  Frame 1 – Black screen + #2D5A44 grid icon (static)
//  Frame 2 – Black screen + #2D5A44 grid icon (rotates & springs in)
//  Frame 3 – Dark green gradient bg + black icon + HELLO slides in
//  Font: Plus Jakarta Sans ExtraBold size 48
// ─────────────────────────────────────────────

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {

  // Frame 2
  late AnimationController _frame2Ctrl;
  late Animation<double> _iconRotate;
  late Animation<double> _iconScale;
  late Animation<double> _iconFade;

  // Frame 3
  late AnimationController _frame3BgCtrl;
  late AnimationController _frame3TextCtrl;
  late Animation<double> _bgFade;
  late Animation<double> _helloSlide;
  late Animation<double> _helloFade;

  int _frame = 1;

  static const Color kIconColor = Color(0xFF2D5A44);

  @override
  void initState() {
    super.initState();
    _buildControllers();
    _runSequence();
  }

  void _buildControllers() {
    // ── Frame 2 ──
    _frame2Ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _iconRotate = Tween<double>(
      begin: -270 * 3.14159 / 180,
      end: 0,
    ).animate(CurvedAnimation(
      parent: _frame2Ctrl,
      curve: const Interval(0.0, 0.75, curve: Curves.easeOut),
    ));

    _iconScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.08, end: 1.1), weight: 55),
      TweenSequenceItem(tween: Tween(begin: 1.1, end: 0.97), weight: 25),
      TweenSequenceItem(tween: Tween(begin: 0.97, end: 1.0), weight: 20),
    ]).animate(CurvedAnimation(
      parent: _frame2Ctrl,
      curve: Curves.easeInOut,
    ));

    _iconFade = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
      parent: _frame2Ctrl,
      curve: const Interval(0.0, 0.35, curve: Curves.easeIn),
    ));

    // ── Frame 3 bg ──
    _frame3BgCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _bgFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _frame3BgCtrl, curve: Curves.easeIn),
    );

    // ── Frame 3 HELLO ──
    _frame3TextCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 680),
    );

    _helloSlide = Tween<double>(begin: 130, end: 0).animate(
      CurvedAnimation(parent: _frame3TextCtrl, curve: Curves.easeOut),
    );

    _helloFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _frame3TextCtrl, curve: Curves.easeOut),
    );
  }

  Future<void> _runSequence() async {
    // Frame 1 – static
    await Future.delayed(const Duration(milliseconds: 3));
    if (!mounted) return;
    setState(() => _frame = 1);
    await Future.delayed(const Duration(milliseconds: 900));

    // Frame 2 – rotate & spring
    await Future.delayed(const Duration(milliseconds: 3));
    if (!mounted) return;
    setState(() => _frame = 2);
    await _frame2Ctrl.forward();
    await Future.delayed(const Duration(milliseconds: 200));

    // Frame 3 – gradient + HELLO
    await Future.delayed(const Duration(milliseconds: 3));
    if (!mounted) return;
    setState(() => _frame = 3);
    await _frame3BgCtrl.forward();
    await _frame3TextCtrl.forward();

    // Hold then navigate
    await Future.delayed(const Duration(milliseconds: 1800));
    if (mounted) {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 500),
          pageBuilder: (_, __, ___) => const HomeScreen(),
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
        ),
      );
    }
  }

  @override
  void dispose() {
    _frame2Ctrl.dispose();
    _frame3BgCtrl.dispose();
    _frame3TextCtrl.dispose();
    super.dispose();
  }

  // ── Grid Icon ──
  Widget _buildGridIcon({required Color color}) {
    const double cellSize = 14;
    const double gap = 3;
    return SizedBox(
      width: 31,
      height: 31,
      child: Row(
        children: [
          Container(
            width: cellSize,
            height: 31,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: gap),
          Column(
            children: [
              Container(
                width: cellSize,
                height: cellSize,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: gap),
              Container(
                width: cellSize,
                height: cellSize,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── HELLO text style ──
  TextStyle get _helloStyle => GoogleFonts.plusJakartaSans(
    color: Colors.white,
    fontSize: 48,
    fontWeight: FontWeight.w800,
    letterSpacing: 5,
  );

  // ── Frame 1 ──
  Widget _buildFrame1() {
    return Container(
      color: Colors.black,
      child: Center(
        child: _buildGridIcon(color: kIconColor),
      ),
    );
  }

  // ── Frame 2 ──
  Widget _buildFrame2() {
    return Container(
      color: Colors.black,
      child: Center(
        child: AnimatedBuilder(
          animation: _frame2Ctrl,
          builder: (_, __) => Opacity(
            opacity: _iconFade.value,
            child: Transform.rotate(
              angle: _iconRotate.value,
              child: Transform.scale(
                scale: _iconScale.value,
                child: _buildGridIcon(color: kIconColor),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Frame 3 ──
  Widget _buildFrame3() {
    return Stack(
      children: [
        AnimatedBuilder(
          animation: _frame3BgCtrl,
          builder: (_, __) => Opacity(
            opacity: _bgFade.value,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF0a3d2e),
                    Color(0xFF051a13),
                    Colors.black,
                  ],
                  stops: [0.0, 0.5, 1.0],
                ),
              ),
            ),
          ),
        ),
        Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _buildGridIcon(color: Colors.black),
              const SizedBox(width: 18),
              AnimatedBuilder(
                animation: _frame3TextCtrl,
                builder: (_, __) => Transform.translate(
                  offset: Offset(_helloSlide.value, 0),
                  child: Opacity(
                    opacity: _helloFade.value,
                    child: Text('HELLO', style: _helloStyle),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 1),
        child: KeyedSubtree(
          key: ValueKey(_frame),
          child: switch (_frame) {
            1 => _buildFrame1(),
            2 => _buildFrame2(),
            _ => _buildFrame3(),
          },
        ),
      ),
    );
  }
}

// ── Placeholder Home Screen ──
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Text(
          'PLANGO',
          style: TextStyle(
            color: Color(0xFF2D5A44),
            fontSize: 32,
            letterSpacing: 8,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}