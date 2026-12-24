part of 'main.dart';

class Ring extends CustomPainter {
  final List<double> shares;
  Ring(this.shares);
  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(8);
    double angle = -math.pi * .5;
    for (int i = 0; i < shares.length; i++) {
      final sweep = shares[i] * 2 * math.pi;
      canvas.drawArc(
        rect,
        angle + .022,
        sweep - .044,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 14
          ..color = accent[i],
      );
      angle += sweep;
    }
  }

  @override
  bool shouldRepaint(Ring old) => false;
}

Widget funds(BuildContext c) {
  final d = c.d;
  return box(c, [
    t('Liquidités', 18, c.ink, 800),
    gap(6),
    stat(c, 'Disponible', d.money(d.free)),
    stat(c, 'Réservée', d.money(d.reserved)),
    stat(c, 'Totale', d.money(d.cash)),
    const Divider(),
    stat(c, 'Titres', d.money(d.assets)),
    stat(c, 'Total général', d.money(d.total), c.link),
  ]);
}

Widget positions(BuildContext c) {
  final d = c.d;
  return box(c, [
    heading(c, 'Positions', 'Résultats', () => c.open(const Results())),
    entries([
      for (final s in d.owned)
        press(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                stockMark(c, s, 34),
                gap(9),
                Expanded(
                  child: col([
                    fit(t(s.name, 14, c.ink, 800)),
                    fit(
                      t(
                        '${d.units(s.qty)} × ${fcfa(s.price)}',
                        12,
                        c.muted,
                        600,
                      ),
                    ),
                  ], 2),
                ),
                gap(6),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      fit(t(d.money(s.value), 14, c.ink, 800)),
                      t(pct(s.change), 12, c.sign(s.change)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          () => c.open(StockPage(s)),
        ),
    ]),
  ]);
}

class Account extends StatefulWidget {
  const Account({super.key});
  @override
  State<Account> createState() => _AccountState();
}

class _AccountState extends State<Account> {
  int period = 1;
  @override
  Widget build(BuildContext c) {
    final d = c.d, items = d.owned.toList();
    final shares = items.map((s) => s.value / d.assets).toList();
    return scroll(c, [
      t('Portefeuille', 25, c.ink, 800),
      pair(
        c,
        col([
          Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xff0E2C58), Color(0xff245493)],
              ),
              borderRadius: rad(24),
            ),
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 19),
            child: col([
              row(t('Valeur totale du compte', 13, white, 600), eye(c, white)),
              fit(t(d.money(d.total), 30, white, 800)),
              gap(16),
              ClipRRect(
                borderRadius: rad(6),
                child: Row(
                  children: [
                    for (int i = 0; i < shares.length; i++)
                      Expanded(
                        flex: (shares[i] * 1000).round(),
                        child: Container(
                          height: 7,
                          color: [
                            const Color(0xff779fff),
                            const Color(0xffffb266),
                            const Color(0xff58e9c3),
                            const Color(0xffce9aff),
                          ][i],
                        ),
                      ),
                  ],
                ),
              ),
              gap(16),
              duo(
                col([
                  t('Plus-value latente', 12, white, 500),
                  fit(t(d.money(d.gain), 15, const Color(0xff79f2cf), 800)),
                ], 4),
                col([
                  t('Dividendes reçus', 12, white, 500),
                  fit(t(d.money(d.dividends), 15, white, 800)),
                ], 4),
              ),
            ]),
          ),
          if (!c.wide) positions(c),
          funds(c),
          box(c, [
            t('Répartition des titres', 18, c.ink, 800),
            gap(16),
            Row(
              children: [
                CustomPaint(size: const Size.square(96), painter: Ring(shares)),
                gap(18),
                Expanded(
                  child: col([
                    for (int i = 0; i < items.length; i++)
                      Row(
                        children: [
                          Icon(Icons.circle, size: 10, color: accent[i]),
                          gap(7),
                          Expanded(child: t(items[i].code, 12, c.muted)),
                          t('${dec(shares[i] * 100)} %', 12, c.ink, 800),
                        ],
                      ),
                  ], 9),
                ),
              ],
            ),
          ]),
        ], 14),
        col([
          if (c.wide) positions(c),
          box(c, [
            t('Compte et BRVM Composite', 17, c.ink, 800),
            if (live) simulated(c, 'Comparaison simulée'),
            t('Variation depuis le début de la période', 12, c.muted, 600),
            Plot(
              [1.14, 2.08, 14.26][period],
              405,
              periods[period],
              compare: periodChange(1.24, periods[period], 349),
            ),
            tabs(c, periods, period, (x) => setState(() => period = x)),
          ], space: 12),
        ], 14),
      ),
      note(c),
    ]);
  }
}

class Results extends StatelessWidget {
  const Results({super.key});
  @override
  Widget build(BuildContext c) {
    final d = c.d;
    return page(c, 'Résultats', [
      box(c, [
        row(t('Plus-value latente', 15, c.muted), eye(c)),
        t(d.money(d.gain), 25, c.sign(d.gain), 800),
      ]),
      for (final s in d.owned)
        box(c, [
          row(
            t(s.name, 17, c.ink, 800),
            delta(c, 100 * s.gain / (s.cost * s.qty)),
          ),
          stat(c, 'Prix de revient', d.money(s.cost * s.qty)),
          stat(c, 'Valorisation', d.money(s.value)),
          stat(c, 'Résultat latent', d.money(s.gain), c.sign(s.gain)),
        ]),
    ]);
  }
}
