import 'package:flutter/material.dart';

const brandForest = Color(0xFF183C32);
const brandPine = Color(0xFF285848);
const brandMoss = Color(0xFF738A62);
const brandSand = Color(0xFFD5B57B);
const brandCanvas = Color(0xFFF4F1E8);
const brandInk = Color(0xFF202923);

/// RentLoop's own mark: a shared outdoor shelter framed by a circular rental loop.
class RentLoopMark extends StatelessWidget {
  const RentLoopMark({super.key, this.size = 42, this.onDark = false});
  final double size;
  final bool onDark;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _MarkPainter(onDark: onDark),
  );
}

class RentLoopWordmark extends StatelessWidget {
  const RentLoopWordmark({
    super.key,
    this.compact = false,
    this.onDark = false,
  });
  final bool compact;
  final bool onDark;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      RentLoopMark(size: compact ? 34 : 43, onDark: onDark),
      SizedBox(width: compact ? 8 : 11),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'RentLoop',
            style: TextStyle(
              color: onDark ? Colors.white : brandForest,
              fontSize: compact ? 20 : 24,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.8,
            ),
          ),
          if (!compact)
            Text(
              'PAYLAŞ · KİRALA · YENİDEN KULLAN',
              style: TextStyle(
                color: onDark ? Colors.white70 : brandPine,
                fontSize: 8.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.1,
              ),
            ),
        ],
      ),
    ],
  );
}

class BrandWallpaper extends StatelessWidget {
  const BrandWallpaper({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      const ColoredBox(color: brandCanvas),
      const Positioned.fill(child: CustomPaint(painter: _WallpaperPainter())),
      Positioned(
        right: -56,
        top: 90,
        child: Opacity(opacity: .045, child: RentLoopMark(size: 250)),
      ),
      Positioned(
        left: 17,
        bottom: 112,
        child: Icon(
          Icons.terrain_rounded,
          size: 38,
          color: brandForest.withValues(alpha: .055),
        ),
      ),
      Positioned(
        right: 21,
        top: 300,
        child: Icon(
          Icons.backpack_outlined,
          size: 28,
          color: brandForest.withValues(alpha: .065),
        ),
      ),
      Positioned(
        left: 42,
        top: 390,
        child: Icon(
          Icons.local_fire_department_outlined,
          size: 23,
          color: brandForest.withValues(alpha: .055),
        ),
      ),
      child,
    ],
  );
}

class BrandPhotoBanner extends StatelessWidget {
  const BrandPhotoBanner({
    super.key,
    required this.image,
    required this.eyebrow,
    required this.title,
    required this.caption,
    this.height = 210,
  });
  final String image, eyebrow, title, caption;
  final double height;

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(27),
      boxShadow: const [
        BoxShadow(
          color: Color(0x251B2D23),
          blurRadius: 22,
          offset: Offset(0, 9),
        ),
      ],
    ),
    child: Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(image, fit: BoxFit.cover),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x180B1D17), Color(0xBB0D211A)],
              stops: [0.25, 1],
            ),
          ),
        ),
        Positioned(
          left: 17,
          top: 15,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            decoration: BoxDecoration(
              color: brandCanvas.withValues(alpha: .93),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const RentLoopMark(size: 19),
                const SizedBox(width: 6),
                Text(
                  eyebrow,
                  style: const TextStyle(
                    color: brandForest,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: .5,
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          left: 19,
          right: 19,
          bottom: 17,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                  height: 1.08,
                  letterSpacing: -.7,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                caption,
                style: const TextStyle(
                  color: Color(0xFFE9E6D9),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter({required this.onDark});
  final bool onDark;
  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final base = Paint()
      ..color = onDark ? const Color(0xFFF3EBDD) : brandForest;
    final accent = Paint()..color = brandSand;
    final fg = Paint()..color = onDark ? brandForest : const Color(0xFFF3EBDD);
    canvas.drawCircle(Offset(r, r), r, base);
    canvas.drawArc(
      Rect.fromCircle(center: Offset(r, r), radius: r * .79),
      -.55,
      4.42,
      false,
      Paint()
        ..color = onDark ? brandForest : const Color(0xFFD7E0CF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * .045
        ..strokeCap = StrokeCap.round,
    );
    final tent = Path()
      ..moveTo(r * .48, r * 1.35)
      ..lineTo(r, r * .58)
      ..lineTo(r * 1.52, r * 1.35)
      ..close();
    canvas.drawPath(tent, Paint()..color = onDark ? brandForest : brandSand);
    final door = Path()
      ..moveTo(r * .86, r * 1.35)
      ..lineTo(r, r * .96)
      ..lineTo(r * 1.14, r * 1.35)
      ..close();
    canvas.drawPath(door, fg);
    canvas.drawCircle(Offset(r * 1.54, r * .38), size.width * .07, accent);
  }

  @override
  bool shouldRepaint(covariant _MarkPainter oldDelegate) =>
      oldDelegate.onDark != onDark;
}

class _WallpaperPainter extends CustomPainter {
  const _WallpaperPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final ink = Paint()
      ..color = brandForest.withValues(alpha: .045)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (double y = 20; y < size.height; y += 64) {
      for (double x = 14 + (y % 2) * 23; x < size.width; x += 64) {
        final p = Path()
          ..moveTo(x - 6, y + 5)
          ..lineTo(x, y - 5)
          ..lineTo(x + 6, y + 5);
        canvas.drawPath(p, ink);
        canvas.drawLine(Offset(x, y - 5), Offset(x, y + 5), ink);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _WallpaperPainter oldDelegate) => false;
}
