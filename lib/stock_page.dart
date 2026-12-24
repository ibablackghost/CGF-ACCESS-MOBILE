part of 'main.dart';

class Book {
  final Stock stock;
  Book(this.stock);
  int get step => stock.price >= 10000
      ? 25
      : stock.price >= 100
      ? 5
      : 1;
  int get bid => stock.price - step;
  int get ask => stock.price + step;
  List<int> get bids =>
      [420, 310, 260, 165, 220].map((n) => n + stock.volume % 100).toList();
  List<int> get asks =>
      [230, 175, 300, 125, 180].map((n) => n + stock.volume % 76).toList();
  int sum(List<int> values, [int stop = 5]) =>
      values.take(stop).reduce((a, b) => a + b);
}

Widget depth(BuildContext c, Stock s) {
  final b = Book(s), g = c.sign(1), r = c.sign(-1);
  final buy = b.sum(b.bids), sell = b.sum(b.asks), ratio = buy / (buy + sell);
  Widget half(int i, bool left) {
    final volumes = left ? b.bids : b.asks;
    final price = left ? b.bid - i * b.step : b.ask + i * b.step;
    final color = left ? g : r;
    final q = t(numF(volumes[i]), 13, c.ink),
        p = t(numF(price), 13, color, 800);
    return Stack(
      children: [
        Positioned.fill(
          child: Align(
            alignment: left ? Alignment.centerRight : Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: b.sum(volumes, i + 1) / math.max(buy, sell),
              child: Container(
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .12),
                  borderRadius: rad(5),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 9),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(child: fit(left ? q : p)),
              Flexible(child: fit(left ? p : q)),
            ],
          ),
        ),
      ],
    );
  }

  return box(c, [
    t('Carnet d’ordres', 18, c.ink, 800),
    if (live) simulated(c, 'Carnet simulé'),
    stat(c, 'Meilleur achat', fcfa(b.bid), g),
    stat(c, 'Meilleure vente', fcfa(b.ask), r),
    stat(c, 'Écart', fcfa(b.ask - b.bid)),
    gap(6),
    duo(
      row(t('Qté', 12, c.muted), t('Achat', 12, g)),
      row(t('Vente', 12, r), t('Qté', 12, c.muted)),
    ),
    for (int i = 0; i < 5; i++) ...[gap(4), duo(half(i, true), half(i, false))],
    gap(),
    t('Profondeur cumulée • Cours en FCFA', 12, c.muted, 600),
    gap(),
    ClipRRect(
      borderRadius: rad(8),
      child: LinearProgressIndicator(
        value: ratio,
        minHeight: 8,
        color: g,
        backgroundColor: r,
      ),
    ),
    gap(6),
    duo(
      fit(t('${numF(buy)}   ·   ${dec(ratio * 100)} %', 13, g)),
      Align(
        alignment: Alignment.centerRight,
        child: fit(t('${numF(sell)}   ·   ${dec(100 - ratio * 100)} %', 13, r)),
      ),
    ),
  ]);
}

class StockPage extends StatefulWidget {
  final Stock stock;
  const StockPage(this.stock, {super.key});
  @override
  State<StockPage> createState() => _StockState();
}

