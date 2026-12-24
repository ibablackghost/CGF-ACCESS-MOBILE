part of 'main.dart';

class Orders extends StatefulWidget {
  const Orders({super.key});
  @override
  State<Orders> createState() => _OrdersState();
}

class _OrdersState extends State<Orders> {
  int filter = 0;
  @override
  Widget build(BuildContext c) => scroll(c, [
    row(t('Mes ordres', 25, c.ink, 800), eye(c)),
    box(c, [
      row(
        t('Disponible à l’achat', 13, c.muted, 600),
        pill('${c.d.waiting.length} en attente', c.link),
      ),
      fit(t(c.d.money(c.d.free), 26, c.ink, 800)),
      gap(14),
      action(
        'Passer un ordre',
        () => c.open(const Ticket()),
        symbol: LucideIcons.plus,
      ),
    ]),
    tabs(
      c,
      ['Tous', 'En cours', 'Terminés'],
      filter,
      (i) => setState(() => filter = i),
    ),
    tradeList(
      c,
      c.d.orders.where(
        (o) => filter == 0 || (o.status == pending) == (filter == 1),
      ),
    ),
    note(c),
  ], max: 760);
}

Future<void> requestCancel(BuildContext c, Trade o) async {
  final d = c.d;
  final ok = await showDialog<bool>(
    context: c,
    builder: (c) => AlertDialog(
      title: t('Annuler cet ordre ?', 19, c.ink, 800),
      content: t(
        o.buy
            ? 'Les liquidités réservées seront libérées.'
            : 'Les titres réservés seront libérés.',
        14,
        c.muted,
        600,
      ),
      actions: [
        TextButton(onPressed: c.back, child: t('Conserver')),
        TextButton(
          onPressed: () => Navigator.pop(c, true),
          child: t('Confirmer l’annulation', 14, c.sign(-1)),
        ),
      ],
    ),
  );
  if (ok == true) d.cancel(o);
}

Widget tradeList(BuildContext c, Iterable<Trade> list) {
  final d = c.d;
  if (list.isEmpty) return empty(c, 'Aucun ordre pour cette sélection');
  return col([
    for (final o in list)
      box(c, [
        Row(
          children: [
            stockMark(c, o.stock),
            gap(10),
            Expanded(
              child: col([
                t(o.stock.name, 15, c.ink, 800),
                t(
                  '${o.side}  •  ${o.stock.code}',
                  12,
                  c.sign(o.buy ? 1 : -1),
                  700,
                ),
              ], 2),
            ),
            gap(5),
            pill(
              o.status,
              o.status == executed
                  ? c.sign(1)
                  : o.status == pending
                  ? c.link
                  : c.muted,
            ),
          ],
        ),
        gap(12),
        const Divider(),
        gap(11),
        duo(
          col([
            t(
              o.market ? 'Quantité × cours estimé' : 'Quantité × limite',
              12,
              c.muted,
              600,
            ),
            fit(t('${d.units(o.qty)} × ${d.money(o.limit)}', 13, c.ink, 700)),
          ], 3),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              t(session, 12, c.muted, 600),
              gap(3),
              fit(t(d.money(o.total), 14, c.ink, 800)),
            ],
          ),
        ),
        gap(8),
        t('${o.type}  •  Validité : ${o.validity}', 12, c.muted, 600),
        if (o.status == pending)
          TextButton(
            onPressed: () => requestCancel(c, o),
            child: t('Annuler l’ordre', 14, c.sign(-1), 800),
          ),
      ]),
  ], 12);
}

class Ticket extends StatefulWidget {
  final Stock? stock;
  final bool buy;
  const Ticket({super.key, this.stock, this.buy = true});
  @override
  State<Ticket> createState() => _TicketState();
}

class _TicketState extends State<Ticket> {
  late Stock s = widget.stock ?? stocks.first;
  late bool buy = widget.buy;
  final qty = TextEditingController();
  late final price = TextEditingController(text: s.price.toString());
  int step = 0;
  bool tried = false, market = false;
  int term = 0;
  DateTime until = DateTime(
    sessionDay.year,
    sessionDay.month,
    sessionDay.day + 7,
  );

  String get validity => switch (term) {
    0 => 'Jour',
    1 => 'Jusqu’au ${day(until)}',
    _ => 'À révocation',
  };

  Trade draft() => Trade(
    s,
    buy,
    int.tryParse(qty.text) ?? 0,
    market ? s.price : int.tryParse(price.text) ?? 0,
    pending,
    market,
    validity,
  );

