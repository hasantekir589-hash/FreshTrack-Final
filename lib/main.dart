import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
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
    // Consumer kullanarak null hatasını (unchecked_use_of_nullable_value) engelliyoruz
    return Consumer<ProductViewModel>(
      builder: (context, viewModel, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'FreshTrack Pro',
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
