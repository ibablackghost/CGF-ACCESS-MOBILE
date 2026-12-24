import 'package:cgf_access/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Situation initiale et positions', () {
    final d = Demo();
    expect(
      [d.total, d.assets, d.free, d.gain, d.dividends],
      [12450000, 11755000, 695000, 715000, 45000],
    );
    expect(stocks.map((s) => s.code).toSet().length, 48);
    expect(stocks.map((s) => s.sector).toSet().length, 7);
    expect(d.money(d.total), '12 450 000 FCFA');
    expect(pct(2.08), '+2,08 %');
  });
  test('Réservations simultanées, plafonds et libération', () {
    final d = Demo(),
        s = stocks.first,
        buy = Trade(stocks[0], true, 20, 24500),
        sell = Trade(stocks[0], false, 240, 24000);
    expect(d.submit(buy), isTrue);
    expect(d.submit(buy), isFalse);
    expect(d.free, 205000);
    expect(d.reserved, 490000);
    expect(d.submit(Trade(s, true, 1, 205001)), isFalse);
    expect(d.submit(sell), isTrue);
    expect(d.available(s), 10);
    expect(d.submit(Trade(s, false, 11, 1)), isFalse);
    expect(d.submit(Trade(stocks.last, false, 1, 1)), isFalse);
    expect(d.total, 12450000);
    d.cancel(buy);
    d.cancel(buy);
    d.cancel(sell);
    expect(d.available(s), 250);
    expect(d.free, 695000);
    expect(d.reserved, 0);
    expect(d.submit(Trade(s, true, 1, 695000)), isTrue);
    expect(d.submit(Trade(s, false, 250, 24500)), isTrue);
    for (final n in [0, -1]) {
      expect(Demo().submit(Trade(s, true, n, 10)), isFalse);
      expect(Demo().submit(Trade(s, false, 1, n)), isFalse);
    }
  });
  test('Carnet et recherche', () {
    for (final s in stocks) {
      final b = Book(s);
      expect(b.ask, greaterThan(b.bid));
      expect(b.bid - b.step * 4, greaterThan(0));
      expect(b.bids.length, 5);
      expect(b.asks.length, 5);
    }
    expect(searchStocks('soNatEl', 0, 0, {}).single.code, 'SNTS');
    expect(searchStocks('BOAS', 0, 0, {}).single.name, 'BOA Sénégal');
    expect(searchStocks('', 3, 0, {'ORAC'}).single.code, 'ORAC');
    expect(searchStocks('', 1, 2, {}).every((s) => s.change > 0), isTrue);
    expect(searchStocks('', 2, 3, {}).every((s) => s.change < 0), isTrue);
  });
}