  Future<void> pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: until,
      firstDate: DateTime(
        sessionDay.year,
        sessionDay.month,
        sessionDay.day + 1,
      ),
      lastDate: DateTime(sessionDay.year, sessionDay.month + 3, sessionDay.day),
      selectableDayPredicate: (day) => day.weekday <= DateTime.friday,
      helpText: 'Valable jusqu’au',
    );
    if (date != null && mounted)
      setState(() {
        until = date;
        term = 1;
      });
  }

  @override
  void dispose() {
    qty.dispose();
    price.dispose();
    super.dispose();
  }

  void change(Stock next) {
    s = next;
    price.text = s.price.toString();
    qty.clear();
    tried = false;
  }

  @override
  Widget build(BuildContext c) {
    final d = c.d, o = draft();
    final error = d.error(o);
    final amount = error == null ? d.money(o.total) : '—';
    void refresh() => setState(() {});
    void next() {
      FocusScope.of(c).unfocus();
      if (step == 2) {
        d.go(3);
        Navigator.of(c).popUntil((r) => r.isFirst);
        return;
      }
      if (d.error(draft()) != null) {
        setState(() {
          tried = true;
          step = 0;
        });
        return;
      }
      if (step == 1 && !d.submit(o)) return;
      setState(() => step++);
    }

    return page(c, ['Passer un ordre', 'Récapitulatif', 'Confirmation'][step], [
      Row(
        children: [
          for (int i = 0; i < 3; i++)
            Expanded(
              child: Container(
                height: 5,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: i <= step ? c.link : c.chip,
                  borderRadius: rad(4),
                ),
              ),
            ),
        ],
      ),
      row(
        t(
          ['1   Saisie', '2   Vérification', '3   Confirmation'][step],
          16,
          c.ink,
          800,
        ),
        eye(c),
      ),
      if (step == 0) ...[
        tabs(
          c,
          ['Achat', 'Vente'],
          buy ? 0 : 1,
          (i) => setState(() {
            buy = i == 0;
            if (!buy && s.qty == 0) change(d.owned.first);
          }),
        ),
        box(c, [
          line(
            c,
            s.name,
            leading: stockMark(c, s),
            () async {
              final pick = await pickStock(c, !buy);
              if (pick != null && mounted) setState(() => change(pick));
            },
            sub: '${s.code}  •  ${fcfa(s.price)}',
            end: Icon(LucideIcons.chevronsUpDown, color: c.link),
          ),
          const Divider(),
          stat(
            c,
            buy ? 'Liquidités disponibles' : 'Titres disponibles',
            buy ? d.money(d.free) : d.units(d.available(s)),
          ),
        ], pad: 13),
        number('Quantité', qty, refresh),
        col([
          t('Type d’ordre', 14, c.ink, 800),
          tabs(
            c,
            ['Cours limité', 'Marché'],
            market ? 1 : 0,
            (i) => setState(() => market = i == 1),
          ),
        ], 8),
        if (market)
          t(
            'Exécution au meilleur prix disponible. Le montant est estimé au dernier cours, ${fcfa(s.price)}.',
            13,
            c.muted,
            600,
          )
        else
          number('Cours limite (FCFA)', price, refresh),
        col([
          t('Validité', 14, c.ink, 800),
          tabs(
            c,
            ['Jour', 'À date', 'À révocation'],
            term,
            (i) => i == 1 ? pickDate() : setState(() => term = i),
          ),
        ], 8),
        if (tried && error != null)
          Semantics(liveRegion: true, child: t(error, 14, c.sign(-1))),
        box(c, [
          stat(c, 'Type d’ordre', o.type),
          stat(c, 'Validité', o.validity),
          stat(c, market ? 'Montant estimé' : 'Montant brut', amount, c.link),
        ]),
      ] else ...[
        if (step == 2)
          box(c, [
            Icon(LucideIcons.checkCircle2, size: 44, color: c.sign(1)),
            Center(child: t('Ordre simulé', 21, c.ink, 800)),
            t(
              'L’ordre est en attente. ${buy ? 'Les liquidités sont réservées.' : 'Les titres sont réservés.'} Vous pouvez l’annuler dans Mes ordres.',
              14,
              c.muted,
              600,
            ),
          ], space: 10),
        box(c, [
          t('${o.side} · ${s.name}', 19, c.ink, 800),
          gap(10),
          stat(c, 'Symbole', s.code),
          stat(c, 'Quantité', d.units(o.qty)),
          stat(c, 'Type d’ordre', o.type),
          stat(c, market ? 'Dernier cours' : 'Cours limite', d.money(o.limit)),
          stat(c, 'Validité', term == 0 ? 'Jour • $session' : o.validity),
          const Divider(),
          stat(
            c,
            market ? 'Montant estimé' : 'Montant brut',
            d.money(o.total),
            c.link,
          ),
        ]),
        if (step == 1)
          action('Modifier', () => setState(() => step = 0), soft: true),
      ],
      t('Simulation sans frais ni transmission à la BRVM.', 12, c.muted, 600),
      action(
        [
          'Vérifier l’ordre',
          'Confirmer la simulation',
          'Voir mes ordres',
        ][step],
        next,
      ),
    ]);
  }
}
