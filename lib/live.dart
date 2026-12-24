part of 'main.dart';

const feedUrl =
    'https://www.cgfaccess.com/CGFTradeServer/Service.svc/GetMarketSnapshot';

typedef History = List<(DateTime, double)>;

/// Vrai dès qu'un relevé du service CGF a été appliqué.
bool live = false;
String marketStatus = '';
final history = <String, History>{};

/// Obligations fictives, remplacées dès que le service en fournit.
final bonds = <Bond>[
  for (final (i, name, price, rate, from, to) in [
    (1, 'Obligation démo État 5,80 % 2021-2028', 10000, 5.8, 2021, 2028),
    (2, 'Obligation démo Banque 6,00 % 2022-2029', 9850, 6.0, 2022, 2029),
    (3, 'Obligation démo Énergie 6,25 % 2023-2030', 10000, 6.25, 2023, 2030),
    (4, 'Obligation démo Habitat 5,95 % 2020-2032', 9900, 5.95, 2020, 2032),
    (5, 'Obligation démo Télécom 6,50 % 2024-2031', 10100, 6.5, 2024, 2031),
  ])
    Bond(
      'DEMO.O$i',
      name,
      price.toDouble(),
      rate * 100,
      rate,
      DateTime(from, 6, 15),
      DateTime(to, 6, 15),
      DateTime(2026, 6, 15),
      demo: true,
    ),
];

class Bond {
  final String code, name;
  final double price, coupon, rate;
  final DateTime? issued, due, paid;
  const Bond(
    this.code,
    this.name,
    this.price,
    this.coupon,
    this.rate,
    this.issued,
    this.due,
    this.paid, {
    this.demo = false,
  });
  final bool demo;
  String get quote => price > 0 ? fcfa(price.round()) : 'Non coté';
}

double _num(Object? v) =>
    v is num ? v.toDouble() : double.tryParse('$v'.trim()) ?? 0;

DateTime? _date(Object? v) {
  final m = RegExp(r'^(\d{2})/(\d{2})/(\d{4})').firstMatch('$v');
  return m == null
      ? null
      : DateTime(int.parse(m[3]!), int.parse(m[2]!), int.parse(m[1]!));
}

String day(DateTime? d) => d == null
    ? '—'
    : '${'${d.day}'.padLeft(2, '0')}/${'${d.month}'.padLeft(2, '0')}/${d.year}';

const _months = [
  'janv.',
  'févr.',
  'mars',
  'avr.',
  'mai',
  'juin',
  'juil.',
  'août',
  'sept.',
  'oct.',
  'nov.',
  'déc.',
];

History _history(Object? raw) {
  final out = <(DateTime, double)>[];
  for (final e in (raw as List? ?? const [])) {
    final d = _date(e['datej']);
    final v = _num(e['prix']);
    if (d != null && v > 0) out.add((d, v));
  }
  return out..sort((a, b) => a.$1.compareTo(b.$1));
}

double? _lastChange(History h) =>
    h.length < 2 ? null : 100 * (h.last.$2 / h[h.length - 2].$2 - 1);

