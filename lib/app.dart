import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'screens/home_screen.dart';
import 'screens/category_screen.dart';
import 'screens/item_detail_screen.dart';
import 'screens/add_item_screen.dart';
import 'screens/category_manager_screen.dart';
import 'screens/settings_screen.dart';
import 'models/vault_item.dart';

class HonoursVaultApp extends StatelessWidget {
  const HonoursVaultApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'The Vault',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/category': (context) => const CategoryScreen(),
        '/categories': (context) => const CategoryManagerScreen(),
        '/settings': (context) => const SettingsScreen(),
        '/item': (context) => const ItemDetailScreen(),
        '/add': (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          VaultItem? existingItem;
          String? preselectedFolder;
          
          if (args is VaultItem) {
            existingItem = args;
          } else if (args is Map<String, dynamic>) {
            existingItem = args['item'] as VaultItem?;
            preselectedFolder = args['folder'] as String?;
          }
          
          return AddItemScreen(
            existingItem: existingItem,
            preselectedFolder: preselectedFolder,
          );
        },

      },
    );
  }
}
