import 'package:flutter/material.dart';
import '../data/repository_provider.dart';
import '../models/vault_item.dart';
import '../widgets/glass_container.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openFolder(String folder) {
    Navigator.pushNamed(
      context,
      '/category', // We'll update this route to handle folders
      arguments: folder,
    );
  }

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true, // For gradient to go under app bar
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('THE VAULT'),
            Text(
              'SHIP LOG',
              style: TextStyle(
                fontSize: 12,
                color: Colors.white70,
                letterSpacing: 2.5,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
               Navigator.pushNamed(context, '/settings');
            },
          )
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.pushNamed(context, '/add');
          if (result == true) {
            setState(() {});
          }
        },
        child: const Icon(Icons.add),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0F0F1E), // Deep dark
              Color(0xFF1A1A2E), // Slightly lighter
              Color(0xFF0F0F1E),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSearchBar(),
                const SizedBox(height: 32),
                if (_searchQuery.isEmpty) ...[
                  _buildFoldersSection(),
                  const SizedBox(height: 32),
                  _buildRecentSection(),
                  const SizedBox(height: 80),
                ] else ...[
                  _buildSearchResults(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- SEARCH BAR ---
  Widget _buildSearchBar() {
    return GlassContainer(
      borderRadius: 20,
      opacity: 0.05,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: TextField(
        controller: _searchController,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: 'Search the ship log...',
          hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
          prefixIcon: Icon(Icons.search, color: Theme.of(context).primaryColor),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, color: Colors.white54),
                  onPressed: () {
                    _searchController.clear();
                    FocusScope.of(context).unfocus();
                  },
                )
              : null,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          filled: false,
        ),
      ),
    );
  }

  // --- FOLDERS SECTION ---
  Widget _buildFoldersSection() {
    final folders = vaultRepository.getFolders();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'FOLDERS',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontSize: 14, 
                letterSpacing: 1.5,
                color: Colors.white60
              ),
            ),
            IconButton(
              onPressed: () async {
                 await Navigator.pushNamed(context, '/categories'); // Will rename route to /folders later if needed, keeps it simple
                 setState((){});
              },
              icon: const Icon(Icons.create_new_folder_outlined, size: 20, color: Colors.white54),
              tooltip: 'Manage Folders',
            )
          ],
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.5,
          ),
          physics: const NeverScrollableScrollPhysics(),
          itemCount: folders.length,
          itemBuilder: (context, index) {
              final folder = folders[index];
              return _FolderCard(
                  title: folder, 
                  onTap: () => _openFolder(folder),
              );
          },
        ),
      ],
    );
  }

  // --- RECENT DISCOVERIES ---
  Widget _buildRecentSection() {
    final List<VaultItem> recentItems = vaultRepository.getRecentItems(limit: 10);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'RECENT DISCOVERIES',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontSize: 14, 
            letterSpacing: 1.5,
            color: Colors.white60
          ),
        ),
        const SizedBox(height: 16),
        if (recentItems.isEmpty)
          const GlassContainer(
            padding: EdgeInsets.all(24),
            child: Row(
              children: [
                Icon(Icons.stars, color: Colors.amberAccent, size: 30),
                SizedBox(width: 16),
                Expanded(child: Text("Register your first discovery to populate the log.", style: TextStyle(color: Colors.white70))),
              ],
            ),
          )
        else
          ...recentItems.map((item) => _RecentItemCard(
                item: item, 
                onLongPress: () => _confirmDelete(item),
              )),
      ],
    );
  }

  Widget _buildSearchResults() {
    final results = vaultRepository.search(_searchQuery);

    if (results.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.only(top: 40),
          child: Text(
            'No matches found.',
            style: TextStyle(color: Colors.white.withOpacity(0.5)),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'SEARCH RESULTS (${results.length})',
           style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontSize: 14, 
            letterSpacing: 1.5,
            color: Colors.white60
          ),
        ),
        const SizedBox(height: 16),
        ...results.map((item) => _RecentItemCard(
              item: item,
              onLongPress: () => _confirmDelete(item),
            )),
      ],
    );
  }
}

// ================= FOLDER CARD =================
class _FolderCard extends StatelessWidget {
  final String title;
  final VoidCallback onTap;

  const _FolderCard({required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    // Calculate stats
    final items = vaultRepository.getItemsByFolder(title);
    final count = items.length;
    final categories = items.map((e) => e.category).toSet().toList();
    
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: GlassContainer(
        borderRadius: 16,
        blur: 15,
        opacity: 0.08,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.folder_open_rounded, 
                  color: Theme.of(context).primaryColor,
                  size: 28,
                ),
                if (count > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '$count',
                      style: const TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
              ],
            ),
            
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  count == 0 
                      ? 'Empty' 
                      : '${categories.take(2).join(", ")}${categories.length > 2 ? "..." : ""}',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white.withOpacity(0.5),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ================= RECENT ITEM CARD =================
class _RecentItemCard extends StatelessWidget {
  final VaultItem item;
  final VoidCallback? onLongPress;

  const _RecentItemCard({required this.item, this.onLongPress});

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
      case 'papers': return const Color(0xFF6C63FF);
      case 'links': return const Color(0xFF00D4FF);
      case 'code': return const Color(0xFF00E676);
      case 'data': return const Color(0xFFFFC107);
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
            Navigator.pushNamed(
              context,
              '/item',
              arguments: item,
            );
        },
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(16),
        child: GlassContainer(
          borderRadius: 16,
          opacity: 0.05,
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _colorForCategory(item.category).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _iconForCategory(item.category),
                  color: _colorForCategory(item.category),
                  size: 22,
                ),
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
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${item.folder} • ${item.category}',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.5),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.white.withOpacity(0.2)),
            ],
          ),
        ),
      ),
    );
  }
}