class _StockState extends State<StockPage> {
  late Stock s = widget.stock;
  int tab = 0, period = 0;
  bool relative = false, volume = false;
  @override
  Widget build(BuildContext c) {
    final d = c.d;
    const times = ['1J', '1S', '1M', '3M', '6M', '1A', 'Tout'];
    final name = times[period], v = periodChange(s.change, name, s.price);
    final prev = s.price / (1 + s.change / 100);
    final day = series(
      s.change,
      s.price + 123,
    ).map((x) => (prev * (1 + x / 100)).round());
    final low = day.reduce(math.min),
        high = day.reduce(math.max),
        owned = s.qty > 0;
    final star = d.favorites.contains(s.code);
    final buy = action(
      'Acheter',
      () => c.open(Ticket(stock: s)),
      symbol: LucideIcons.arrowDownLeft,
      color: green,
    );
    return page(
      c,
      s.code,
      [
        Row(
          children: [
            stockMark(c, s, 48),
            gap(),
            Expanded(
              child: col([
                t(s.name, 18, c.ink, 800),
                t(sectors[s.sector], 12, c.muted, 600),
              ], 2),
            ),
            icon(
              LucideIcons.bellPlus,
              'Alerte de cours',
              () => c.open(AlertPage(s)),
              c.link,
            ),
            icon(
              star ? Icons.star_rounded : Icons.star_outline_rounded,
              star ? 'Retirer de ma sélection' : 'Ajouter à ma sélection',
              () => d.fav(s),
              star ? const Color(0xffe59e20) : c.link,
            ),
          ],
        ),
        row(fit(t(fcfa(s.price), 29, c.ink, 800)), delta(c, s.change)),
        tabs(
          c,
          ['Aperçu', 'Marché', 'Position', 'Ordres'],
          tab,
          (i) => setState(() => tab = i),
        ),
        if (live && tab == 0)
          box(c, [
            t('Séance du $session', 16, c.ink, 800),
            stat(c, 'Dernier cours', fcfa(s.price)),
            stat(c, 'Ouverture', s.open > 0 ? fcfa(s.open) : '—'),
            stat(c, 'Clôture veille', fcfa(s.prev)),
            stat(c, 'Volume', '${numF(s.volume)} titres'),
          ]),
        if (tab == 0) ...[
          box(c, [
            row(t('Évolution · $name', 15, c.ink, 800), delta(c, v)),
            if (live) simulated(c, 'Courbe simulée'),
            Plot(
              v,
              s.price,
              name,
              base: s.price.toDouble(),
              relative: relative,
              volume: volume,
            ),
            tabs(c, times, period, (v) => setState(() => period = v)),
            tabs(
              c,
              ['Cours', 'Variation'],
              relative ? 1 : 0,
              (i) => setState(() => relative = i == 1),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: t('Volume'),
              value: volume,
              onChanged: (x) => setState(() => volume = x),
            ),
          ], space: 9),
          if (!live)
            box(c, [
              t('Séance du $session', 16, c.ink, 800),
              stat(c, 'Ouverture', fcfa(prev.round())),
              stat(c, 'Plus haut', fcfa(high)),
              stat(c, 'Plus bas', fcfa(low)),
              stat(c, 'Volume', '${numF(s.volume)} titres'),
              gap(),
              t('Fourchette de cours', 13, c.muted),
              gap(8),
              LinearProgressIndicator(
                value: (s.price - low) / math.max(1, high - low),
                color: c.link,
                backgroundColor: c.chip,
                minHeight: 7,
                borderRadius: rad(8),
              ),
              gap(5),
              row(t(numF(low), 12), t(numF(high), 12)),
            ]),
        ],
        if (tab < 2) depth(c, s),
        if (tab == 2)
          if (!owned)
            empty(c, 'Aucune position sur ce titre')
          else
            box(c, [
              row(t('Ma position', 17, c.ink, 800), eye(c)),
              stat(c, 'Quantité', d.units(s.qty)),
              stat(c, 'Titres disponibles', d.units(d.available(s))),
              stat(c, 'Valorisation', d.money(s.value)),
              stat(c, 'Coût unitaire', d.money(s.cost)),
              stat(c, 'Coût d’acquisition', d.money(s.cost * s.qty)),
              stat(
                c,
                'Plus-value latente',
                d.money(s.gain),
                d.hidden ? c.ink : c.sign(s.gain),
              ),
            ]),
        if (tab == 3) tradeList(c, d.orders.where((o) => o.stock == s)),
        box(c, [
          entries([
            line(
              c,
              star ? 'Retirer de ma sélection' : 'Ajouter à ma sélection',
              () => d.fav(s),
              symbol: LucideIcons.star,
            ),
            line(
              c,
              'Définir une alerte',
              () => c.open(AlertPage(s)),
              symbol: LucideIcons.bellPlus,
              sub: d.alerts[s.code],
            ),
            line(
              c,
              'Fiche signalétique',
              () => c.open(
                Builder(
                  builder: (c) => page(c, 'Fiche signalétique', [
                    box(c, [
                      t(s.name, 20, c.ink, 800),
                      stat(c, 'Symbole', s.code),
                      stat(c, 'Marché', 'BRVM • UEMOA'),
                      stat(c, 'Instrument', 'Action'),
                      stat(c, 'Secteur', sectors[s.sector]),
                      stat(c, 'Devise', 'XOF • FCFA'),
                    ]),
                  ]),
                ),
              ),
              symbol: LucideIcons.building2,
            ),
          ]),
        ]),
        note(c),
      ],
      extra: icon(LucideIcons.repeat2, 'Changer de titre', () async {
        final next = await pickStock(c, false);
        if (next != null && mounted)
          setState(() {
            s = next;
            period = tab = 0;
          });
      }),
      bottom: owned
          ? duo(
              buy,
              action(
                'Vendre',
                () => c.open(Ticket(stock: s, buy: false)),
                color: red,
                symbol: LucideIcons.arrowUpRight,
              ),
            )
          : buy,
    );
  }
}

