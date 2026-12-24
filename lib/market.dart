part of 'main.dart';

const tools = ['Top 5', 'Palmarès', 'Ticker', 'Échanges exceptionnels'];
const sorts = ['Rang', 'Cours', 'Variation', 'Volume', 'Nom'];
const ranges = ['Toutes', 'Hausses', 'Baisses', 'Favoris'];
List<Stock> searchStocks(String q, int filter, int sort, Set<String> fav) {
  String norm(String s) => s
      .toLowerCase()
      .replaceAll(RegExp('[éèê]'), 'e')
      .replaceAll('ô', 'o')
      .replaceAll('î', 'i');
  final out = stocks
      .where(
        (s) =>
            norm('${s.name} ${s.code}').contains(norm(q.trim())) &&
            switch (filter) {
              1 => s.change > 0,
              2 => s.change < 0,
              3 => fav.contains(s.code),
              _ => true,
            },
      )
      .toList();
  out.sort(
    (a, b) => switch (sort) {
      1 => b.price.compareTo(a.price),
      2 => b.change.compareTo(a.change),
      3 => b.volume.compareTo(a.volume),
      4 => a.name.compareTo(b.name),
      _ => stocks.indexOf(a).compareTo(stocks.indexOf(b)),
    },
  );
  return out;
}

class Market extends StatefulWidget {
  const Market({super.key});
  @override
  State<Market> createState() => _MarketState();
}

