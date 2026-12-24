import 'dart:convert';
import 'dart:io';
import 'package:cgf_access/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

// Relevé réel de GetMarketSnapshot du 23/12/2026, enregistré pour les tests.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    for (final (family, asset) in [
      ('Manrope', 'assets/Manrope.ttf'),
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
      (
        'packages/lucide_icons/Lucide',
        'packages/lucide_icons/assets/lucide.ttf',
      ),
    ])
      await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
    expect(() => applySnapshot({}), throwsFormatException);
    expect(live, isFalse);
    // Service indisponible : les données fictives restent en place.
    expect(bonds, isNotEmpty);
    expect(bonds.every((b) => b.demo), isTrue);
    expect(stocks.first.price, 24500);
    applySnapshot(jsonDecode(File('test/snapshot.json').readAsStringSync()));
  });

  Stock find1(String code) => stocks.firstWhere((s) => s.code == code);

  test('Cours réels et sens des variations', () {
    expect(live, isTrue);
    expect(stocks.length, 48);
    expect(session, '23 déc. 2026');
    expect(find1('SNTS').price, 3995);
    expect(find1('SDCC').change, closeTo(-7.5, .01));
    expect(find1('BNBC').change, closeTo(7.06, .01));
    // Titres sans échange : cours de la veille, pas une chute de 100 %.
    expect(find1('SEMC').price, 1495);
    expect(find1('SEMC').change, 0);
    expect(indices.first.$1, 'BRVM Composite');
    expect(indices.first.$3, closeTo(-.0125, .001));
    expect(indices.firstWhere((a) => a.$1 == 'BRVM 10').$3, closeTo(.109, .01));
    final top = [...stocks]..sort((a, b) => b.change.compareTo(a.change));
    expect(top.take(3).map((s) => s.code), ['BNBC', 'SIVC', 'ONTBF']);
    expect(bonds.length, 22);
    expect(bonds.firstWhere((b) => b.code == 'TPBJ.O1').quote, 'Non coté');
    // Appliquer deux fois le même relevé ne change rien.
    final cost = find1('SNTS').cost;
    applySnapshot(jsonDecode(File('test/snapshot.json').readAsStringSync()));
    expect(find1('SNTS').cost, cost);
  });

  for (final size in [const Size(360, 800), const Size(800, 1050)]) {
    testWidgets('Écrans en données réelles ${size.width}', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      final demo = Demo();
      await tester.pumpWidget(Access(demo: demo));
      Future<void> shot(String name) async {
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        if (Platform.environment['CAPTURES'] == '1')
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile('shots/reel-$name-${size.width.toInt()}.png'),
          );
      }

      Future<void> show(Widget w, String name) async {
        tester.element(find.byType(Shell)).open(w);
        await shot(name);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
      }

      await shot('accueil');
      demo.go(1);
      await shot('marche');
      for (final label in ['Obligations', 'Indices', 'Secteurs']) {
        await tester.tap(find.text(label));
        await shot(label.toLowerCase());
      }
      for (int i = 0; i < 4; i++) await show(Board(i), 'outil$i');
      await show(BondPage(bonds.first), 'obligation');
      await show(IndexPage(indices.first, '1J'), 'composite');
      await show(IndexPage(indices[1], '1J'), 'brvm30');
      await show(StockPage(find1('SNTS')), 'fiche');
      await show(const Ticket(), 'saisie');
      demo.go(2);
      await shot('portefeuille');
    });
  }
}
