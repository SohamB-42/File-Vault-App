import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/vault_item.dart';

class ItemDetailScreen extends StatefulWidget {
  const ItemDetailScreen({super.key});

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  Future<void> _openItem(BuildContext context, VaultItem item) async {
    try {
      if (item.type == ItemType.file) {
        final result = await OpenFilex.open(item.pathOrUrl);
        if (result.type != ResultType.done) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Could not open file: ${result.message}')),
            );
          }
        }
      } else {
        final Uri url = Uri.parse(item.pathOrUrl);
        if (await canLaunchUrl(url)) {
          await launchUrl(url);
        } else {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Could not launch URL')),
            );
          }
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final VaultItem item =
        ModalRoute.of(context)!.settings.arguments as VaultItem;

    return Scaffold(
      appBar: AppBar(
        title: const Text('LOG ENTRY'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              final result = await Navigator.pushNamed(
                context,
                '/add',
                arguments: item,
              );
              if (result == true && mounted) {
                setState(() {});
              }
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.title,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),

              _buildInfoRow('TYPE', item.type.name.toUpperCase()),
              _buildInfoRow('FOLDER', item.folder.toUpperCase()),
              _buildInfoRow('SECTION', item.category.toUpperCase()),
              _buildInfoRow('YEAR', item.createdAt.year.toString()),
              _buildInfoRow('PATH', item.pathOrUrl, isPath: true),

              const SizedBox(height: 24),

              const Text(
                'LOG NOTES',
                style: TextStyle(letterSpacing: 1.6, color: Colors.white70),
              ),
              const SizedBox(height: 8),
              Text(item.description),

              const Spacer(),

              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _openItem(context, item),
                      child: const Text('VIEW ENTRY'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isPath = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white70,
                letterSpacing: 1.2,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: isPath ? const TextStyle(fontFamily: 'Courier', fontSize: 12) : null,
            ),
          ),
        ],
      ),
    );
  }
} // end of class

