import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'theme/app_theme.dart';
import 'screens/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://yeuqamjfokqvbmcdhxzh.supabase.co',
    publishableKey: 'sb_publishable_hNXaSzKFFkcEr5Vx1eg4dA_jZnhQIE0',
  );

  runApp(const FitTrackApp());
}

class FitTrackApp extends StatelessWidget {
  const FitTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FitTrack',
      theme: AppTheme.darkTheme,
      home: const HomePage(),
    );
  }
}