/// Applique un relevé GetMarketSnapshot aux données de marché.
void applySnapshot(Map<String, dynamic> j) {
  final quotes = <String, Map>{
    for (final a in (j['actionsCotees'] as List? ?? const []))
      '${a['Symbol']}'.trim(): a as Map,
  };
  if (!stocks.any((s) => quotes.containsKey(s.code)))
    throw const FormatException('Relevé sans action cotée');

  final composite = _history(j['GraphBRVMC']);
  final brvm10 = _history(j['GraphBRVM10']);
  final trend = _lastChange(composite);
  final raw = {
    for (final e in (j['Indices'] as List? ?? const []))
      '${e['Titre']}'.trim(): e as Map,
  };

  // Le service inverse le signe des variations (indices, Top 5, ticker).
  // On le vérifie sur le Composite, dont l'historique donne le vrai sens.
  final given = _num(raw['BRVM-C']?['var']);
  final sign = trend != null && trend * given > 0 ? 1 : -1;
  const main = {
    'BRVM-C': 'BRVM Composite',
    'BRVM-30': 'BRVM 30',
    'BRVM-PRES': 'BRVM Prestige',
    'BRVM-10': 'BRVM 10',
  };
  final nextIndices = <Benchmark>[
    for (final code in {...main.keys, ...raw.keys})
      if (raw[code] case final e?)
        (
          main[code] ?? '${e['Nom']}'.trim(),
          _num(e['prix']),
          switch (code) {
                'BRVM-C' => trend,
                'BRVM-10' => _lastChange(brvm10),
                _ => null,
              } ??
              sign * _num(e['var']),
        ),
  ];
  final nextBonds =
      [
        for (final e in (j['obligations'] as List? ?? const []))
          Bond(
            '${e['Symbol']}'.trim(),
            '${e['Nom']}'.trim(),
            _num(e['coursJour']),
            _num(e['valeurDernierCoupon']),
            _num(e['tauxFacial']),
            _date(e['dateEmission']),
            _date(e['dateEcheanece']), // Orthographe du service.
            _date(e['dateDernierPaiement']),
          ),
      ]..sort(
        (a, b) => (a.due ?? DateTime(9999)).compareTo(b.due ?? DateTime(9999)),
      );

  stocks.removeWhere((s) => s.qty == 0 && !quotes.containsKey(s.code));
  for (final s in stocks) {
    final q = quotes[s.code];
    if (q == null) continue;
    final close = _num(q['coursCloture']), prev = _num(q['coursVeille']);
    // Sans échange, le service renvoie une clôture à zéro : on garde la veille.
    final price = close > 0 ? close : prev;
    if (price <= 0) continue;
    s
      ..price = price.round()
      ..prev = prev.round()
      ..open = _num(q['coursOuverture']).round()
      ..change = prev > 0 ? 100 * (price / prev - 1) : 0
      ..volume = _num(q['volume']).round()
      // Le compte est fictif : son rendement reste celui de la démo.
      ..cost = (s.baseCost * price / s.basePrice).round();
  }
  if (nextIndices.isNotEmpty) indices = nextIndices;
  if (nextBonds.isNotEmpty)
    bonds
      ..clear()
      ..addAll(nextBonds);
  history
    ..clear()
    ..addAll({'BRVM Composite': composite, 'BRVM 10': brvm10});
  final status = '${j['MarketStatus'] ?? ''}'.trim();
  marketStatus = status.toLowerCase().contains('ferm')
      ? 'Fermé'
      : status.toLowerCase().contains('ouv')
      ? 'Ouvert'
      : status;
  if (composite.isNotEmpty) {
    sessionDay = composite.last.$1;
    session =
        '${sessionDay.day} ${_months[sessionDay.month - 1]} ${sessionDay.year}';
  }
  live = true;
}

/// Courbe miniature d'un indice : historique réel, ou simulation à défaut.
Widget indexCurve(Benchmark a, Color color, int seed, int count) {
  final h = history[a.$1] ?? const [];
  if (h.length < 2)
    return CustomPaint(
      painter: CurvePaint(series(a.$3, seed, count: count), color, mini: true),
    );
  return CustomPaint(
    painter: CurvePaint(
      [for (final e in h.skip(math.max(0, h.length - 30))) e.$2],
      color,
      mini: true,
    ),
  );
}

class BondPage extends StatelessWidget {
  final Bond b;
  const BondPage(this.b, {super.key});
  @override
  Widget build(BuildContext c) => page(c, b.code, [
    box(c, [
      t(b.name, 19, c.ink, 800),
      if (b.demo) ...[gap(8), simulated(c, 'Obligation fictive')],
      gap(8),
      stat(c, 'Cours du jour', b.quote, c.link),
      stat(c, 'Taux du coupon', '${dec(b.rate)} %'),
      stat(c, 'Dernier coupon', fcfa(b.coupon.round())),
      stat(c, 'Dernier paiement', day(b.paid)),
      const Divider(),
      stat(c, 'Émission', day(b.issued)),
      stat(c, 'Échéance', day(b.due)),
    ]),
    t(
      'Le taux du coupon s’applique à chaque versement. Il peut être inférieur au taux annuel indiqué dans le nom de l’obligation.',
      13,
      c.muted,
      600,
    ),
    note(c),
  ]);
}
