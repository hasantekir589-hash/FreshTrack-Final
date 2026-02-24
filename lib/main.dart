import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// BU ÜÇ SATIRI EKLEDİK: Türkçe dil desteği için şart
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:freshtrack/features/product/presentation/viewmodels/product_viewmodel.dart';
import 'package:freshtrack/features/product/presentation/pages/dashboard_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (_) => ProductViewModel(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductViewModel>(
      builder: (context, viewModel, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'FreshTrack Pro',

          // --- TÜRKÇE DİL AYARLARI BURADA BAŞLIYOR ---
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('tr', 'TR'), // Sadece Türkçe desteği verdik
          ],
          locale: const Locale(
            'tr',
            'TR',
          ), // Uygulama varsayılan olarak Türkçe açılacak

          // --- TÜRKÇE DİL AYARLARI BURADA BİTTİ ---
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.green,
              brightness: viewModel.isDarkMode
                  ? Brightness.dark
                  : Brightness.light,
            ),
            useMaterial3: true,
          ),
          home: const DashboardPage(),
        );
      },
    );
  }
}
