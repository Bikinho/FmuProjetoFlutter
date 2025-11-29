import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/data_provider.dart';
import 'screens/login_screen.dart';
import 'screens/main_screen.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FmuApp());
}

class FmuApp extends StatelessWidget {
  const FmuApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Usamos MultiProvider com dois providers independentes, que é mais simples e corrige o bug.
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => DataProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: MaterialApp(
        title: 'FMU Presença',
        theme: AppTheme.themeData,
        debugShowCheckedModeBanner: false,
        home: Consumer<AuthProvider>(
          builder: (context, auth, _) {
            // A lógica aqui permanece a mesma, mas agora funciona corretamente.
            return auth.isLoggedIn ? const MainScreen() : const LoginScreen();
          },
        ),
      ),
    );
  }
}
