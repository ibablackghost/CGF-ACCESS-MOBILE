import 'package:flutter/services.dart';

import 'package:cgf_access/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await (FontLoader(
      'Manrope',
    )..addFont(rootBundle.load('assets/Manrope.ttf'))).load();
  });
  for (final size in [
    const Size(360, 740),
    const Size(600, 960),
    const Size(1024, 768),
  ]) {
    testWidgets('Navigation, recherche et ordres à ${size.width}', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      final d = Demo();
      await tester.pumpWidget(Access(demo: d));
      await tester.pumpAndSettle();
      Future<void> tap(Finder finder) async {
        await tester.ensureVisible(finder);
        await tester.pumpAndSettle();
        await tester.tap(finder);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }

      Future<void> text(String s) => tap(find.text(s).last);
      void checkSummary({required bool reserved}) {
        expect(find.byType(Balance), findsOneWidget);
        expect(
          find.text('12 450 000 FCFA', findRichText: true),
          findsOneWidget,
        );
        expect(find.text('11 755 000 FCFA'), findsOneWidget);
        expect(find.text('+715 000 FCFA'), findsOneWidget);
        expect(find.text('+6,48 %'), findsOneWidget);
        expect(find.text('695 000 FCFA'), findsNWidgets(reserved ? 1 : 2));
        expect(find.text(reserved ? '49 000 FCFA' : '0 FCFA'), findsOneWidget);
        expect(
          find.text('646 000 FCFA'),
          reserved ? findsOneWidget : findsNothing,
        );
      }

      checkSummary(reserved: false);
      for (final label in ['1J', '1S', '1M', '3M', '6M', '1A', 'sur 1 mois']) {
        expect(find.text(label), findsNothing);
      }
      await tap(find.byTooltip('Masquer les montants'));
      expect(
        find.descendant(
          of: find.byType(Balance),
          matching: find.textContaining('FCFA', findRichText: true),
        ),
        findsNothing,
      );
      expect(find.text('+6,48 %'), findsNothing);
      expect(find.text('••••••'), findsNWidgets(6));
      await tap(find.byTooltip('Afficher les montants'));
      await text('Marché');
      await tester.enterText(find.byType(TextField), 'snts');
      await tester.pumpAndSettle();
      expect(find.text('Sonatel'), findsOneWidget);
      await text('Baisses');
      expect(find.text('Aucune valeur trouvée'), findsOneWidget);
      await text('Hausses');
      await text('Sonatel');
      await text('Marché');
      expect(find.text('Carnet d’ordres'), findsOneWidget);
      expect(find.text('24 475 FCFA'), findsOneWidget);
      await text('Vendre');
      await tester.enterText(find.byType(TextField).first, '251');
      await text('Vérifier l’ordre');
      expect(find.text('Titres disponibles insuffisants.'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, '10');
      await text('Vérifier l’ordre');
      await text('Confirmer la simulation');
      await text('Voir mes ordres');
      expect(d.available(stocks.first), 240);
      await text('En cours');
      await text('Annuler l’ordre');
      await text('Conserver');
      expect(d.available(stocks.first), 240);
      await text('Annuler l’ordre');
      await text('Confirmer l’annulation');
      expect(d.available(stocks.first), 250);
      await text('Passer un ordre');
      await tester.enterText(find.byType(TextField).first, '2');
      await text('Vérifier l’ordre');
      await text('Confirmer la simulation');
      await text('Voir mes ordres');
      expect(d.free, 646000);
      await text('Accueil');
      checkSummary(reserved: true);
      await text('Ordres');
      await text('Annuler l’ordre');
      await text('Confirmer l’annulation');
      expect(d.free, 695000);

      // Liste des titres centrée, ordre au marché et validité à date.
      await text('Passer un ordre');
      await text('Sonatel');
      final list = tester.getRect(
        find
            .descendant(
              of: find.byType(Dialog),
              matching: find.byType(Material),
            )
            .first,
      );
      expect(list.center.dx, closeTo(size.width / 2, 1));
      expect(list.center.dy, closeTo(size.height / 2, 1));
      await text('Orange CI');
      expect(find.byType(Dialog), findsNothing);
      await tester.enterText(find.byType(TextField).first, '2');
      expect(find.byType(TextField), findsNWidgets(2));
      await text('Marché');
      expect(find.byType(TextField), findsOneWidget);
      await text('À révocation');
      await text('À date');
      await text('30');
      await text('OK');
      expect(find.text('Jusqu’au 30/12/2026'), findsOneWidget);
      await text('Vérifier l’ordre');
      expect(find.text('Montant estimé'), findsOneWidget);
      await text('Confirmer la simulation');
      await text('Voir mes ordres');
      expect(d.orders.first.market, isTrue);
      expect(d.orders.first.validity, 'Jusqu’au 30/12/2026');
      expect(d.free, 665000);
      await text('Annuler l’ordre');
      await text('Confirmer l’annulation');
      expect(d.free, 695000);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(d.tab, 0);
      checkSummary(reserved: false);
    });
  }
}
