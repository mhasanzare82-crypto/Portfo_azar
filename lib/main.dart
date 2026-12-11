import 'package:flutter/material.dart';
import 'database/app_database.dart';
import 'features/account_management/screens/account_management_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppDatabase.instance.database;
  runApp(const PortfoAzarApp());
}

class PortfoAzarApp extends StatelessWidget {
  const PortfoAzarApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'پورتفو اصلی',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF246BFD),
          ),
          useMaterial3: true,
        ),
        // Persian is the app's primary language: inherit RTL throughout the UI.
        builder: (context, child) => Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        ),
        home: const AccountManagementPage(),
      );
}
