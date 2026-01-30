import 'package:flutter/material.dart';
import '../data/repository_provider.dart';
import '../widgets/glass_container.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Future<void> _resetApp() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2E), // Surface color
        title: const Text('Reset All Data?', style: TextStyle(color: Colors.redAccent)),
        content: const Text(
          'This will delete ALL folders and items. This action cannot be undone.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
            child: const Text('RESET EVERYTHING'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await vaultRepository.resetData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('App data has been reset.')),
        );
      }
    }
  }

  Future<void> _restoreGuide() async {
    await vaultRepository.restoreUserGuide();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User Guide restored to General folder.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('SETTINGS'),
        backgroundColor: Colors.transparent,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0F0F1E),
              Color(0xFF1A1A2E),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionHeader('GENERAL'),
                _buildSettingItem(
                  icon: Icons.restore_page_outlined,
                  title: 'Restore User Guide',
                  subtitle: 'Re-adds the manual to the General folder',
                  onTap: _restoreGuide,
                ),
                
                const SizedBox(height: 32),
                
                 _buildSectionHeader('DATA MANAGEMENT'),
                _buildSettingItem(
                  icon: Icons.delete_forever_outlined,
                  title: 'Reset App Data',
                  subtitle: 'Clear all folders and items',
                  isDestructive: true,
                  onTap: _resetApp,
                ),

                const Spacer(),
                
                Center(
                  child: Column(
                    children: [
                      Text(
                        'HONOURS VAULT',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.5),
                          fontSize: 12, 
                          letterSpacing: 2.0
                        ),
                      ),
                      const SizedBox(height: 4),
                       Text(
                        'v1.1.0 • Cosmic Glass Edition',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.3),
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, left: 4),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white54,
          fontSize: 12, 
          letterSpacing: 1.5,
          fontWeight: FontWeight.w600
        ),
      ),
    );
  }

  Widget _buildSettingItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GlassContainer(
        borderRadius: 16,
        opacity: 0.05,
        child: ListTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isDestructive 
                  ? Colors.redAccent.withOpacity(0.1) 
                  : Theme.of(context).primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon, 
              color: isDestructive ? Colors.redAccent : Theme.of(context).primaryColor,
              size: 20,
            ),
          ),
          title: Text(
            title,
            style: TextStyle(
              color: isDestructive ? Colors.redAccent : Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
          subtitle: Text(
            subtitle, 
            style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13),
          ),
          onTap: onTap,
          trailing: Icon(Icons.chevron_right, color: Colors.white.withOpacity(0.2), size: 18),
        ),
      ),
    );
  }
}
