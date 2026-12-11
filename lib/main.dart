import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'database/app_database.dart';
import 'core/number_formatting/number_format_settings.dart';
import 'features/account_management/screens/account_management_page.dart';
import 'features/market/services/market_data_gateway.dart';
import 'core/market_data/market_data_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) {
    // Web preview stores its isolated database in this browser's IndexedDB.
    // Android continues using the native sqflite factory unchanged.
    databaseFactory = databaseFactoryFfiWeb;
  }
  await AppDatabase.instance.database;
  await NumberFormatSettings.instance.load();
  unawaited(MarketDataGateway.instance.initialize());
  unawaited(MarketDataService.instance.initialize());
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
