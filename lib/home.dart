part of 'main.dart';

class Home extends StatelessWidget {
  const Home({super.key});
  @override
  Widget build(BuildContext c) {
    final d = c.d;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: MediaQuery.disableAnimationsOf(c)
          ? Duration.zero
          : const Duration(milliseconds: 960),
      builder: (c, p, _) {
        Widget reveal(double start, Widget child) {
          final f = Curves.easeOutCubic.transform(
            ((p - start) / .56).clamp(0, 1),
          );
          return Opacity(
            opacity: f,
            child: Transform.translate(
              offset: Offset(0, (1 - f) * 12),
              child: child,
            ),
          );
        }

        final main = col([
          reveal(0, Balance(progress: Curves.easeOutCubic.transform(p))),
          reveal(
            .18,
            duo(
              action(
                'Passer un ordre',
                () => c.open(const Ticket()),
                symbol: LucideIcons.arrowLeftRight,
              ),
              action(
                'Mes relevés',
                () => statements(c),
                symbol: LucideIcons.fileText,
                soft: true,
              ),
            ),
          ),
        ], 14);
        final market = col([
          heading(c, 'Marché BRVM', 'Tout voir', () => d.go(1)),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (int i = 0; i < math.min(3, indices.length); i++) ...[
                if (i != 0) gap(8),
                Expanded(child: miniIndex(c, i)),
              ],
            ],
          ),
          gap(14),
          box(c, [
            heading(c, 'Mes valeurs', 'Portefeuille', () => d.go(2)),
            entries([for (final s in d.owned) stockRow(c, s)]),
          ], pad: 12),
        ]);
        return scroll(c, [
          col([main, reveal(.38, market)], 12),
          reveal(.44, note(c)),
        ]);
      },
    );
  }
}

Widget miniIndex(BuildContext c, int i) {
  final a = indices[i];
  return Semantics(
    label: a.$1,
    child: press(
      Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: c.paper,
          borderRadius: rad(22),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14111827),
              blurRadius: 18,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: col([
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 12, 9, 0),
            child: col([
              fit(
                t(
                  a.$1 == 'BRVM 30' ? a.$1 : a.$1.replaceFirst('BRVM ', ''),
                  12,
                  c.muted,
                  700,
                ),
              ),
              gap(3),
              fit(t(dec(a.$2), 18, c.ink, 800)),
              gap(1),
              fit(t(pct(a.$3), 12, c.sign(a.$3), 700)),
            ]),
          ),
          gap(6),
          SizedBox(
            height: 35,
            child: indexCurve(a, c.sign(a.$3), a.$2.round(), 25),
          ),
        ]),
      ),
      () => c.open(IndexPage(a, '1J')),
    ),
  );
}

class Balance extends StatelessWidget {
  final double progress;
  const Balance({super.key, required this.progress});

  @override
  Widget build(BuildContext c) {
    final d = c.d;
    final gain = d.gain;
    final gainColor = c.sign(gain);
    final cost = d.assets - gain;
    return LayoutBuilder(
      builder: (c, bounds) {
        final roomy = bounds.maxWidth >= 405;
        final pad = roomy ? 18.0 : 14.0;

        Widget amount(String label, int value, {bool right = false}) {
          final align = right ? Alignment.centerRight : Alignment.centerLeft;
          return MergeSemantics(
            child: col([
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: align,
                child: t(label, roomy ? 14 : 12.5, c.muted, 600),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: align,
                child: t(d.money(value), roomy ? 19 : 16, c.ink, 800),
              ),
            ], 4),
          );
        }

        final amountSize = roomy ? 42.0 : 36.0;
        final titleSize = roomy ? 15.0 : 14.0;
        final sign = gain > 0 && !d.hidden ? '+' : '';
        final gainIndicator = fit(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              t(
                '$sign${d.money(gain)}',
                roomy ? 16 : 14,
                d.hidden ? c.ink : gainColor,
                800,
              ),
              if (!d.hidden && cost > 0) ...[
                gap(7),
                Tooltip(
                  message:
                      'Plus-value rapportée au coût d’acquisition des titres',
                  child: delta(c, 100 * gain / cost),
                ),
              ],
            ],
          ),
        );

