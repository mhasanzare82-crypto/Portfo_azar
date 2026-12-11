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
          useMaterial3: true,
          brightness: Brightness.dark,
          scaffoldBackgroundColor: const Color(0xFF10151D),
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFF39C6A5),
            onPrimary: Color(0xFF071B17),
            secondary: Color(0xFF39C6A5),
            surface: Color(0xFF1A222E),
            onSurface: Color(0xFFE8EEF5),
            error: Color(0xFFFF6B75),
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF10151D),
            foregroundColor: Color(0xFFE8EEF5),
            elevation: 0,
            centerTitle: false,
            titleTextStyle: TextStyle(
              color: Color(0xFFE8EEF5),
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
          cardTheme: CardThemeData(
            color: const Color(0xFF1A222E),
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: Color(0xFF293444)),
            ),
          ),
          listTileTheme: const ListTileThemeData(
            iconColor: Color(0xFF39C6A5),
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 5),
            textColor: Color(0xFFE8EEF5),
          ),
          dividerTheme: const DividerThemeData(color: Color(0xFF293444)),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: const Color(0xFF151D28),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF354255)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF354255)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF39C6A5), width: 1.5),
            ),
          ),
          floatingActionButtonTheme: const FloatingActionButtonThemeData(
            backgroundColor: Color(0xFF39C6A5),
            foregroundColor: Color(0xFF071B17),
          ),
          snackBarTheme: const SnackBarThemeData(
            behavior: SnackBarBehavior.floating,
            backgroundColor: Color(0xFF293444),
          ),
        ),
        // Persian is the app's primary language: inherit RTL throughout the UI.
        builder: (context, child) => Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        ),
        home: const AccountManagementPage(),
      );
}
