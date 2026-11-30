import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:g1455/g1455.dart';

const studioInk = Color(0xFF151C2E);
const studioIvory = Color(0xFFF0F0FA);
const studioLavender = Color(0xFFB8ACFF);
const studioGrape = Color(0xFF523B9C);
const studioCoral = Color(0xFFF3918E);

ThemeData chessTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final colors =
      ColorScheme.fromSeed(
        seedColor: studioGrape,
        brightness: brightness,
      ).copyWith(
        primary: dark ? studioLavender : studioGrape,
        onPrimary: dark ? studioInk : Colors.white,
        surface: dark ? studioInk : studioIvory,
        onSurface: dark ? const Color(0xFFF3F1FF) : studioInk,
        onSurfaceVariant: dark
            ? const Color(0xFFD4CFE6)
            : const Color(0xFF504967),
      );
  return ThemeData(
    colorScheme: colors,
    fontFamily: 'WorkSans',
    scaffoldBackgroundColor: Colors.transparent,
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surface.withValues(alpha: 0.55),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
    ),
  );
}

class ChessGlass extends StatelessWidget {
  const ChessGlass({
    super.key,
    required this.child,
    this.radius = 24,
    this.padding = const EdgeInsets.all(18),
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final borderRadius = BorderRadius.circular(radius);
    final baseFinish = dark
        ? GlassFinish.regularDark
        : GlassFinish.regularLight;
    return GlassSurface(
      borderRadius: borderRadius,
      finish: baseFinish.copyWith(
        tint: theme.colorScheme.surface.withValues(alpha: dark ? 0.32 : 0.42),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          border: Border.all(
            color: dark ? const Color(0x26E6DCFF) : const Color(0xCDFFFFFF),
          ),
        ),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class ChessDialog extends StatelessWidget {
  const ChessDialog({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: Colors.transparent,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    constraints: const BoxConstraints(maxWidth: 420),
    child: ChessGlass(
      radius: 28,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                title,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            const SizedBox(height: 14),
            ...children,
          ],
        ),
      ),
    ),
  );
}

class StudioWallpaper extends StatelessWidget {
  const StudioWallpaper({super.key});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: CustomPaint(
        painter: _WallpaperPainter(Theme.of(context).brightness),
        child: const SizedBox.expand(),
      ),
    ),
  );
}

class _WallpaperPainter extends CustomPainter {
  const _WallpaperPainter(this.brightness);

  final Brightness brightness;

  @override
  void paint(Canvas canvas, Size size) {
    final dark = brightness == Brightness.dark;
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = dark ? studioInk : studioIvory);
    final glow = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.76, -0.68),
        radius: 0.85,
        colors: dark
            ? const [Color(0xFF424375), Color(0x00424375)]
            : const [Color(0xFFDACBFF), Color(0x00DACBFF)],
      ).createShader(rect);
    canvas.drawRect(rect, glow);
    final near = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-1, 0.8),
        radius: 1,
        colors: dark
            ? const [Color(0xFF173A45), Color(0x00173A45)]
            : const [Color(0xFFBBE1DE), Color(0x00BBE1DE)],
      ).createShader(rect);
    canvas.drawRect(rect, near);

    final line = Paint()
      ..color = (dark ? studioLavender : studioGrape).withValues(alpha: 0.095)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final center = Offset(size.width * 0.84, size.height * 0.29);
    for (var i = 1; i <= 3; i++) {
      final radius = size.shortestSide * (0.25 + i * 0.16);
      canvas.drawCircle(center, radius, line);
    }
  }

  @override
  bool shouldRepaint(_WallpaperPainter oldDelegate) =>
      oldDelegate.brightness != brightness;
}

class ProfessorMark extends StatelessWidget {
  const ProfessorMark({
    super.key,
    required this.asset,
    required this.size,
    this.greet = false,
  });

  static const mainAsset = 'assets/images/poketmaister_professor.png';

  final String asset;
  final double size;
  final bool greet;

  @override
  Widget build(BuildContext context) {
    final portrait = Image.asset(
      asset,
      width: size,
      height: size,
      excludeFromSemantics: true,
    );
    if (!greet || MediaQuery.disableAnimationsOf(context)) return portrait;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 520),
      child: portrait,
      builder: (context, progress, child) => Transform.translate(
        offset: Offset(0, -5 * math.sin(math.pi * progress)),
        child: Transform.rotate(
          angle: 0.085 * math.sin(2 * math.pi * progress) * (1 - progress),
          alignment: Alignment.bottomCenter,
          child: child,
        ),
      ),
    );
  }
}

class KingMark extends StatelessWidget {
  const KingMark({super.key, this.size = 48});
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      painter: _KingPainter(Theme.of(context).brightness),
      size: Size.square(size),
    ),
  );
}

class _KingPainter extends CustomPainter {
  const _KingPainter(this.brightness);

  final Brightness brightness;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100, size.height / 100);
    final dark = brightness == Brightness.dark;
    final body = Paint()..color = dark ? Colors.white : const Color(0xFF151423);
    final face = Paint()..color = dark ? studioInk : Colors.white;
    final cheek = Paint()..color = studioCoral;

    void round(double x, double y, double w, double h, double r, Paint paint) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
        paint,
      );
    }

    round(43, 7, 14, 31, 5, body);
    round(34, 16, 32, 12, 5, body);
    final mantle = Path()
      ..moveTo(25, 39)
      ..quadraticBezierTo(50, 28, 75, 39)
      ..cubicTo(91, 44, 82, 57, 71, 66)
      ..quadraticBezierTo(67, 73, 69, 78)
      ..lineTo(31, 78)
      ..quadraticBezierTo(33, 73, 29, 66)
      ..cubicTo(18, 57, 9, 44, 25, 39)
      ..close();
    canvas.drawPath(mantle, body);
    round(25, 73, 50, 11, 5, body);
    round(19, 86, 62, 9, 4, body);
    round(36, 50, 6, 9, 3, face);
    round(58, 50, 6, 9, 3, face);
    canvas.drawCircle(const Offset(29, 59), 3, cheek);
    canvas.drawCircle(const Offset(71, 59), 3, cheek);
    canvas.drawArc(
      const Rect.fromLTWH(45, 54, 10, 10),
      0,
      3.14159,
      false,
      Paint()
        ..color = face.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_KingPainter oldDelegate) =>
      oldDelegate.brightness != brightness;
}
