part of 'main.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final account = TextEditingController();
  final password = TextEditingController();
  bool biometric = false;
  bool obscure = true;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: col([
              Image.asset('assets/cgf-access.png', height: 72),
              gap(26),
              t('Bienvenue sur CGF Access', 25, navy, 800),
              t('Connectez-vous à votre espace client', 14, const Color(0xff607089), 600),
              gap(22),
              TextField(controller: account, keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Numéro de compte', prefixIcon: Icon(LucideIcons.creditCard))),
              gap(12),
              TextField(controller: password, obscureText: obscure,
                decoration: InputDecoration(labelText: 'Mot de passe', prefixIcon: const Icon(LucideIcons.lock), suffixIcon: IconButton(icon: Icon(obscure ? LucideIcons.eye : LucideIcons.eyeOff), onPressed: () => setState(() => obscure = !obscure)))),
              Align(alignment: Alignment.centerRight, child: TextButton(onPressed: () => _message(context, 'Un lien de réinitialisation sera envoyé après vérification de votre identité.'), child: const Text('Mot de passe oublié ?'))),
              action('Se connecter', () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const Shell())), symbol: LucideIcons.logIn),
              gap(10),
              OutlinedButton.icon(onPressed: () => setState(() => biometric = !biometric), icon: Icon(biometric ? LucideIcons.fingerprint : LucideIcons.scanFace), label: Text(biometric ? 'Biométrie activée' : 'Configurer la connexion biométrique'), style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(50), foregroundColor: navy, side: const BorderSide(color: navy), shape: RoundedRectangleBorder(borderRadius: rad(16)))),
              gap(20),
              const Divider(),
              TextButton(onPressed: () => _message(context, 'L’ouverture de compte sera disponible prochainement.'), child: const Text('Ouvrir un compte CGF')),
            ], 8),
          ),
        ),
      ),
    ),
  );
  void _message(BuildContext c, String text) => ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(text)));
}

class AppDrawer extends StatelessWidget {
  final Demo demo;
  const AppDrawer({super.key, required this.demo});
  @override
  Widget build(BuildContext context) => Drawer(
    backgroundColor: const Color(0xff171717),
    child: SafeArea(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(color: const Color(0xff333333), padding: const EdgeInsets.fromLTRB(24, 28, 18, 24), child: col([
        t('Compte N° 0338631036', 17, Colors.white, 600),
        t('M. PAPA IBRAHIMA DIAGNE', 16, const Color(0xffdddddd), 500),
      ], 8)),
      _item(context, LucideIcons.home, 'Accueil', () => demo.go(0)),
      _item(context, LucideIcons.creditCard, 'Comptes', () => demo.go(2)),
      _item(context, LucideIcons.layers, 'Marché', () => demo.go(1)),
      _item(context, LucideIcons.userRound, 'Mes informations personnelles', () => demo.go(4)),
      _item(context, LucideIcons.lockKeyhole, 'Modifier mon mot de passe', () => Navigator.pop(context)),
      _item(context, LucideIcons.info, 'À propos de CGF Access', () => Navigator.pop(context)),
      const Spacer(),
      _item(context, LucideIcons.logOut, 'Quitter', () => Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginPage()), (_) => false)),
    ])),
  );
  Widget _item(BuildContext c, IconData iconData, String label, VoidCallback onTap) => ListTile(leading: Icon(iconData, color: const Color(0xffe4e8ee), size: 23), title: t(label, 15, const Color(0xffe4e8ee), 600), onTap: () { Navigator.pop(c); onTap(); });
}