class _MarketState extends State<Market> {
  int section = 0, period = 0, sort = 0, filter = 0;
  String q = '';
  @override
  Widget build(BuildContext c) {
    final periodName = periods[period];
    final list = searchStocks(q, filter, sort, c.d.favorites);
    final sum = stocks.fold<int>(0, (v, s) => v + s.turnover);
    final ups = stocks.where((s) => s.change > 0).length;
    final downs = stocks.where((s) => s.change < 0).length;
    final neutral = stocks.length - ups - downs;
    final colors = [
      const Color(0xff6deac4),
      const Color(0xffb3c5e5),
      const Color(0xffff8599),
    ];
    final trend = colors[1 - indices.first.$3.sign.toInt()];
    return scroll(c, [
      row(
        t('Marché BRVM', 25, c.ink, 800),
        PopupMenuButton<int>(
          tooltip: 'Outils du marché',
          onSelected: (i) => c.open(Board(i)),
          itemBuilder: (_) => [
            for (int i = 0; i < tools.length; i++)
              PopupMenuItem(
                value: i,
                child: Row(
                  children: [
                    Icon(
                      [
                        LucideIcons.trendingUp,
                        LucideIcons.listOrdered,
                        LucideIcons.activity,
                        LucideIcons.zap,
                      ][i],
                      size: 18,
                      color: c.link,
                    ),
                    gap(),
                    Flexible(child: t(tools[i], 14, c.ink)),
                  ],
                ),
              ),
          ],
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(color: c.chip, borderRadius: rad(24)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(LucideIcons.layoutGrid, size: 16, color: c.link),
                gap(6),
                t('Outils', 13, c.link),
              ],
            ),
          ),
        ),
      ),
      tabs(
        c,
        ['Actions', 'Obligations', 'Indices', 'Secteurs'],
        section,
        (i) => setState(() => section = i),
      ),
      if (section == 0) ...[
        press(
          Container(
            padding: const EdgeInsets.fromLTRB(17, 15, 17, 16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xff0E2C58), Color(0xff245493)],
              ),
              borderRadius: rad(23),
            ),
            child: col([
              row(
                t('BRVM Composite', 14, white, 700),
                t(
                  marketStatus.isEmpty ? session : '$session · $marketStatus',
                  12,
                  const Color(0xffC8D8F4),
                  500,
                ),
              ),
              gap(5),
              Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: col([
                      fit(t('${dec(indices.first.$2)} pts', 26, white, 800)),
                      gap(2),
                      t(pct(indices.first.$3), 14, trend, 800),
                    ]),
                  ),
                  gap(10),
                  Expanded(
                    flex: 4,
                    child: SizedBox(
                      height: 51,
                      child: indexCurve(indices.first, trend, 472, 54),
                    ),
                  ),
                ],
              ),
              gap(12),
              row(
                t(
                  live ? 'Transactions (estimation)' : 'Transactions',
                  12,
                  const Color(0xffC8D8F4),
                  600,
                ),
                t(fcfa(sum), 13, white, 700),
              ),
              gap(16),
              ClipRRect(
                borderRadius: rad(5),
                child: Row(
                  children: [
                    for (int i = 0; i < 3; i++)
                      Expanded(
                        flex: [ups, neutral, downs][i],
                        child: Container(height: 5, color: colors[i]),
                      ),
                  ],
                ),
              ),
              gap(8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (int i = 0; i < 3; i++)
                    Flexible(
                      child: fit(
                        t(
                          [
                            '$ups hausses',
                            '$neutral stables',
                            '$downs baisses',
                          ][i],
                          12,
                          colors[i],
                          700,
                        ),
                      ),
                    ),
                ],
              ),
            ]),
          ),
          () => c.open(IndexPage(indices.first, '1J')),
        ),
        TextFormField(
          initialValue: q,
          decoration: const InputDecoration(
            prefixIcon: Icon(LucideIcons.search, size: 20),
            hintText: 'Nom ou symbole',
          ),
          onChanged: (v) => setState(() => q = v),
        ),
        tabs(c, ranges, filter, (i) => setState(() => filter = i)),
        row(
          t(
            '${list.length} valeur${list.length == 1 ? '' : 's'}',
            17,
            c.ink,
            800,
          ),
          PopupMenuButton<int>(
            tooltip: 'Trier les actions',
            initialValue: sort,
            onSelected: (v) => setState(() => sort = v),
            itemBuilder: (_) => [
              for (int j = 0; j < sorts.length; j++)
                PopupMenuItem(value: j, child: t(sorts[j])),
            ],
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  t('Tri · ${sorts[sort]}', 13, c.link),
                  gap(6),
                  Icon(LucideIcons.slidersHorizontal, size: 16, color: c.link),
                ],
              ),
            ),
          ),
        ),
        if (list.isEmpty)
          empty(c, 'Aucune valeur trouvée')
        else
          box(c, [
            entries([
              for (final s in list)
                col([
                  stockRow(c, s, favorite: true),
                  if (sort == 3)
                    t('Volume · ${numF(s.volume)} titres', 12, c.muted),
                ]),
            ]),
          ], pad: 8),
      ] else if (section == 1) ...[
        t('${bonds.length} obligations', 17, c.ink, 800),
        if (bonds.first.demo) simulated(c, 'Obligations fictives'),
        box(c, [
          entries([
            for (final b in bonds)
              line(
                c,
                b.name,
                () => c.open(BondPage(b)),
                sub: '${b.code}  •  Échéance ${day(b.due)}',
                end: t(b.quote, 13, c.ink, 800),
              ),
          ]),
        ]),
      ] else if (section == 2) ...[
        if (!live) tabs(c, periods, period, (v) => setState(() => period = v)),
        box(c, [
          entries([
            for (final a in indices)
              if (live)
                indexRow(c, a)
              else
                indexRow(c, (
                  a.$1,
                  a.$2,
                  periodChange(a.$3, periodName, a.$2.round()),
                ), periodName),
          ]),
        ]),
      ] else
        box(c, [
          entries([
            for (int i = 0; i < sectors.length; i++)
              line(
                c,
                sectors[i],
                () => c.open(SectorPage(i)),
                sub: live
                    ? 'Variation moyenne   •   ${stocks.where((s) => s.sector == i).length} actions'
                    : '${dec(124.47 + i * 13.18)} pts   •   ${stocks.where((s) => s.sector == i).length} actions',
                end: delta(
                  c,
                  live
                      ? sectorChange(i)
                      : [1.43, -.23, 1.47, .73, -.81, .45, -.37][i],
                ),
              ),
          ]),
        ]),
      note(c),
    ], max: 800);
  }
}

double sectorChange(int id) {
  final list = stocks.where((s) => s.sector == id);
  return list.isEmpty
      ? 0
      : list.fold(0.0, (a, s) => a + s.change) / list.length;
}

