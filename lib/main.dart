import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

// Servis ve ViewModel Importları
import 'core/services/notification_service.dart';
import 'features/product/presentation/viewmodels/product_viewmodel.dart';
import 'features/product/presentation/pages/dashboard_page.dart';

void main() async {
  // 1. Flutter motorunu başlat
  WidgetsFlutterBinding.ensureInitialized();

  // 2. BİLDİRİM SERVİSİNİ UYANDIR (İzinler ve Saat Dilimi Ayarı)
  await NotificationService().initNotification();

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

          // --- TÜRKÇE DİL DESTEĞİ ---
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('tr', 'TR')],
          locale: const Locale('tr', 'TR'),

          // --- DİNAMİK TEMA AYARLARI ---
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
