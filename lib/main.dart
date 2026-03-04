import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rutic_app/providers/app_provider.dart';
import 'package:rutic_app/theme/app_theme.dart';
import 'package:rutic_app/screens/home_screen.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppProvider()),
      ],
      child: const RuticApp(),
    ),
  );
}

class RuticApp extends StatelessWidget {
  const RuticApp({super.key});

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);
    
    return MaterialApp(
      title: 'Rutic Anxiety Relief',
      debugShowCheckedModeBanner: false,
      theme: appProvider.currentTheme,
      home: const HomeScreen(),
    );
  }
}
