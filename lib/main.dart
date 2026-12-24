import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';
part 'nav.dart';
part 'ui.dart';
part 'demo.dart';
part 'live.dart';
part 'charts.dart';
part 'home.dart';
part 'market.dart';
part 'stock_page.dart';
part 'orders.dart';
part 'account.dart';
part 'performance.dart';
part 'cgf_pages.dart';
part 'login.dart';

void main() => runApp(Access(demo: Demo()..start()));

class Access extends StatelessWidget {
  final Demo demo;
  const Access({super.key, required this.demo});
  @override
  Widget build(BuildContext context) => DemoScope(
    demo: demo,
    child: ListenableBuilder(
      listenable: demo,
      builder: (c, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'CGF Access · Démo',
        locale: const Locale('fr'),
        supportedLocales: const [Locale('fr')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: theme(false),
        darkTheme: theme(true),
        themeMode: demo.dark ? ThemeMode.dark : ThemeMode.light,
        home: const LoginPage(),
      ),
    ),
  );
}
