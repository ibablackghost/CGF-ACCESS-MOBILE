import 'dart:io';
import 'package:cgf_access/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await (FontLoader(
      'Manrope',
    )..addFont(rootBundle.load('assets/Manrope.ttf'))).load();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
    await (FontLoader('packages/lucide_icons/Lucide')
          ..addFont(rootBundle.load('packages/lucide_icons/assets/lucide.ttf')))
        .load();
  });
  for (final size in [const Size(360, 800), const Size(800, 1050)]) {
    testWidgets('Affichage ${size.width}', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      final demo = Demo();
      await tester.pumpWidget(Access(demo: demo));
      Future<void> shot(String name) async {
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        if (Platform.environment['CAPTURES'] == '1') {
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile('shots/$name-${size.width.toInt()}.png'),
          );
        }
      }

      await shot('home');
      demo.go(1);
      await shot("market");
      await tester.tap(find.text("Obligations"));
      await shot("obligations");
      await tester.tap(find.text("Actions"));
      await tester.pumpAndSettle();
      Future<void> show(Widget w, String name) async {
        tester.element(find.byType(Market)).open(w);
        await shot(name);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
      }

      for (int i = 0; i < 4; i++) {
        await show(Board(i), "board$i");
      }
      await show(IndexPage(indices.first, "1J"), "indice");
      await show(const SectorPage(1), "secteur");
      tester.element(find.byType(Market)).open(StockPage(stocks.first));
      await shot("fiche");
      for (final label in ["Marché", "Position", "Ordres"]) {
        await tester.tap(find.text(label).last);
        await shot("fiche$label");
      }
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await show(AlertPage(stocks.first), "alerte");
      await show(const Results(), "resultats");
      demo.go(2);
      await shot("portefeuille");
      demo.go(3);
      await shot("ordres");
      await tester.tap(find.text("Passer un ordre"));
      await shot("saisie");
      await tester.enterText(find.byType(TextField).first, "5");
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text("Vérifier l’ordre"));
      await tester.tap(find.text("Vérifier l’ordre"));
      await shot("recap");
      await tester.ensureVisible(find.text("Confirmer la simulation"));
      await tester.tap(find.text("Confirmer la simulation"));
      await shot("confirmation");
      await tester.ensureVisible(find.text("Voir mes ordres"));
      await tester.tap(find.text("Voir mes ordres"));
      await shot("attente");
      demo.go(4);
      await shot("profil");
      demo.go(1);
      await tester.pumpAndSettle();
      await show(const Inbox(), "messages");
      await show(const Statements(), "releves");
      for (int i = 0; i < 4; i++) {
        await show(Statement(i), "releve$i");
        if (i < 3) await show(Info(i), "info$i");
      }
      demo.dark = true;
      demo.go(0);
      await shot("nuit");
      // PAGES
    });
  }
}