        Widget card(List<Widget> children) => Container(
          padding: EdgeInsets.all(pad),
          decoration: BoxDecoration(
            color: c.paper,
            borderRadius: rad(22),
            boxShadow: const [
              BoxShadow(
                color: Color(0x14111827),
                blurRadius: 24,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: col(children, 8),
        );
        Widget mark(IconData icon) => Container(
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: c.chip, borderRadius: rad(12)),
          child: Icon(icon, size: 16, color: c.ink),
        );
        final total = d.hidden
            ? t('••••••', amountSize, c.ink, 800)
            : Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: numF((d.total * progress).round()),
                      style: TextStyle(
                        color: c.ink,
                        fontSize: amountSize,
                        fontWeight: FontWeight.w800,
                        fontVariations: const [FontVariation('wght', 800)],
                        fontFeatures: const [FontFeature.tabularFigures()],
                        letterSpacing: -1.2,
                      ),
                    ),
                    TextSpan(
                      text: ' FCFA',
                      style: TextStyle(
                        fontSize: roomy ? 20 : 16,
                        color: c.muted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              );

        return col([
          duo(
            card([
              mark(LucideIcons.pieChart),
              amount('Total portefeuille', d.assets),
            ]),
            card([
              mark(LucideIcons.wallet),
              amount('Liquidités totales', d.cash),
            ]),
          ),
          card([
            row(mark(LucideIcons.landmark), eye(c, c.muted)),
            amount('Liquidités disponibles', d.free),
            amount('Liquidités réservées', d.reserved),
          ]),
          card([
            row(
              t('Valeur totale du compte', titleSize, c.ink, 800),
              const SizedBox.shrink(),
            ),
            fit(total),
            Row(
              children: [
                Expanded(
                  child: t(
                    gain < 0 ? 'Moins-value latente' : 'Plus-value latente',
                    13,
                    c.muted,
                    600,
                  ),
                ),
                gainIndicator,
              ],
            ),
            SizedBox(
              height: 72,
              child: indexCurve(indices.first, const Color(0xff0E2C58), 472, 40),
            ),
          ]),
        ], 12);
      },
    );
  }
}

Widget stockMark(BuildContext c, Stock s, [double size = 38]) {
  final idx = stocks.indexOf(s);
  final bg = [
    const Color(0xff087c75),
    const Color(0xfffa7208),
    const Color(0xff06834c),
    const Color(0xffba2542),
    const Color(0xff535fbe),
    const Color(0xff135c95),
    const Color(0xff7e5aa8),
  ][idx % 7];
  return ExcludeSemantics(
    child: Container(
      alignment: Alignment.center,
      width: size,
      height: size,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: idx == 0
          ? const Icon(LucideIcons.radio, size: 22, color: white)
          : t(
              switch (s.code) {
                'BOAS' => 'BOA',
                'SIBC' => 'SIB',
                'ORAC' => 'O',
                _ => s.code.substring(0, 2),
              },
              idx == 1
                  ? 18
                  : idx < 4
                  ? 11
                  : 13,
              white,
              800,
            ),
    ),
  );
}

Widget stockRow(
  BuildContext c,
  Stock s, {
  bool favorite = false,
  bool volume = false,
}) => press(
  Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: LayoutBuilder(
      builder: (c, b) => Row(
        children: [
          stockMark(c, s, 36),
          gap(9),
          Expanded(
            flex: 5,
            child: col([
              t(s.name, 14, c.ink, 800),
              t(s.code, 12, c.muted, 600),
            ], 2),
          ),
          if (!favorite && b.maxWidth >= 270 || b.maxWidth >= 390) ...[
            gap(6),
            SizedBox(
              width: b.maxWidth > 400 ? 98 : 55,
              height: 28,
              child: CustomPaint(
                painter: CurvePaint(
                  series(s.change, s.price, count: 24),
                  c.sign(s.change),
                  mini: true,
                ),
              ),
            ),
          ],
          gap(7),
          Expanded(
            flex: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                fit(t(fcfa(volume ? s.turnover : s.price), 14, c.ink, 800)),
                gap(2),
                t(pct(s.change), 12, c.sign(s.change), 700),
              ],
            ),
          ),
          if (favorite)
            SizedBox(
              width: 36,
              child: IconButton(
                padding: EdgeInsets.zero,
                tooltip: 'Favori ${s.code}',
                onPressed: () => c.d.fav(s),
                icon: Icon(
                  c.d.favorites.contains(s.code)
                      ? Icons.star_rounded
                      : Icons.star_outline_rounded,
                  size: 23,
                  color: c.d.favorites.contains(s.code)
                      ? const Color(0xfff1ac31)
                      : c.muted,
                ),
              ),
            ),
        ],
      ),
    ),
  ),
  () => c.open(StockPage(s)),
);
Widget indexRow(BuildContext c, Benchmark a, [String period = '1J']) => press(
  Padding(
    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 2),
    child: Row(
      children: [
        Expanded(
          child: col([
            t(a.$1, 14, c.ink, 800),
            t('${dec(a.$2)} pts', 13, c.muted, 600),
          ], 3),
        ),
        gap(4),
        SizedBox(
          width: 64,
          height: 28,
          child: indexCurve(a, c.sign(a.$3), a.$2.round(), 26),
        ),
        gap(12),
        delta(c, a.$3),
      ],
    ),
  ),
  () => c.open(IndexPage(indices.firstWhere((b) => b.$1 == a.$1), period)),
);
