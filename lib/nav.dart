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
                      Builder(builder: (drawerContext) => IconButton(
                        tooltip: 'Menu',
                        icon: Icon(LucideIcons.menu, color: c.ink),
                        onPressed: () => Scaffold.of(drawerContext).openDrawer(),
                      )),
                      gap(2),
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: c.paper,
                          borderRadius: rad(14),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x14111827),
                              blurRadius: 16,
                              offset: Offset(0, 6),
                            ),
                          ],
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
                                        navy,
                                        const Color(0xff0E2C58),
                                        green,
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
                        child: Center(
                          child: t(
                            i == 0 ? 'Bonjour, Aminata' : labels[i],
                            18,
                            c.ink,
                            800,
                          ),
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
        drawer: AppDrawer(demo: demo),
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
                borderRadius: rad(28),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x1A111827),
                    blurRadius: 24,
                    offset: Offset(0, 8),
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
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  icons[j],
                                  size: 20,
                                  color: i == j ? white : c.muted,
                                ),
                                if (i == j) ...[
                                  gap(6),
                                  Flexible(
                                    child: t(labels[j], 13, white, 700),
                                  ),
                                ] else
                                  Offstage(child: t(labels[j], 11, c.muted)),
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
