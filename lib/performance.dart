part of 'main.dart';

double periodChange(double daily, String period, int seed) {
  if (period == '1J') return daily;
  final multiplier = {
    '1S': 1.5,
    '1M': 2.3,
    '3M': 3.5,
    '6M': 6.0,
    '1A': 9.0,
    'Tout': 16.0,
  }[period]!;
  return daily * multiplier + (seed % 7 - 3) * .48;
}

String stamp(String period, double f) {
  final start = DateTime(sessionDay.year, sessionDay.month, sessionDay.day, 10);
  final minutes = {
    '1J': 270,
    '1S': 10080,
    '1M': 43200,
    '3M': 131040,
    '6M': 263520,
    '1A': 525600,
    'Tout': 1576800,
  }[period]!;
  final time = start
      .add(const Duration(minutes: 270))
      .subtract(Duration(minutes: (minutes * (1 - f)).round()));
  return DateFormat(
    period == '1J'
        ? 'HH:mm'
        : period == 'Tout'
        ? 'dd/MM/yy'
        : 'dd/MM',
    'fr',
  ).format(time);
}

class Plot extends StatefulWidget {
  final double end, base;
  final int seed;
  final String period;
  final bool relative, volume, index;
  final double? compare;
  final History? real;
  const Plot(
    this.end,
    this.seed,
    this.period, {
    super.key,
    this.base = 100,
    this.relative = true,
    this.volume = false,
    this.index = false,
    this.compare,
    this.real,
  });
  @override
  State<Plot> createState() => _PlotState();
}

class _PlotState extends State<Plot> {
  int? cursor;
  @override
  void didUpdateWidget(Plot old) {
    super.didUpdateWidget(old);
    if (old.period != widget.period || old.seed != widget.seed) cursor = null;
  }

  @override
  Widget build(BuildContext c) {
    final real = widget.real;
    final a = real != null
        ? [for (final e in real) 100 * (e.$2 / real.first.$2 - 1)]
        : series(
            widget.end,
            widget.seed + widget.period.codeUnits.reduce((a, b) => a + b),
          );
    String at(double f) => real != null
        ? day(real[(f * (real.length - 1)).round()].$1).substring(0, 5)
        : stamp(widget.period, f);
    final b = widget.compare == null
        ? null
        : series(
            widget.compare!,
            349 + widget.period.codeUnits.reduce((a, b) => a + b),
          );
    final i = math.min(cursor ?? a.length - 1, a.length - 1);
    final price = widget.base * (100 + a[i]) / (100 + widget.end);
    final label = widget.relative
        ? pct(a[i])
        : widget.index
        ? '${dec(price)} pts'
        : fcfa(price.round());
    final ink = b == null ? c.sign(widget.end) : c.link;
    return col([
      Wrap(
        spacing: 10,
        runSpacing: 4,
        children: [
          t(at(i / (a.length - 1)), 13, c.muted),
          t(b == null ? label : 'Compte  $label', 13, ink, 800),
          if (b != null)
            t('BRVM  ${pct(b[i])}', 13, const Color(0xffc08025), 800),
        ],
      ),
      LayoutBuilder(
        builder: (c, r) {
          void move(Offset pos) => setState(
            () => cursor = ((pos.dx - 9) / (r.maxWidth - 18) * (a.length - 1))
                .round()
                .clamp(0, a.length - 1),
          );
          return Semantics(
            label: 'Évolution ${widget.period}, $label',
            onIncrease: () =>
                setState(() => cursor = math.min(i + 1, a.length - 1)),
            onDecrease: () => setState(() => cursor = math.max(i - 1, 0)),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (e) => move(e.localPosition),
              onHorizontalDragUpdate: (e) => move(e.localPosition),
              onDoubleTap: () => setState(() => cursor = null),
              child: CustomPaint(
                size: Size(r.maxWidth, widget.volume ? 203 : 155),
                painter: CurvePaint(
                  a,
                  ink,
                  benchmark: b,
                  volume: widget.volume,
                  cursor: cursor,
                ),
              ),
            ),
          );
        },
      ),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [for (int j = 0; j < 4; j++) t(at(j / 3), 11, c.muted, 600)],
      ),
    ], 7);
  }
}

class IndexPage extends StatefulWidget {
  final Benchmark a;
  final String initial;
  const IndexPage(this.a, this.initial, {super.key});
  @override
  State<IndexPage> createState() => _IndexState();
}

class _IndexState extends State<IndexPage> {
  late int period = periods.indexOf(widget.initial);

  Widget liveIndex(BuildContext c, String title, double level, double daily) {
    const spans = ['1 mois', '3 mois', 'Tout'];
    final all = history[title] ?? const [];
    final from = switch (period) {
      0 => DateTime(sessionDay.year, sessionDay.month - 1, sessionDay.day),
      1 => DateTime(sessionDay.year, sessionDay.month - 3, sessionDay.day),
      _ => DateTime(0),
    };
    final part = all.where((e) => !e.$1.isBefore(from)).toList();
    final change = part.length < 2
        ? 0.0
        : 100 * (part.last.$2 / part.first.$2 - 1);
    return page(c, title, [
      box(c, [
        t('Séance du $session', 13, c.muted),
        row(t('${dec(level)} pts', 26, c.ink, 800), delta(c, daily)),
        if (part.length < 2)
          t('Historique non fourni pour cet indice.', 13, c.muted, 600)
        else ...[
          row(t('Sur la période', 13, c.muted, 600), delta(c, change)),
          Plot(
            change,
            level.round(),
            spans[period],
            base: part.last.$2,
            index: true,
            relative: false,
            real: part,
          ),
          tabs(c, spans, period, (x) => setState(() => period = x)),
        ],
      ], space: 14),
      note(c),
    ]);
  }

  @override
  Widget build(BuildContext c) {
    final (title, level, daily) = widget.a;
    final known = live && (history[title]?.length ?? 0) > 1;
    if (known) return liveIndex(c, title, level, daily);
    final v = periodChange(daily, periods[period], level.round());
    return page(c, title, [
      box(c, [
        t(session, 13, c.muted),
        row(t('${dec(level)} pts', 26, c.ink, 800), delta(c, v)),
        if (live)
          simulated(
            c,
            period == 0 ? 'Courbe simulée' : 'Courbe et variation simulées',
          ),
        Plot(
          v,
          level.round(),
          periods[period],
          base: level,
          index: true,
          relative: false,
        ),
        tabs(c, periods, period, (x) => setState(() => period = x)),
      ], space: 14),
      t(
        'Faites glisser le doigt sur la courbe pour lire un niveau. Touchez deux fois pour revenir au dernier point.',
        13,
        c.muted,
        500,
      ),
      note(c),
    ]);
  }
}
