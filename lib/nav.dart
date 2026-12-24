part of 'main.dart';

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> with WidgetsBindingObserver {
  late Demo demo;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    demo = context.d;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s != AppLifecycleState.resumed && demo.autoHide && !demo.hidden)
      demo.toggle();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext c) {
    final i = demo.tab;
    return PopScope(
      canPop: i == 0,
      onPopInvokedWithResult: (ok, _) {
        if (!ok) demo.go(0);
      },
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Center(
                child: Container(
                  constraints: BoxConstraints(maxWidth: c.wide ? 1200 : 620),
                  padding: const EdgeInsets.fromLTRB(18, 13, 18, 10),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: navy,
                          borderRadius: rad(13),
                        ),
                        child: Center(
                          child: Transform(
                            transform: Matrix4.skewX(-.22),
                            alignment: Alignment.center,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              spacing: 2,
                              children: [
                                for (int j = 0; j < 3; j++)
                                  Container(
                                    width: 4.2,
                                    height: 10 + j * 4.5,
                                    decoration: BoxDecoration(
                                      color: [
                                        white,
                                        const Color(0xff9bbcfc),
                                        const Color(0xff61e5be),
                                      ][j],
                                      borderRadius: rad(1),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      gap(9),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            fit(
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  t('CGF', 19, c.ink, 800),
                                  if (i == 0) t(' Access', 19, c.link, 700),
                                  gap(8),
                                  badge(c),
                                ],
                              ),
                            ),
                            if (i == 0) t('Bonjour, Aminata', 12, c.muted, 600),
                          ],
                        ),
                      ),
                      Stack(
                        children: [
                          icon(
                            LucideIcons.bell,
                            'Notifications',
                            () => notifications(c),
                            c.ink,
                          ),
                          if (demo.unread)
                            Positioned(
                              top: 10,
                              right: 11,
                              child: Container(
                                height: 10,
                                width: 10,
                                decoration: BoxDecoration(
                                  color: red,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    width: 1.5,
                                    color: c.paper,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      gap(6),
                      Tooltip(
                        message: 'Mon profil',
                        child: press(
                          CircleAvatar(
                            radius: 19,
                            backgroundColor: c.chip,
                            child: t('AD', 13, c.ink, 800),
                          ),
                          () => demo.go(4),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: [
                  const Home(),
                  const Market(),
                  const Account(),
                  const Orders(),
                  const Profile(),
                ][i],
              ),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Center(
            heightFactor: 1,
            child: Container(
              margin: const EdgeInsets.fromLTRB(8, 6, 8, 8),
              constraints: const BoxConstraints(maxWidth: 680),
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: c.paper,
                borderRadius: rad(26),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x100f2956),
                    blurRadius: 22,
                    offset: Offset(0, -3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  for (int j = 0; j < 5; j++)
                    Expanded(
                      flex: j == 2 ? 125 : 100,
                      child: Semantics(
                        selected: i == j,
                        child: press(
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 2,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: i == j ? navy : null,
                              borderRadius: rad(18),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  icons[j],
                                  size: 21,
                                  color: i == j ? white : c.muted,
                                ),
                                gap(4),
                                fit(
                                  t(
                                    labels[j],
                                    c.wide ? 13 : 11,
                                    i == j ? white : c.muted,
                                    800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          () => demo.go(j),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
