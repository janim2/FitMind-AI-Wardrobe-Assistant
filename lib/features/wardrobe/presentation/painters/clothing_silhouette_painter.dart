import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Draws a category-specific clothing silhouette outline over the camera feed.
/// [pulseValue] (0.0–1.0) drives the glow animation.
class ClothingSilhouettePainter extends CustomPainter {
  final String category;
  final double pulseValue;

  const ClothingSilhouettePainter({
    required this.category,
    required this.pulseValue,
  });

  // ── Painting ──────────────────────────────────────────────────────────────

  @override
  void paint(Canvas canvas, Size size) {
    // Subtle dark vignette — keeps the outline readable without hiding the feed
    final vignette = Paint()
      ..shader = RadialGradient(
        colors: [Colors.transparent, Colors.black.withAlpha(120)],
        stops: const [0.55, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), vignette);

    final paths = _buildPaths(size);

    for (final path in paths) {
      // Outer glow — pulses gently
      canvas.drawPath(
        path,
        Paint()
          ..color = Colors.white.withAlpha((60 * pulseValue).round())
          ..style = PaintingStyle.stroke
          ..strokeWidth = 18
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
      );

      // Inner soft glow
      canvas.drawPath(
        path,
        Paint()
          ..color = Colors.white.withAlpha((100 * pulseValue).round())
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );

      // Crisp white outline
      canvas.drawPath(
        path,
        Paint()
          ..color = Colors.white.withAlpha(220)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    // Corner tick marks at the silhouette bounding box
    _drawCornerTicks(canvas, size, paths);
  }

  /// Draws small L-shaped tick marks at the four corners of the combined
  /// bounding rect of all paths — giving a "viewfinder" feel.
  void _drawCornerTicks(Canvas canvas, Size size, List<Path> paths) {
    if (paths.isEmpty) return;
    Rect? combined;
    for (final p in paths) {
      final b = p.getBounds();
      combined = combined == null ? b : combined.expandToInclude(b);
    }
    if (combined == null || combined.isEmpty) return;

    final pad = 10.0;
    final r = combined.inflate(pad);
    final len = math.min(r.width, r.height) * 0.10;
    final paint = Paint()
      ..color = Colors.white.withAlpha(180)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // top-left
    canvas.drawLine(Offset(r.left, r.top + len), Offset(r.left, r.top), paint);
    canvas.drawLine(Offset(r.left, r.top), Offset(r.left + len, r.top), paint);
    // top-right
    canvas.drawLine(Offset(r.right - len, r.top), Offset(r.right, r.top), paint);
    canvas.drawLine(Offset(r.right, r.top), Offset(r.right, r.top + len), paint);
    // bottom-left
    canvas.drawLine(Offset(r.left, r.bottom - len), Offset(r.left, r.bottom), paint);
    canvas.drawLine(Offset(r.left, r.bottom), Offset(r.left + len, r.bottom), paint);
    // bottom-right
    canvas.drawLine(Offset(r.right, r.bottom - len), Offset(r.right, r.bottom), paint);
    canvas.drawLine(Offset(r.right, r.bottom), Offset(r.right - len, r.bottom), paint);
  }

  @override
  bool shouldRepaint(ClothingSilhouettePainter old) =>
      old.category != category || old.pulseValue != pulseValue;

  // ── Path dispatch ─────────────────────────────────────────────────────────

  List<Path> _buildPaths(Size s) => switch (category) {
        'T-Shirts' || 'Tops' || 'Shirts' || 'Activewear' => [_tshirtPath(s)],
        'Jackets' => _jacketPaths(s),
        'Coats' => _coatPaths(s),
        'Dresses' => [_dressPath(s)],
        'Trousers' => _trousersPaths(s),
        'Shorts' => _shortsPaths(s),
        'Shoes' => [_shoePath(s)],
        _ => [_accessoryPath(s)],
      };

  // ── Helpers ───────────────────────────────────────────────────────────────

  /// Converts normalised [0,1]×[0,1] coordinates to canvas positions within [r].
  static Offset _p(double nx, double ny, Rect r) =>
      Offset(r.left + nx * r.width, r.top + ny * r.height);

  /// Returns a Rect centred at (cx, cy) as fractions of [s].
  static Rect _rect(Size s, double cx, double cy, double wFrac, double hFrac) {
    final w = s.width * wFrac;
    final h = s.height * hFrac;
    return Rect.fromCenter(
      center: Offset(s.width * cx, s.height * cy),
      width: w,
      height: h,
    );
  }

  // ── T-shirt / Tops / Shirts / Activewear ─────────────────────────────────
  //
  //      ___
  //    /  U  \
  //   | neck  |
  //  /         \
  // |  sleeves  |
  //  \         /
  //   | body  |
  //    \_____/

  Path _tshirtPath(Size s) {
    final r = _rect(s, 0.50, 0.44, 0.82, 0.50);
    Offset p(double nx, double ny) => _p(nx, ny, r);

    return Path()
      // ── start at left neck base ──
      ..moveTo(p(0.37, 0.0).dx, p(0.37, 0.0).dy)
      // scoop neck curve
      ..quadraticBezierTo(p(0.50, 0.22).dx, p(0.50, 0.22).dy,
          p(0.63, 0.0).dx, p(0.63, 0.0).dy)
      // right collar → right shoulder
      ..lineTo(p(0.82, 0.07).dx, p(0.82, 0.07).dy)
      // right shoulder curve → sleeve tip
      ..quadraticBezierTo(p(0.93, 0.12).dx, p(0.93, 0.12).dy,
          p(1.0, 0.24).dx, p(1.0, 0.24).dy)
      // sleeve outer edge (down)
      ..lineTo(p(1.0, 0.47).dx, p(1.0, 0.47).dy)
      // sleeve inner → armhole
      ..quadraticBezierTo(p(0.90, 0.50).dx, p(0.90, 0.50).dy,
          p(0.78, 0.47).dx, p(0.78, 0.47).dy)
      // right body to hem
      ..lineTo(p(0.77, 1.0).dx, p(0.77, 1.0).dy)
      // hem
      ..lineTo(p(0.23, 1.0).dx, p(0.23, 1.0).dy)
      // left body
      ..lineTo(p(0.22, 0.47).dx, p(0.22, 0.47).dy)
      // left armhole → sleeve inner
      ..quadraticBezierTo(p(0.10, 0.50).dx, p(0.10, 0.50).dy,
          p(0.0, 0.47).dx, p(0.0, 0.47).dy)
      // left sleeve outer (up)
      ..lineTo(p(0.0, 0.24).dx, p(0.0, 0.24).dy)
      // left sleeve tip → left shoulder
      ..quadraticBezierTo(p(0.07, 0.12).dx, p(0.07, 0.12).dy,
          p(0.18, 0.07).dx, p(0.18, 0.07).dy)
      ..lineTo(p(0.37, 0.0).dx, p(0.37, 0.0).dy)
      ..close();
  }

  // ── Jacket ────────────────────────────────────────────────────────────────
  //
  //   /|  V  |\
  //  / |lapel| \
  // |  |_____|  |  (sleeves + lapels + body)
  //  \         /
  //   |_______|

  List<Path> _jacketPaths(Size s) {
    final r = _rect(s, 0.50, 0.46, 0.84, 0.54);
    Offset p(double nx, double ny) => _p(nx, ny, r);

    // Outer silhouette (body + sleeves)
    final outer = Path()
      ..moveTo(p(0.44, 0.06).dx, p(0.44, 0.06).dy)
      ..lineTo(p(0.18, 0.06).dx, p(0.18, 0.06).dy)
      ..quadraticBezierTo(p(0.08, 0.11).dx, p(0.08, 0.11).dy,
          p(0.0, 0.22).dx, p(0.0, 0.22).dy)
      ..lineTo(p(0.0, 0.44).dx, p(0.0, 0.44).dy)
      ..quadraticBezierTo(p(0.10, 0.47).dx, p(0.10, 0.47).dy,
          p(0.22, 0.44).dx, p(0.22, 0.44).dy)
      ..lineTo(p(0.22, 1.0).dx, p(0.22, 1.0).dy)
      ..lineTo(p(0.78, 1.0).dx, p(0.78, 1.0).dy)
      ..lineTo(p(0.78, 0.44).dx, p(0.78, 0.44).dy)
      ..quadraticBezierTo(p(0.90, 0.47).dx, p(0.90, 0.47).dy,
          p(1.0, 0.44).dx, p(1.0, 0.44).dy)
      ..lineTo(p(1.0, 0.22).dx, p(1.0, 0.22).dy)
      ..quadraticBezierTo(p(0.92, 0.11).dx, p(0.92, 0.11).dy,
          p(0.82, 0.06).dx, p(0.82, 0.06).dy)
      ..lineTo(p(0.56, 0.06).dx, p(0.56, 0.06).dy)
      // Right lapel → down
      ..lineTo(p(0.58, 0.44).dx, p(0.58, 0.44).dy)
      // gap — move to left lapel bottom
      ..moveTo(p(0.42, 0.44).dx, p(0.42, 0.44).dy)
      // Left lapel up → collar
      ..lineTo(p(0.44, 0.06).dx, p(0.44, 0.06).dy);

    // Center front seam below lapels
    final seam = Path()
      ..moveTo(p(0.50, 0.44).dx, p(0.50, 0.44).dy)
      ..lineTo(p(0.50, 1.0).dx, p(0.50, 1.0).dy);

    return [outer, seam];
  }

  // ── Coat ──────────────────────────────────────────────────────────────────
  // Like jacket but longer (hem near bottom of frame)

  List<Path> _coatPaths(Size s) {
    final r = _rect(s, 0.50, 0.49, 0.80, 0.64);
    Offset p(double nx, double ny) => _p(nx, ny, r);

    final outer = Path()
      ..moveTo(p(0.44, 0.04).dx, p(0.44, 0.04).dy)
      ..lineTo(p(0.18, 0.04).dx, p(0.18, 0.04).dy)
      ..quadraticBezierTo(p(0.07, 0.09).dx, p(0.07, 0.09).dy,
          p(0.0, 0.19).dx, p(0.0, 0.19).dy)
      ..lineTo(p(0.0, 0.40).dx, p(0.0, 0.40).dy)
      ..quadraticBezierTo(p(0.10, 0.43).dx, p(0.10, 0.43).dy,
          p(0.20, 0.40).dx, p(0.20, 0.40).dy)
      ..lineTo(p(0.20, 1.0).dx, p(0.20, 1.0).dy)
      ..lineTo(p(0.80, 1.0).dx, p(0.80, 1.0).dy)
      ..lineTo(p(0.80, 0.40).dx, p(0.80, 0.40).dy)
      ..quadraticBezierTo(p(0.90, 0.43).dx, p(0.90, 0.43).dy,
          p(1.0, 0.40).dx, p(1.0, 0.40).dy)
      ..lineTo(p(1.0, 0.19).dx, p(1.0, 0.19).dy)
      ..quadraticBezierTo(p(0.93, 0.09).dx, p(0.93, 0.09).dy,
          p(0.82, 0.04).dx, p(0.82, 0.04).dy)
      ..lineTo(p(0.56, 0.04).dx, p(0.56, 0.04).dy)
      ..lineTo(p(0.57, 0.40).dx, p(0.57, 0.40).dy)
      ..moveTo(p(0.43, 0.40).dx, p(0.43, 0.40).dy)
      ..lineTo(p(0.44, 0.04).dx, p(0.44, 0.04).dy);

    final seam = Path()
      ..moveTo(p(0.50, 0.40).dx, p(0.50, 0.40).dy)
      ..lineTo(p(0.50, 1.0).dx, p(0.50, 1.0).dy);

    return [outer, seam];
  }

  // ── Dress ─────────────────────────────────────────────────────────────────
  //
  //   \_  U  _/   ← spaghetti / cap straps
  //    |     |    ← fitted bodice
  //   /       \
  //  /  skirt  \  ← flared from waist
  // /___________\

  Path _dressPath(Size s) {
    final r = _rect(s, 0.50, 0.50, 0.70, 0.66);
    Offset p(double nx, double ny) => _p(nx, ny, r);

    return Path()
      // Left strap top
      ..moveTo(p(0.34, 0.0).dx, p(0.34, 0.0).dy)
      ..lineTo(p(0.28, 0.18).dx, p(0.28, 0.18).dy)
      // left bodice side
      ..lineTo(p(0.24, 0.40).dx, p(0.24, 0.40).dy)
      // skirt left flare — sweeping curve
      ..cubicTo(
        p(0.14, 0.62).dx, p(0.14, 0.62).dy,
        p(0.04, 0.82).dx, p(0.04, 0.82).dy,
        p(0.0, 1.0).dx, p(0.0, 1.0).dy,
      )
      // hem
      ..lineTo(p(1.0, 1.0).dx, p(1.0, 1.0).dy)
      // skirt right flare
      ..cubicTo(
        p(0.96, 0.82).dx, p(0.96, 0.82).dy,
        p(0.86, 0.62).dx, p(0.86, 0.62).dy,
        p(0.76, 0.40).dx, p(0.76, 0.40).dy,
      )
      // right bodice side
      ..lineTo(p(0.72, 0.18).dx, p(0.72, 0.18).dy)
      // right strap top
      ..lineTo(p(0.66, 0.0).dx, p(0.66, 0.0).dy)
      ..lineTo(p(0.56, 0.0).dx, p(0.56, 0.0).dy)
      // neckline curve
      ..quadraticBezierTo(p(0.50, 0.13).dx, p(0.50, 0.13).dy,
          p(0.44, 0.0).dx, p(0.44, 0.0).dy)
      ..lineTo(p(0.34, 0.0).dx, p(0.34, 0.0).dy)
      ..close();
  }

  // ── Trousers ──────────────────────────────────────────────────────────────
  //
  //  ________
  // |  waist |
  // | /    \ |
  // |/ legs  \|
  // ||      ||
  // ||      ||

  List<Path> _trousersPaths(Size s) {
    final r = _rect(s, 0.50, 0.50, 0.58, 0.66);
    Offset p(double nx, double ny) => _p(nx, ny, r);

    final outline = Path()
      // waistband left
      ..moveTo(p(0.0, 0.0).dx, p(0.0, 0.0).dy)
      ..lineTo(p(1.0, 0.0).dx, p(1.0, 0.0).dy)
      // right outer leg
      ..lineTo(p(1.0, 1.0).dx, p(1.0, 1.0).dy)
      // right inner → crotch
      ..lineTo(p(0.60, 1.0).dx, p(0.60, 1.0).dy)
      // crotch curve
      ..quadraticBezierTo(p(0.50, 0.50).dx, p(0.50, 0.50).dy,
          p(0.40, 1.0).dx, p(0.40, 1.0).dy)
      // left inner leg
      ..lineTo(p(0.0, 1.0).dx, p(0.0, 1.0).dy)
      ..close();

    // fly / centre seam
    final seam = Path()
      ..moveTo(p(0.50, 0.0).dx, p(0.50, 0.0).dy)
      ..lineTo(p(0.50, 0.34).dx, p(0.50, 0.34).dy);

    return [outline, seam];
  }

  // ── Shorts ────────────────────────────────────────────────────────────────

  List<Path> _shortsPaths(Size s) {
    final r = _rect(s, 0.50, 0.44, 0.62, 0.44);
    Offset p(double nx, double ny) => _p(nx, ny, r);

    final outline = Path()
      ..moveTo(p(0.0, 0.0).dx, p(0.0, 0.0).dy)
      ..lineTo(p(1.0, 0.0).dx, p(1.0, 0.0).dy)
      ..lineTo(p(1.0, 1.0).dx, p(1.0, 1.0).dy)
      ..lineTo(p(0.61, 1.0).dx, p(0.61, 1.0).dy)
      ..quadraticBezierTo(p(0.50, 0.60).dx, p(0.50, 0.60).dy,
          p(0.39, 1.0).dx, p(0.39, 1.0).dy)
      ..lineTo(p(0.0, 1.0).dx, p(0.0, 1.0).dy)
      ..close();

    final seam = Path()
      ..moveTo(p(0.50, 0.0).dx, p(0.50, 0.0).dy)
      ..lineTo(p(0.50, 0.38).dx, p(0.50, 0.38).dy);

    return [outline, seam];
  }

  // ── Shoe (top-down / flat-lay view) ──────────────────────────────────────
  //
  //      heel          toe
  //   ___                ___
  //  /   \______________/   \  <- rounded heel, pointed toe
  //  |   wider mid section   |
  //  \___/              \___/

  Path _shoePath(Size s) {
    // Horizontal frame — wide & short (top-down silhouette of a shoe)
    final r = _rect(s, 0.50, 0.48, 0.76, 0.34);
    Offset p(double nx, double ny) => _p(nx, ny, r);

    return Path()
      // Start: heel centre-left
      ..moveTo(p(0.0, 0.50).dx, p(0.0, 0.50).dy)
      // Heel top-left round
      ..quadraticBezierTo(
          p(0.0, 0.0).dx, p(0.0, 0.0).dy,
          p(0.14, 0.0).dx, p(0.14, 0.0).dy)
      // Top edge widens toward mid-foot, then tapers to pointed toe
      ..cubicTo(
          p(0.38, 0.0).dx, p(0.38, 0.0).dy,
          p(0.74, 0.04).dx, p(0.74, 0.04).dy,
          p(1.0, 0.50).dx, p(1.0, 0.50).dy)
      // Bottom edge — mirrors top, toe to heel
      ..cubicTo(
          p(0.74, 0.96).dx, p(0.74, 0.96).dy,
          p(0.38, 1.0).dx, p(0.38, 1.0).dy,
          p(0.14, 1.0).dx, p(0.14, 1.0).dy)
      // Heel bottom-right round back to start
      ..quadraticBezierTo(
          p(0.0, 1.0).dx, p(0.0, 1.0).dy,
          p(0.0, 0.50).dx, p(0.0, 0.50).dy)
      ..close();
  }

  // ── Accessories ───────────────────────────────────────────────────────────
  // Diamond (rotated square) frame — works for jewellery, bags, scarves, etc.

  Path _accessoryPath(Size s) {
    final w = s.width * 0.60;
    final cx = s.width / 2;
    final cy = s.height * 0.46;
    final hw = w / 2;
    final hh = w * 0.70 / 2; // slightly shorter

    return Path()
      ..moveTo(cx, cy - hh) // top
      ..lineTo(cx + hw, cy) // right
      ..lineTo(cx, cy + hh) // bottom
      ..lineTo(cx - hw, cy) // left
      ..close();
  }
}
