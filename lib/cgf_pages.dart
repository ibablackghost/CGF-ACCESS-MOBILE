part of 'main.dart';

const reports = [
  'Relevé mensuel',
  'Relevé espèces',
  'Relevé titres',
  'Relevé trimestriel',
];
void statements(BuildContext c) => c.open(const Statements());
void notifications(BuildContext c) {
  c.d
    ..unread = false
    ..update();
  c.open(const Inbox());
}

class Profile extends StatelessWidget {
  const Profile({super.key});
  @override
  Widget build(BuildContext c) {
    final d = c.d;
    Widget setting(String label, bool value, ValueChanged<bool> set) =>
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: t(label, 14, c.ink),
          value: value,
          onChanged: (v) {
            set(v);
            d.update();
          },
        );
    return scroll(c, [
      t('Mon profil', 25, c.ink, 800),
      Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xff0f2656), Color(0xff234b98)],
          ),
          borderRadius: rad(24),
        ),
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            CircleAvatar(
              radius: 27,
              backgroundColor: const Color(0xffdfecff),
              child: t('AD', 19, navy, 800),
            ),
            gap(14),
            Expanded(
              child: col([
                t('Aminata Diop', 19, white, 800),
                t(
                  'Compte-titres  •  DEMO-001',
                  12,
                  const Color(0xffd5e3ff),
                  600,
                ),
              ], 4),
            ),
          ],
        ),
      ),
      box(c, [
        entries([
          line(
            c,
            'Mes relevés',
            () => statements(c),
            symbol: LucideIcons.fileText,
          ),
          line(
            c,
            'Notifications',
            () => notifications(c),
            symbol: LucideIcons.bell,
            end: d.unread ? pill('Non lu', c.sign(-1)) : null,
          ),
          line(
            c,
            'Informations personnelles',
            () => c.open(const Info(0)),
            symbol: LucideIcons.userCircle,
          ),
          line(
            c,
            'Mot de passe',
            () => c.open(const Info(1)),
            symbol: LucideIcons.lock,
          ),
          line(
            c,
            'À propos',
            () => c.open(const Info(2)),
            symbol: LucideIcons.info,
          ),
        ]),
      ], pad: 14),
      box(c, [
        t('Réglages', 18, c.ink, 800),
        entries([
          setting('Mode sombre', d.dark, (v) => d.dark = v),
          setting('Masquer les montants', d.hidden, (v) => d.hidden = v),
          setting(
            'Masquage automatique en quittant l’app',
            d.autoHide,
            (v) => d.autoHide = v,
          ),
        ]),
      ]),
      note(c),
    ], max: 760);
  }
}

class Info extends StatelessWidget {
  final int type;
  const Info(this.type, {super.key});
  @override
  Widget build(
    BuildContext c,
  ) => page(c, ['Informations personnelles', 'Mot de passe', 'À propos'][type], [
    if (type == 0)
      box(c, [
        t('Profil fictif', 17, c.ink, 800),
        stat(c, 'Nom', 'Aminata Diop'),
        stat(c, 'Ville', 'Dakar, Sénégal'),
        stat(c, 'Compte', 'Titres • Libre'),
        stat(c, 'Identifiant', 'DEMO-001'),
        stat(c, 'Courriel', 'aminata@example.org'),
      ])
    else if (type == 1)
      box(c, [
        Icon(LucideIcons.shieldCheck, color: c.link, size: 36),
        t('Accès de démonstration', 18, c.ink, 800),
        t(
          'Cette version locale ne demande aucun mot de passe. Aucune modification de vos identifiants CGF Bourse n’est possible ici.',
          14,
          c.muted,
          600,
        ),
      ], space: 14)
    else
      box(c, [
        t('CGF Access', 23, c.ink, 800),
        t('CGF Bourse • Démo 2.1', 14, c.link),
        t(
          live
              ? 'Cours, indices et obligations fournis par CGF Access, séance du $session. Le compte est fictif. Les ordres et les alertes restent sur cet appareil pendant la session et ne sont jamais transmis.'
              : 'Compte et données de marché fictifs, séance figée au 22 décembre 2026. Les ordres et les alertes restent sur cet appareil pendant la session et ne sont jamais transmis.',
          14,
          c.muted,
          600,
        ),
        t(
          'Redémarrer la démo rétablit le portefeuille initial.',
          14,
          c.muted,
          600,
        ),
      ], space: 12),
    note(c),
  ]);
}

class Inbox extends StatelessWidget {
  const Inbox({super.key});
  @override
  Widget build(BuildContext c) {
    final d = c.d;
    return page(c, 'Notifications', [
      t(session, 13, c.muted),
      box(c, [
        entries([
          line(
            c,
            'Relevé mensuel disponible',
            () => statements(c),
            symbol: LucideIcons.fileText,
            sub: 'Décembre • Situation au 22 décembre',
          ),
          for (final e in d.alerts.entries)
            line(
              c,
              'Alerte enregistrée • ${e.key}',
              () =>
                  c.open(AlertPage(stocks.firstWhere((s) => s.code == e.key))),
              symbol: LucideIcons.bellRing,
              sub: e.value,
            ),
          for (final o in d.orders)
            line(
              c,
              '${o.side} ${o.stock.code} • ${o.status}',
              () => c.open(StockPage(o.stock)),
              sub:
                  '${o.market ? 'Au marché' : 'Limite ${d.money(o.limit)}'}   •   ${d.units(o.qty)} titres',
              symbol: LucideIcons.clipboardList,
            ),
        ]),
      ]),
      note(c),
    ]);
  }
}

class Statements extends StatelessWidget {
  const Statements({super.key});
  @override
  Widget build(BuildContext c) => page(c, 'Mes relevés', [
    t('Situation au $session', 14, c.muted),
    box(c, [
      entries([
        for (int i = 0; i < reports.length; i++)
          line(
            c,
            reports[i],
            () => c.open(Statement(i)),
            symbol: LucideIcons.fileText,
            sub: i == 3
                ? '4ᵉ trimestre 2026 • En cours'
                : 'Décembre 2026 • En cours',
          ),
      ]),
    ]),
    note(c),
  ]);
}

class Statement extends StatelessWidget {
  final int type;
  const Statement(this.type, {super.key});
  @override
  Widget build(BuildContext c) {
    final d = c.d;
    return page(c, reports[type], [
      row(
        t(
          type == 3 ? '01/10 au 22/12/2026' : '01/12 au 22/12/2026',
          16,
          c.ink,
          800,
        ),
        eye(c),
      ),
      if (type != 2) ...[
        funds(c),
        box(c, [
          t('Mouvements espèces', 17, c.ink, 800),
          stat(c, 'Solde initial', d.money(d.cash + 218000 - d.dividends)),
          stat(c, 'Dividendes', d.money(d.dividends)),
          stat(c, 'Achat SNTS', d.money(-218000)),
          stat(c, 'Solde final', d.money(d.cash)),
        ]),
      ],
      if (type != 1) positions(c),
      if (type == 0 || type == 3)
        box(c, [
          stat(c, 'Total général', d.money(d.total)),
          stat(c, 'Résultat latent', d.money(d.gain)),
        ]),
      t('Aperçu fictif sans valeur de justificatif.', 13, c.muted, 600),
    ]);
  }
}
