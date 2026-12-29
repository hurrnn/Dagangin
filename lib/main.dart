import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/constants/app_constants.dart';
import 'core/database/database.dart';
import 'core/utils/store_settings_controller.dart';
import 'core/widgets/startup_failure_app.dart';
import 'features/menu/pages/menu_page.dart';
import 'features/pos/pages/pos_page.dart';
import 'features/recap/pages/recap_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  final database = AppDatabase();
  final storeSettings = StoreSettingsController(database: database);
  try {
    await storeSettings.load();
  } catch (error, stackTrace) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stackTrace,
        library: 'aplikasi_dagang startup',
        context: ErrorDescription('while opening local data'),
      ),
    );
    runApp(StartupFailureApp(error: error));
    return;
  }
  runApp(MainApp(database: database, storeSettings: storeSettings));
}

class MainApp extends StatefulWidget {
  const MainApp({
    required this.database,
    required this.storeSettings,
    super.key,
  });

  final AppDatabase database;
  final StoreSettingsController storeSettings;

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      PosPage(database: widget.database, storeSettings: widget.storeSettings),
      RecapPage(database: widget.database),
      MenuPage(database: widget.database, storeSettings: widget.storeSettings),
    ];
    return ValueListenableBuilder<String>(
      valueListenable: widget.storeSettings.storeName,
      builder: (context, storeName, _) => MaterialApp(
        title: widget.storeSettings.hasSavedName
            ? storeName
            : StoreSettingsController.fallbackAppName,
        debugShowCheckedModeBanner: false,
        theme: _buildTheme(),
        home: Scaffold(
          body: SafeArea(
            child: IndexedStack(index: _selectedIndex, children: pages),
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) =>
                setState(() => _selectedIndex = index),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.point_of_sale_outlined),
                selectedIcon: Icon(Icons.point_of_sale),
                label: 'Kasir',
              ),
              NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long),
                label: 'Rekap',
              ),
              NavigationDestination(
                icon: Icon(Icons.restaurant_menu_outlined),
                selectedIcon: Icon(Icons.restaurant_menu),
                label: 'Menu',
              ),
            ],
          ),
        ),
      ),
    );
  }

  ThemeData _buildTheme() {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppColors.primary,
          onPrimary: AppColors.onPrimary,
          secondary: AppColors.accent,
          surface: AppColors.surface,
          onSurface: AppColors.onSurface,
          error: AppColors.error,
          onError: AppColors.onError,
        );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.surface,
      fontFamily: 'Plus Jakarta Sans',
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surfaceCard,
        indicatorColor: AppColors.accentContainer,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            color: states.contains(WidgetState.selected)
                ? AppColors.primary
                : AppColors.onSurfaceVariant,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          minimumSize: const Size(48, 52),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.onSurface,
          side: const BorderSide(color: AppColors.outlineVariant),
          minimumSize: const Size(48, 48),
        ),
      ),
    );
  }
}