Future<Stock?> pickStock(BuildContext c, bool owned) => showDialog<Stock>(
  context: c,
  builder: (c) {
    String query = '';
    return StatefulBuilder(
      builder: (c, refresh) {
        final items = searchStocks(
          query,
          0,
          0,
          {},
        ).where((s) => !owned || s.qty > 0).toList();
        return Dialog(
          backgroundColor: c.paper,
          insetPadding: const EdgeInsets.all(20),
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(borderRadius: rad(24)),
          child: Container(
            padding: const EdgeInsets.all(16),
            width: 520,
            height: MediaQuery.sizeOf(c).height * .70,
            child: Column(
              children: [
                row(
                  t('Choisir un titre', 18, c.ink, 800),
                  icon(LucideIcons.x, 'Fermer', c.back),
                ),
                TextField(
                  decoration: const InputDecoration(
                    hintText: 'Nom ou symbole',
                    prefixIcon: Icon(LucideIcons.search),
                  ),
                  onChanged: (q) => refresh(() => query = q),
                ),
                Expanded(
                  child: items.isEmpty
                      ? Center(child: t('Aucun résultat'))
                      : ListView.builder(
                          itemCount: items.length,
                          itemBuilder: (c, i) => line(
                            c,
                            items[i].name,
                            () => Navigator.pop(c, items[i]),
                            sub: items[i].code,
                            end: t(fcfa(items[i].price), 13),
                          ),
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  },
);
Widget number(
  String label,
  TextEditingController controller,
  VoidCallback update,
) => TextField(
  controller: controller,
  decoration: InputDecoration(labelText: label),
  keyboardType: TextInputType.number,
  inputFormatters: [
    FilteringTextInputFormatter.digitsOnly,
    LengthLimitingTextInputFormatter(9),
  ],
  onChanged: (_) => update(),
);

class AlertPage extends StatefulWidget {
  final Stock s;
  const AlertPage(this.s, {super.key});
  @override
  State<AlertPage> createState() => _AlertState();
}

class _AlertState extends State<AlertPage> {
  final threshold = TextEditingController();
  int mode = 0;
  @override
  void dispose() {
    threshold.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) {
    final d = c.d, s = widget.s, value = int.tryParse(threshold.text) ?? 0;
    return page(c, 'Alerte de cours', [
      t('${s.name} • ${fcfa(s.price)}', 18, c.ink, 800),
      tabs(c, ['Au moins', 'Au plus'], mode, (i) => setState(() => mode = i)),
      number('Seuil en FCFA', threshold, () => setState(() {})),
      t(
        'Seuil local conservé pendant cette session. Il n’est pas surveillé et aucune notification externe ne sera envoyée.',
        13,
        c.muted,
        600,
      ),
      if (value > 0)
        action('Enregistrer', () {
          d.alerts[s.code] = 'Cours ${mode == 0 ? '≥' : '≤'} ${fcfa(value)}';
          d.unread = true;
          d.update();
          c.back();
        }),
      if (d.alerts.containsKey(s.code))
        action('Supprimer l’alerte', () {
          d.alerts.remove(s.code);
          d.update();
          c.back();
        }, soft: true),
    ]);
  }
}
