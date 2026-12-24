part of 'main.dart';

const sectors = [
  'Télécommunications',
  'Services financiers',
  'Consommation de base',
  'Consommation discrétionnaire',
  'Industriels',
  'Énergie',
  'Services publics',
];
DateTime sessionDay = DateTime(2026, 12, 22);
String session = '22 déc. 2026';
const periods = ['1J', '1M', '1A'];
List<Benchmark> indices = [
  ('BRVM Composite', 348.62, 1.24),
  ('BRVM 30', 164.85, -0.32),
  ('BRVM Prestige', 157.29, 0.64),
  ('BRVM Principal', 145.41, 0.75),
  ('BRVM Composite Total Return', 189.82, 1.38),
];
typedef Benchmark = (String, double, double);

class Stock {
  final String code, name;
  final int sector, qty, basePrice, baseCost;
  int price, volume, cost, open = 0, prev = 0;
  double change;
  Stock(
    this.code,
    this.name,
    this.sector,
    this.price,
    this.change,
    this.volume, [
    this.qty = 0,
    this.cost = 0,
  ]) : basePrice = price,
       baseCost = cost;
  int get value => qty * price;
  int get gain => qty * (price - cost);
  int get turnover => price * volume;
  int get avg =>
      (volume *
              [.34, .78, 1.52, 2.34, .62, 1.14, 1.85][stocks.indexOf(this) % 7])
          .round();
  int get high30 => (avg * 1.45).round();
  int get low30 => (avg * .65).round();
}

final stocks = [
  Stock('SNTS', 'Sonatel', 0, 24500, 2.08, 12436, 250, 21800),
  Stock('ORAC', 'Orange CI', 0, 15000, -0.66, 8692, 200, 15800),
  Stock('BOAS', 'BOA Sénégal', 1, 4250, 1.19, 6148, 400, 3900),
  Stock('SIBC', 'SIB CI', 1, 6200, 0.81, 2390, 150, 5800),
  Stock('ABJC', 'Servair Abidjan', 3, 2400, -1.64, 3480),
  Stock('BBGC', 'Bridge Bank Group CI', 1, 7600, 1.33, 1720),
  Stock('BICB', 'BIIC Bénin', 1, 5350, 0.47, 2982),
  Stock('BICC', 'BICI CI', 1, 18400, -0.54, 472),
  Stock('BNBC', 'Bernabé CI', 3, 1540, 2.67, 533),
  Stock('BOAB', 'BOA Bénin', 1, 6100, 1.67, 4285),
  Stock('BOABF', 'BOA Burkina Faso', 1, 5400, -1.82, 6152),
  Stock('BOAC', 'BOA Côte d’Ivoire', 1, 8150, 2.9, 7990),
  Stock('BOAM', 'BOA Mali', 1, 3550, -0.28, 612),
  Stock('BOAN', 'BOA Niger', 1, 3650, 0, 1129),
  Stock('CABC', 'Sicable CI', 4, 1350, 3.05, 1020),
  Stock('CBIBF', 'Coris Bank International', 1, 17500, 0.57, 10254),
  Stock('CFAC', 'CFAO Motors CI', 3, 910, -2.15, 3280),
  Stock('CIEC', 'CIE CI', 6, 2540, 0.4, 6203),
  Stock('ECOC', 'Ecobank CI', 1, 12700, 2.42, 3193),
  Stock('ETIT', 'Ecobank Transnational', 1, 25, -3.85, 928510),
  Stock('FTSC', 'Filtisac CI', 4, 1380, -2.82, 1235),
  Stock('LNBB', 'Loterie nationale du Bénin', 3, 3840, 0.13, 1270),
  Stock('NEIC', 'NEI-CEDA CI', 3, 860, 1.78, 694),
  Stock('NSBC', 'NSIA Banque CI', 1, 11200, 0, 2450),
  Stock('NTLC', 'Nestlé CI', 2, 9850, 1.55, 3895),
  Stock('ONTBF', 'Onatel Burkina Faso', 0, 2640, -1.86, 2840),
  Stock('ORGT', 'Oragroup Togo', 1, 2180, -4.39, 5146),
  Stock('PALC', 'Palmci', 2, 6550, 4.8, 13117),
  Stock('PRSC', 'Tractafric Motors CI', 3, 3150, 0.32, 110),
  Stock('SAFC', 'SAFCA CI', 1, 1520, 1.33, 1876),
  Stock('SCRC', 'Sucrivoire', 2, 1340, 2.29, 6240),
  Stock('SDCC', 'Sodeci', 6, 6350, -1.55, 602),
  Stock('SDSC', 'Africa Global Logistics CI', 4, 2020, -5.16, 1472),
  Stock('SEMC', 'Eviosys Packaging CI', 4, 1560, 2.63, 1495),
  Stock('SGBC', 'Société Générale CI', 1, 27300, -1.44, 8769),
  Stock('SHEC', 'Vivo Energy CI', 5, 1820, -0.55, 8021),
  Stock('SICC', 'Sicor CI', 2, 6300, 0, 465),
  Stock('SIVC', 'Erium CI', 4, 980, -0.51, 930),
  Stock('SLBC', 'Solibra CI', 2, 26150, 1.16, 2106),
  Stock('SMBC', 'Société multinationale de bitumes', 5, 13750, 3.77, 1181),
  Stock('SOGC', 'SOGB CI', 2, 5970, 0.85, 4425),
  Stock('SPHC', 'SAPH CI', 2, 5750, 2.68, 4187),
  Stock('STAC', 'Setao CI', 4, 1080, -6.09, 2390),
  Stock('STBC', 'SitAB CI', 2, 18200, 0.83, 1231),
  Stock('TTLC', 'TotalEnergies CI', 5, 2400, 0, 4450),
  Stock('TTLS', 'TotalEnergies Sénégal', 5, 3150, 1.61, 6146),
  Stock('UNLC', 'Unilever CI', 2, 31900, -1.08, 357),
  Stock('UNXC', 'Uniwax CI', 3, 1450, 4.32, 5296),
];
const pending = 'En attente', executed = 'Exécuté', cancelled = 'Annulé';

