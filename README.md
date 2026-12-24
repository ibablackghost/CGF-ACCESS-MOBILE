# CGF Access 2.2 • Démonstration Flutter

Interface en français, en mode clair ou sombre, pour téléphone et tablette. Cette démo fonctionne en mémoire avec 48 valeurs et une séance fictive du 22 décembre 2026. Le compte d’Aminata, son historique et les cours sont fictifs. Aucune opération n’est transmise. Fermer complètement l’app ou recharger la page réinitialise les simulations et les préférences.

## Démarrage

Environnement utilisé pour la livraison : Flutter 3.41.5, Dart 3.11.3, Java 17, Android SDK 36. Décompresser le ZIP, ouvrir le dossier cgf_access contenant pubspec.yaml puis lancer les commandes suivantes.

```sh
flutter pub get
flutter test
flutter run -d chrome
```

Sur un téléphone Android connecté en USB avec le débogage activé, utiliser `flutter devices` puis `flutter run -d IDENTIFIANT` avec le bon identifiant. Pour compiler les deux versions localement, utiliser les commandes ci-dessous.

```sh
flutter build apk --release
flutter build web --release --no-web-resources-cdn
```

L’APK se trouve dans build/app/outputs/flutter-apk/app-release.apk. Le dossier build/web se sert en HTTP. Le fichier HTML autonome livré séparément peut aussi s’ouvrir directement dans Chrome ou Edge.

## Parcours à essayer

- **Accueil** — lire directement la valeur du compte, le total du portefeuille en titres, les liquidités totales, disponibles et réservées et la plus-value latente. Le rendement latent est rapporté au coût d’acquisition des titres. Toucher l’œil masque les six montants et ce rendement. Les courbes par période restent dans le portefeuille et les fiches de marché.
- **Marché** — rechercher SNTS, modifier les favoris, puis ouvrir la fiche, le carnet ou une alerte. Le menu Outils regroupe le Top 5, le palmarès, le ticker et les échanges exceptionnels.
- **Portefeuille** — comparer les performances en pourcentage, vérifier la répartition et le détail des résultats.
- **Ordres** — simuler l’achat de 2 titres Sonatel à 24 500 FCFA. Revenir sur Accueil. Le disponible passe de 695 000 à 646 000 FCFA et 49 000 FCFA sont réservés. Le total du compte reste à 12 450 000 FCFA. Annuler l’ordre pour récupérer le disponible initial.
- **Profil** — activer le mode sombre et le masquage automatique, consulter les relevés et les notifications.

## Tests et signature

Les tests couvrent le calcul des réservations, l’annulation, les parcours d’achat et de vente, le masquage, la recherche, les filtres, le carnet et l’affichage à plusieurs largeurs. Pour régénérer les captures Flutter sous Linux ou macOS, exécuter `CAPTURES=1 flutter test --update-goldens test/visual_test.dart`. Les images apparaissent dans test/shots.

Le paquet Android est sn.cgfbourse.demo.mobile. L’APK livré utilise une clé de démonstration privée, exclue de l’archive. Pour une compilation locale, Gradle utilise par défaut la clé de débogage. Pour utiliser votre propre clé de test, définir CGF_STORE avec le chemin absolu du magasin de clés et CGF_PASS avec son mot de passe. L’alias prévu est access avec le même mot de passe. Deux APK signés avec des clés différentes ne peuvent pas se mettre à jour mutuellement. Si une autre démo portant le même identifiant est déjà installée, la désinstaller avant de changer de signature.

La police Manrope et sa licence sont fournies dans assets. Les graphiques sont dessinés avec CustomPainter. Le modèle partagé Demo et DemoScope se trouvent dans lib/demo.dart.
