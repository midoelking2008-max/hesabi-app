import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';
import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'services/store.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const HesabiApp());
}

class HesabiApp extends StatefulWidget {
  const HesabiApp({super.key});

  @override
  State<HesabiApp> createState() => _HesabiAppState();
}

class _HesabiAppState extends State<HesabiApp> {
  final HesabiStore _store = HesabiStore();

  @override
  void initState() {
    super.initState();
    _store.init();
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        return MaterialApp(
          title: 'حساباتي',
          debugShowCheckedModeBanner: false,
          locale: const Locale('ar', 'EG'),
          supportedLocales: const [Locale('ar', 'EG'), Locale('ar'), Locale('en')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: _store.settings.darkMode ? ThemeMode.dark : ThemeMode.light,
          home: !_store.loaded
              ? const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                )
              : _store.currentUser == null
                  ? LoginScreen(store: _store)
                  : HomeShell(store: _store),
        );
      },
    );
  }
}
