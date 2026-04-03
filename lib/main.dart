import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:the_game_award/providers/auth_provider.dart';
import 'package:the_game_award/screens/admin/admin_dashboard_screen.dart';
import 'package:the_game_award/screens/admin/categories/categories_list_screen.dart';
import 'package:the_game_award/screens/admin/categories/category_form_screen.dart';
import 'package:the_game_award/screens/admin/categories/category_games_screen.dart';
import 'package:the_game_award/screens/admin/games/game_form_screen.dart';
import 'package:the_game_award/screens/admin/games/games_list_screen.dart';
import 'package:the_game_award/screens/auth/login_screen.dart';
import 'package:the_game_award/screens/shared/filter_screen.dart';
import 'package:the_game_award/screens/user/category_detail_screen.dart';
import 'package:the_game_award/screens/user/user_dashboard_screen.dart';
import 'package:the_game_award/screens/user/games_list_screen.dart' as user;
import 'package:the_game_award/screens/user/categories_list_screen.dart'
    as user;
import 'package:the_game_award/services/data_seeder.dart';
import 'package:the_game_award/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Web não é suportado devido a limitações do sqflite
  if (kIsWeb) {
    runApp(const WebNotSupportedApp());
    return;
  }

  // Inicializa sqflite para mobile ou desktop
  if (Platform.isAndroid || Platform.isIOS) {
    // Para Android/iOS, usa sqflite nativo (não precisa inicializar)
    // O databaseFactory padrão já está configurado
  } else { // Para desktop (Linux/Windows/macOS), usa FFI
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  final seeder = DataSeeder();
  await seeder.seedDatabase();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => AuthProvider())],
      child: MaterialApp.router(
        title: 'The Game Awards',
        debugShowCheckedModeBanner: false,
        theme: lightTheme,
        darkTheme: darkTheme,
        themeMode: ThemeMode.system,
        routerConfig: _router,
      ),
    );
  }
}

final _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      name: 'login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/admin-dashboard',
      name: 'admin-dashboard',
      builder: (context, state) => const AdminDashboardScreen(),
    ),
    GoRoute(
      path: '/user-dashboard',
      name: 'user-dashboard',
      builder: (context, state) => const UserDashboardScreen(),
    ),
    GoRoute(
      path: '/admin-games',
      name: 'admin-games',
      builder: (context, state) => const GamesListScreen(),
    ),
    GoRoute(
      path: '/admin-games/form',
      name: 'admin-games-create',
      builder: (context, state) => const GameFormScreen(),
    ),
    GoRoute(
      path: '/admin-games/form/:id',
      name: 'admin-games-edit',
      builder: (context, state) =>
          GameFormScreen(gameId: state.pathParameters['id']),
    ),
    GoRoute(
      path: '/admin-categories',
      name: 'admin-categories',
      builder: (context, state) => const CategoriesListScreen(),
    ),
    GoRoute(
      path: '/admin-categories/form',
      name: 'admin-categories-create',
      builder: (context, state) => const CategoryFormScreen(),
    ),
    GoRoute(
      path: '/admin-categories/form/:id',
      name: 'admin-categories-edit',
      builder: (context, state) =>
          CategoryFormScreen(categoryId: state.pathParameters['id']),
    ),
    GoRoute(
      path: '/admin-categories/:id/games',
      name: 'admin-category-games',
      builder: (context, state) =>
          CategoryGamesScreen(categoryId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/category/:id',
      name: 'category-detail',
      builder: (context, state) =>
          CategoryDetailScreen(categoryId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/search',
      name: 'search',
      builder: (context, state) => const SearchScreen(),
    ),
    GoRoute(
      path: '/user-games',
      name: 'user-games',
      builder: (context, state) => const user.GamesListScreen(),
    ),
    GoRoute(
      path: '/user-categories',
      name: 'user-categories',
      builder: (context, state) => const user.CategoriesListScreen(),
    ),
    GoRoute(
      path: '/user-categories/:id',
      name: 'user-category-detail',
      builder: (context, state) =>
          CategoryDetailScreen(categoryId: state.pathParameters['id']!),
    ),
  ],
);

// Tela para web não suportado
class WebNotSupportedApp extends StatelessWidget {
  const WebNotSupportedApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: darkTheme,
      home: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFF0F1419),
                const Color(0xFF1A237E).withOpacity(0.5),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.web_asset_off,
                    size: 100,
                    color: Colors.white70,
                  ),
                  const SizedBox(height: 32),
                  const Text(
                    'The Game Awards',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Versão Web Não Disponível',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 20,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Este aplicativo está disponível para:',
                    style: TextStyle(color: Colors.white60, fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    alignment: WrapAlignment.center,
                    children: [
                      _buildPlatformChip(Icons.android, 'Android'),
                      _buildPlatformChip(Icons.apple, 'iOS'),
                      _buildPlatformChip(Icons.desktop_mac, 'Linux'),
                    ],
                  ),
                  const SizedBox(height: 32),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.orange.withOpacity(0.3)),
                    ),
                    child: const Text(
                      '💡 Baixe o APK para Android ou execute no desktop',
                      style: TextStyle(color: Colors.orange, fontSize: 14),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlatformChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF8B5CF6).withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF8B5CF6).withOpacity(0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