class SectorPage extends StatelessWidget {
  final int id;
  const SectorPage(this.id, {super.key});
  @override
  Widget build(BuildContext c) => page(c, sectors[id], [
    box(c, [
      entries([
        for (final s in stocks.where((s) => s.sector == id)) stockRow(c, s),
      ]),
    ]),
  ]);
}

const tests30 = [
  'Au-dessus du maximum sur 30 jours',
  'Sous le minimum sur 30 jours',
  'Plus de 200 % de la moyenne sur 30 jours',
  'Moins de 50 % de la moyenne sur 30 jours',
];

class Board extends StatefulWidget {
  final int id;
  const Board(this.id, {super.key});
  @override
  State<Board> createState() => _BoardState();
}

class _BoardState extends State<Board> {
  int mode = 0;
  @override
  Widget build(BuildContext c) {
    final id = widget.id;
    final list = [...stocks]
      ..sort(
        (a, b) => switch (mode) {
          0 => b.change.compareTo(a.change),
          1 => a.change.compareTo(b.change),
          _ => b.turnover.compareTo(a.turnover),
        },
      );
    final unusual = stocks.where(
      (s) => [
        s.volume > s.high30,
        s.volume < s.low30,
        s.volume > s.avg * 2,
        s.volume * 2 < s.avg,
      ][mode],
    );
    return page(c, tools[id], [
      t('BRVM   /   $session', 13, c.muted),
      if (id <= 1) ...[
        tabs(
          c,
          ['Hausses', 'Baisses', 'Volumes'],
          mode,
          (i) => setState(() => mode = i),
        ),
        if (mode == 2)
          t(
            live
                ? 'Montant estimé en FCFA : volume × dernier cours'
                : 'Montant des transactions en FCFA',
            13,
            c.muted,
          ),
        box(c, [
          entries([
            for (final s
                in list
                    .where(
                      (s) =>
                          mode == 2 ||
                          (mode == 0 ? s.change > 0 : s.change < 0),
                    )
                    .take(id == 0 ? 5 : 48))
              stockRow(c, s, volume: mode == 2),
          ]),
        ]),
      ] else if (id == 2) ...[
        t(
          live ? 'Cours de la séance' : 'Dernières transactions',
          18,
          c.ink,
          800,
        ),
        box(c, [
          entries([
            if (live)
              for (final s in stocks)
                line(
                  c,
                  '${s.code}   ·   ${fcfa(s.price)}',
                  () => c.open(StockPage(s)),
                  sub: '${numF(s.volume)} titres échangés',
                  end: delta(c, s.change),
                )
            else
              for (int i = 0; i < 18; i++)
                Builder(
                  builder: (c) {
                    final s = stocks[(i * 13 + 1) % stocks.length];
                    return line(
                      c,
                      '${s.code}   ·   ${fcfa(s.price)}',
                      () => c.open(StockPage(s)),
                      sub:
                          '14 h ${(30 - i).toString().padLeft(2, '0')}   •   ${10 + i * 3} titres\nCumul   ${numF(s.volume)} titres',
                      end: delta(c, s.change),
                    );
                  },
                ),
          ]),
        ]),
      ] else ...[
        box(c, [
          for (int i = 0; i < 4; i++)
            RadioGroup<int>(
              groupValue: mode,
              onChanged: (v) => setState(() => mode = v!),
              child: RadioListTile<int>(
                contentPadding: EdgeInsets.zero,
                value: i,
                title: t(tests30[i], 13),
              ),
            ),
        ]),
        t('${unusual.length} valeurs • Quantités échangées', 15, c.ink, 800),
        if (live) simulated(c, 'Moyennes, maximums et minimums simulés'),
        box(c, [
          entries([
            for (final s in unusual)
              line(
                c,
                s.name,
                () => c.open(StockPage(s)),
                sub:
                    'Moy. 30 j   ${numF(s.avg)}   •   ${mode == 0
                        ? 'Max. ${numF(s.high30)}'
                        : mode == 1
                        ? 'Min. ${numF(s.low30)}'
                        : pct(100 * s.volume / s.avg - 100)}',
                end: t(numF(s.volume)),
              ),
          ]),
        ]),
      ],
      note(c),
    ]);
  }
}
