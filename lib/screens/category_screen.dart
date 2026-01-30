import 'package:flutter/material.dart';
import '../data/repository_provider.dart';
import '../models/vault_item.dart';
import '../widgets/glass_container.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  Future<void> _confirmDelete(VaultItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2E),
        title: const Text('Delete Discovery?', style: TextStyle(color: Colors.white)),
        content: Text('Are you sure you want to delete "${item.title}"?', style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('DELETE'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await vaultRepository.deleteItem(item.id);
      setState(() {});
    }
  }

  Map<String, List<VaultItem>> _groupByCategory(List<VaultItem> items) {
    // Defined categories order
    final categories = ['Papers', 'Links', 'Code', 'Data'];
    final Map<String, List<VaultItem>> grouped = {};

    for (var cat in categories) {
      grouped[cat] = [];
    }

    // Add items to respective categories
    for (var item in items) {
      // If item category is not in standard list, add it dynamically or put in 'Other'? 
      // For now assume standard.
      if (!grouped.containsKey(item.category)) {
        grouped[item.category] = [];
      }
      grouped[item.category]!.add(item);
    }
    
    // Sort each list by date descending (recent first)
    for (var key in grouped.keys) {
      grouped[key]!.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }

    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    final String folderName = ModalRoute.of(context)!.settings.arguments as String;
    final List<VaultItem> allItems = vaultRepository.getItemsByFolder(folderName);
    final groupedItems = _groupByCategory(allItems);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(
          folderName.toUpperCase(),
          style: const TextStyle(letterSpacing: 1.5),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.pushNamed(
            context,
            '/add',
            arguments: {'folder': folderName},
          );
          if (result == true) {
            setState(() {});
          }
        },
        child: const Icon(Icons.add),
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
          child: allItems.isEmpty
              ? _buildEmptyState()
              : ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    ...groupedItems.entries.map((entry) {
                      if (entry.value.isEmpty) return const SizedBox.shrink();
                      return _buildCategorySection(entry.key, entry.value);
                    }),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: GlassContainer(
        padding: const EdgeInsets.all(24),
        opacity: 0.05,
        margin: const EdgeInsets.symmetric(horizontal: 32),
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.folder_open, size: 48, color: Colors.white24),
            SizedBox(height: 16),
            Text(
              'No discoveries in this folder yet.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white54),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategorySection(String category, List<VaultItem> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              Icon(_iconForCategory(category), size: 18, color: _colorForCategory(category)),
              const SizedBox(width: 8),
              Text(
                category.toUpperCase(),
                style: TextStyle(
                  color: _colorForCategory(category),
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                  fontSize: 13
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: _colorForCategory(category).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8)
                ),
                child: Text(items.length.toString(), style: TextStyle(fontSize: 10, color: _colorForCategory(category))),
              ),
              const Expanded(child: Divider(indent: 12, color: Colors.white10)),
            ],
          ),
        ),
        ...items.map((item) => _ItemCard(
              item: item,
              onTap: () async {
                 await Navigator.pushNamed(context, '/item', arguments: item);
                 setState(() {});
              },
              onLongPress: () => _confirmDelete(item),
            )),
        const SizedBox(height: 16),
      ],
    );
  }
  
   IconData _iconForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'papers': return Icons.article_outlined;
      case 'links': return Icons.link;
      case 'code': return Icons.code;
      case 'data': return Icons.storage;
      default: return Icons.folder;
    }
  }

  Color _colorForCategory(String category) {
     switch (category.toLowerCase()) {
      case 'papers': return const Color(0xFF6C63FF); // Violet
      case 'links': return const Color(0xFF00D4FF);  // Cyan
      case 'code': return const Color(0xFF00E676);   // Green
      case 'data': return const Color(0xFFFFC107);   // Amber
      default: return Colors.grey;
    }
  }

}

class _ItemCard extends StatelessWidget {
  final VaultItem item;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _ItemCard({
    required this.item,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(16),
        child: GlassContainer(
           borderRadius: 16,
           opacity: 0.05,
           padding: const EdgeInsets.all(16),
           child: Row(
             crossAxisAlignment: CrossAxisAlignment.start,
             children: [
               Icon(
                 item.type == ItemType.file ? Icons.description : Icons.link,
                 color: const Color(0xFFB0B6C3),
                 size: 20,
               ),
               const SizedBox(width: 16),
               Expanded(
                 child: Column(
                   crossAxisAlignment: CrossAxisAlignment.start,
                   children: [
                     Text(
                       item.title,
                       style: const TextStyle(
                         color: Colors.white,
                         fontWeight: FontWeight.w500,
                         fontSize: 15,
                         height: 1.2,
                       ),
                     ),
                     const SizedBox(height: 6),
                     if (item.tags.isNotEmpty)
                      Row(
                        children: [
                          Icon(Icons.tag, size: 12, color: Colors.white.withOpacity(0.3)),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              item.tags.join(', '),
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.4),
                                fontSize: 12,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                     
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            "${item.createdAt.day}/${item.createdAt.month}/${item.createdAt.year}",
                             style: TextStyle(
                                color: Colors.white.withOpacity(0.2),
                                fontSize: 10,
                              ),
                          ),
                        )
                   ],
                 ),
               )
             ],
           ),
        ),
      ),
    );
  }
}
