import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import '../models/vault_item.dart';

class VaultRepository {
  final List<VaultItem> _items = [];
  final List<String> _categories = ['Papers', 'Links', 'Code', 'Data'];

  List<String> _folders = ['General'];

  VaultRepository();

  void _seedUserGuide() {
    // Check if we need to seed
    bool hasGuide = _items.any((i) => i.title == 'Ship Log: User Manual');
    if (!hasGuide) {
      if (!_folders.contains('General')) {
        _folders.add('General');
      }
      
      _items.add(VaultItem(
        id: 'user-guide-001',
        title: 'Ship Log: User Manual',
        folder: 'General',
        type: ItemType.file, // Abstractly a file
        category: 'Papers',
        pathOrUrl: 'internal://guide',
        description: 'Welcome to your Honours Vault.\n\n'
            '• FOLDERS: Organize your research into major projects.\n'
            '• SECTIONS: Automatic grouping of Papers, Links, Code, and Data.\n'
            '• SEARCH: Instantly find any discovery across the entire log.\n'
            '• SETTINGS: Manage your data and app preferences.\n\n'
            'Good luck on your voyage, Captain.',
        tags: ['guide', 'help', 'onboarding'],
        createdAt: DateTime.now(),
      ));
    }
  }

  List<VaultItem> getAllItems() {
    return List.unmodifiable(_items);
  }

  List<String> getCategories() {
    return List.unmodifiable(_categories);
  }

  List<String> getFolders() {
    return List.unmodifiable(_folders);
  }

  Future<void> init() async {
    await _loadFromDisk();
    _seedUserGuide(); // Seed after load
    await _saveToDisk();
  }

  Future<void> _saveToDisk() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/vault_data.json');
      final data = {
        'folders': _folders,
        'categories': _categories,
        'items': _items.map((e) => e.toJson()).toList(),
      };
      await file.writeAsString(jsonEncode(data));
    } catch (e) {
      debugPrint('Error saving vault: $e');
    }
  }

  Future<void> _loadFromDisk() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/vault_data.json');
      if (await file.exists()) {
        final content = await file.readAsString();
        final data = jsonDecode(content) as Map<String, dynamic>;
        
        // Load folders
        if (data['folders'] != null) {
          _folders = List<String>.from(data['folders']);
        }

        // Load categories (optional if dynamic)
        if (data['categories'] != null) {
           // We keep default categories fixed for now or load custom ones?
           // Plan said dynamic categories, so let's load them too if we implement that.
           // For now just stick to folders.
        }

        // Load items
        if (data['items'] != null) {
          _items.clear();
          final List<dynamic> jsonItems = data['items'];
          for (var itemJson in jsonItems) {
             _items.add(VaultItem.fromJson(itemJson));
          }
        }
      }
    } catch (e) {
       debugPrint('Error loading vault: $e');
    }
  }

  Future<void> addFolder(String folder) async {
    if (!_folders.contains(folder)) {
      _folders.add(folder);
      await _saveToDisk();
    }
  }

  Future<void> removeFolder(String folder) async {
    _folders.remove(folder);
    await _saveToDisk();
  }

  Future<void> addCategory(String category) async {
    if (!_categories.contains(category)) {
      _categories.add(category);
      await _saveToDisk(); // Hypothetically if saving categories too
    }
  }

  Future<void> removeCategory(String category) async {
    _categories.remove(category);
    // await _saveToDisk();
  }

  Future<void> addItem(VaultItem item) async {
    _items.add(item);
    await _saveToDisk();
  }

  Future<void> updateItem(VaultItem item) async {
    final index = _items.indexWhere((i) => i.id == item.id);
    if (index != -1) {
      _items[index] = item;
      await _saveToDisk();
    }
  }

  Future<void> deleteItem(String id) async {
    _items.removeWhere((item) => item.id == id);
    await _saveToDisk();
  }

  Future<void> restoreUserGuide() async {
    _seedUserGuide();
    await _saveToDisk();
  }

  Future<void> resetData() async {
    _items.clear();
    _folders.clear();
    _folders.add('General');
    _seedUserGuide();
    await _saveToDisk();
  }

  List<VaultItem> getRecentItems({int limit = 5}) {
    final sorted = [..._items]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted.take(limit).toList();
  }

  List<VaultItem> getItemsByCategory(String category) {
    return _items.where((item) => item.category == category).toList();
  }

  List<VaultItem> getItemsByFolder(String folder) {
    return _items.where((item) => item.folder == folder).toList();
  }

  List<VaultItem> search(String query) {
    final q = query.toLowerCase();
    return _items.where((item) {
      return item.title.toLowerCase().contains(q) ||
          item.description.toLowerCase().contains(q) ||
          item.folder.toLowerCase().contains(q) ||
          item.tags.any((tag) => tag.toLowerCase().contains(q));
    }).toList();
  }

  bool get isEmpty => _items.isEmpty;
}
