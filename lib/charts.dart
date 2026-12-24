part of 'main.dart';

// Chemins déterministes, ancrés sur la variation de chaque période.
List<double> series(double end, int seed, {int count = 54}) {
  final r = math.Random(seed.abs() + 19);
  double x = 0;
  final a = List.generate(
    count,
    (i) => i == 0 ? 0.0 : x += (r.nextDouble() - .49) * (.34 + .14 * end.abs()),
  );
  final last = a.last;
  return List.generate(count, (i) => a[i] + (end - last) * i / (count - 1));
}

class CurvePaint extends CustomPainter {
  final List<double> values;
  final List<double>? benchmark;
  final Color color;
  final int? cursor;
  final bool volume, mini;
  CurvePaint(
    this.values,
    this.color, {
    this.cursor,
    this.volume = false,
    this.benchmark,
    this.mini = false,
  });
  @override
  void paint(Canvas canvas, Size sz) {
    final all = [...values, ...?benchmark];
    final min = all.reduce(math.min), max = all.reduce(math.max);
    final w = sz.width,
        h = sz.height * (volume ? 0.78 : 1),
        p = mini ? 2.0 : 9.0;
    final dx = (w - 2 * p) / (values.length - 1);
    Offset pt(int i, double v) => Offset(
      p + i * dx,
      h - p - (h - 2 * p) * (v - min) / math.max(max - min, .0001),
    );
    if (!mini) {
      for (int j = 0; j < 5; j++) {
        final y = p + j * (h - 2 * p) / 4;
        canvas.drawLine(
          Offset(0, y),
          Offset(w, y),
          Paint()..color = color.withValues(alpha: .12),
        );
      }
      if (volume) {
        final r = math.Random(42);
        for (int i = 0; i < values.length; i++) {
          final x = p + i * dx;
          canvas.drawLine(
            Offset(x, sz.height),
            Offset(
              x,
              sz.height - (.15 + r.nextDouble() * .8) * (sz.height - h),
            ),
            Paint()
              ..color = color.withValues(alpha: .34)
              ..strokeWidth = dx * .65,
          );
        }
      }
    }
    void draw(List<double> data, Color ink, bool main) {
      final path = Path();
      for (int i = 0; i < data.length; i++) {
        final a = pt(i, data[i]);
        if (i == 0) {
          path.moveTo(a.dx, a.dy);
        } else {
          path.lineTo(a.dx, a.dy);
        }
      }
      if (main) {
        final area = Path.from(path)
          ..lineTo(w - p, h)
          ..lineTo(p, h)
          ..close();
        canvas.drawPath(
          area,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [ink.withValues(alpha: .20), ink.withValues(alpha: 0)],
            ).createShader(Offset.zero & Size(w, h)),
        );
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = mini ? 1.65 : 2.4
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round
          ..color = ink,
      );
      if (!mini) {
        final v = cursor ?? data.length - 1, at = pt(v, data[v]);
        if (cursor != null && main)
          canvas.drawLine(
            Offset(at.dx, 0),
            Offset(at.dx, h),
            Paint()..color = ink.withValues(alpha: .5),
          );
        canvas.drawCircle(at, 7, Paint()..color = ink.withValues(alpha: .15));
        canvas.drawCircle(at, 3.6, Paint()..color = ink);
      }
    }

    if (benchmark != null) draw(benchmark!, const Color(0xffe39942), false);
    draw(values, color, true);
  }

  @override
  bool shouldRepaint(CurvePaint old) => true;
}