class Trade {
  final Stock stock;
  final bool buy;
  final int qty, limit;
  String status;

  /// Ordre au marché : [limit] contient alors le dernier cours, à titre estimatif.
  final bool market;
  final String validity;
  Trade(
    this.stock,
    this.buy,
    this.qty,
    this.limit, [
    this.status = pending,
    this.market = false,
    this.validity = 'Jour',
  ]);
  int get total => qty * limit;
  String get type => market ? 'Marché' : 'Cours limité';
  String get side => buy ? 'Achat' : 'Vente';
}

class Demo extends ChangeNotifier {
  bool dark = false, hidden = false, autoHide = true, unread = true;
  int tab = 0;
  final favorites = {'SNTS', 'BOAS'};
  final alerts = <String, String>{};
  final orders = [
    Trade(stocks[0], true, 10, 21800, executed),
    Trade(stocks[1], false, 5, 15600, cancelled),
  ];
  final int cash = 695000, dividends = 45000;
  Iterable<Stock> get owned => stocks.where((s) => s.qty > 0);
  int get assets => owned.fold(0, (a, s) => a + s.value);
  int get gain => owned.fold(0, (a, s) => a + s.gain);
  int get total => assets + cash;
  Iterable<Trade> get waiting => orders.where((o) => o.status == pending);
  int get reserved =>
      waiting.where((o) => o.buy).fold(0, (a, o) => a + o.total);
  int get free => cash - reserved;
  int available(Stock s) =>
      s.qty -
      waiting
          .where((o) => !o.buy && o.stock == s)
          .fold<int>(0, (a, o) => a + o.qty);
  String? error(Trade o) {
    if (o.qty <= 0 || o.limit <= 0)
      return o.market
          ? 'La quantité doit être positive.'
          : 'Quantité et cours limite doivent être positifs.';
    if (o.buy && o.qty > free ~/ o.limit)
      return 'Liquidités disponibles insuffisantes.';
    if (!o.buy && o.qty > available(o.stock))
      return 'Titres disponibles insuffisants.';
    return null;
  }

  bool submit(Trade o) {
    if (error(o) != null || orders.contains(o) || o.status != pending)
      return false;
    orders.insert(0, o);
    unread = true;
    update();
    return true;
  }

  void cancel(Trade o) {
    if (waiting.contains(o)) {
      o.status = cancelled;
      unread = true;
      update();
    }
  }

  bool loading = false, offline = false;
  void start() {
    refresh();
    Timer.periodic(const Duration(minutes: 2), (_) => refresh());
  }

  Future<void> refresh() async {
    if (loading) return;
    loading = true;
    update();
    try {
      final r = await http
          .get(Uri.parse(feedUrl))
          .timeout(const Duration(seconds: 20));
      if (r.statusCode != 200)
        throw http.ClientException('HTTP ${r.statusCode}');
      applySnapshot(jsonDecode(utf8.decode(r.bodyBytes)));
      offline = false;
    } catch (e) {
      debugPrint('Marché CGF : $e');
      offline = true;
    }
    loading = false;
    update();
  }

  void update() => notifyListeners();
  void go(int n) {
    tab = n;
    update();
  }

  void toggle() {
    hidden = !hidden;
    update();
  }

  void fav(Stock s) {
    if (!favorites.add(s.code)) favorites.remove(s.code);
    update();
  }

  String money(int n) => hidden ? '••••••' : fcfa(n);
  String units(int n) => hidden ? '••••' : numF(n);
}

class DemoScope extends InheritedNotifier<Demo> {
  const DemoScope({super.key, required Demo demo, required super.child})
    : super(notifier: demo);
  static Demo of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DemoScope>()!.notifier!;
}
