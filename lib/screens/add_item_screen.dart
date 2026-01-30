import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:uuid/uuid.dart';

import '../data/repository_provider.dart';
import '../models/vault_item.dart';

class AddItemScreen extends StatefulWidget {
  final VaultItem? existingItem;
  final String? preselectedFolder;

  const AddItemScreen({
    this.existingItem,
    this.preselectedFolder,
    super.key,
  });

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _pathOrUrlController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _tagsController = TextEditingController();

  ItemType _selectedType = ItemType.file;
  String _selectedCategory = 'Papers';
  String _selectedFolder = 'General';

  bool get _isEditing => widget.existingItem != null;

  @override
  void initState() {
    super.initState();
    // Ensure we have valid categories and folders
    final categories = vaultRepository.getCategories();
    if (categories.isNotEmpty) {
        _selectedCategory = categories.first;
    }

    final folders = vaultRepository.getFolders();
    if (folders.isNotEmpty) {
      _selectedFolder = folders.first;
    }

    // If preselected folder is provided, use it
    if (widget.preselectedFolder != null) {
      _selectedFolder = widget.preselectedFolder!;
    }

    if (_isEditing) {
      final item = widget.existingItem!;
      _titleController.text = item.title;
      _pathOrUrlController.text = item.pathOrUrl;
      _descriptionController.text = item.description;
      _tagsController.text = item.tags.join(', ');
      _selectedType = item.type;
      
      if (categories.contains(item.category)) {
        _selectedCategory = item.category;
      }
      
      // Load folder
      if (folders.contains(item.folder)) {
        _selectedFolder = item.folder;
      }
    }
  }

  void _saveItem() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final List<String> tags = _tagsController.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final VaultItem itemToSave = VaultItem(
      id: _isEditing ? widget.existingItem!.id : const Uuid().v4(),
      folder: _selectedFolder, // Assign Folder
      title: _titleController.text.trim(),
      type: _selectedType,
      category: _selectedCategory,
      pathOrUrl: _pathOrUrlController.text.trim(),
      description: _descriptionController.text.trim(),
      tags: tags,
      createdAt: _isEditing ? widget.existingItem!.createdAt : DateTime.now(),
    );

    if (_isEditing) {
      await vaultRepository.updateItem(itemToSave);
    } else {
      await vaultRepository.addItem(itemToSave);
    }

    if (mounted) {
      Navigator.pop(context, true); // return success
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _pathOrUrlController.dispose();
    _descriptionController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'EDIT DISCOVERY' : 'RECORD NEW DISCOVERY'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                _buildTitleField(),
                const SizedBox(height: 16),
                _buildTypeSelector(),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: _buildFolderSelector()),
                    const SizedBox(width: 16),
                    Expanded(child: _buildCategorySelector()),
                  ],
                ),
                const SizedBox(height: 16),
                _buildPathOrUrlField(),
                const SizedBox(height: 16),
                _buildDescriptionField(),
                const SizedBox(height: 16),
                _buildTagsField(),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: _saveItem,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Text(
                    _isEditing ? 'UPDATE DISCOVERY' : 'SAVE DISCOVERY',
                    style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTitleField() {
    return TextFormField(
      controller: _titleController,
      decoration: const InputDecoration(labelText: 'Title', prefixIcon: Icon(Icons.title)),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Title is required for this discovery';
        }
        return null;
      },
    );
  }

  Widget _buildTypeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('ITEM TYPE', style: TextStyle(color: Colors.white60, fontSize: 12)),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: RadioListTile<ItemType>(
                title: const Text('File'),
                value: ItemType.file,
                groupValue: _selectedType,
                contentPadding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                onChanged: (value) {
                  setState(() {
                    _selectedType = value!;
                  });
                },
              ),
            ),
            Expanded(
              child: RadioListTile<ItemType>(
                title: const Text('Link'),
                value: ItemType.link,
                groupValue: _selectedType,
                contentPadding: EdgeInsets.zero,
                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                onChanged: (value) {
                  setState(() {
                    _selectedType = value!;
                  });
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCategorySelector() {
    final categories = vaultRepository.getCategories();
    
    List<String> displayCategories = [...categories];
    if (!displayCategories.contains(_selectedCategory) && _selectedCategory.isNotEmpty) {
        displayCategories.add(_selectedCategory);
    }
    
    if (displayCategories.isEmpty) return const SizedBox.shrink();

    return DropdownButtonFormField<String>(
      value: _selectedCategory,
      decoration: const InputDecoration(labelText: 'Category', prefixIcon: Icon(Icons.category_outlined)),
      borderRadius: BorderRadius.circular(16),
      dropdownColor: Theme.of(context).cardColor,
      items: displayCategories.map((category) {
        return DropdownMenuItem(
          value: category,
          child: Text(category.toUpperCase(), style: const TextStyle(fontSize: 13)),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          _selectedCategory = value!;
        });
      },
    );
  }

  Widget _buildFolderSelector() {
    final folders = vaultRepository.getFolders();
    
    List<String> displayFolders = [...folders];
    if (!displayFolders.contains(_selectedFolder) && _selectedFolder.isNotEmpty) {
        displayFolders.add(_selectedFolder);
    }

    if (displayFolders.isEmpty) {
       // Should minimally have 'General'
       displayFolders = ['General'];
    }

    return DropdownButtonFormField<String>(
      value: _selectedFolder,
      decoration: const InputDecoration(labelText: 'Folder', prefixIcon: Icon(Icons.folder_open)),
      borderRadius: BorderRadius.circular(16),
       dropdownColor: Theme.of(context).cardColor,
      items: displayFolders.map((folder) {
        return DropdownMenuItem(
          value: folder,
          child: Text(folder, style: const TextStyle(fontSize: 13, overflow: TextOverflow.ellipsis)),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          _selectedFolder = value!;
        });
      },
    );
  }

  Widget _buildPathOrUrlField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          alignment: Alignment.centerRight,
          children: [
            TextFormField(
              controller: _pathOrUrlController,
              decoration: InputDecoration(
                labelText: _selectedType == ItemType.file ? 'File Path' : 'URL',
                prefixIcon: Icon(_selectedType == ItemType.file ? Icons.attach_file : Icons.link),
                contentPadding: _selectedType == ItemType.file
                    ? const EdgeInsets.only(right: 48, left: 12) // Space for icon
                    : null,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return _selectedType == ItemType.file
                      ? 'File path is required'
                      : 'URL is required';
                }
                return null;
              },
            ),
            if (_selectedType == ItemType.file)
              Positioned(
                 right: 4,
                child: IconButton(
                  icon: const Icon(Icons.folder_open),
                  onPressed: () async {
                    final result = await FilePicker.platform.pickFiles();
                    if (result != null) {
                      setState(() {
                        _pathOrUrlController.text = result.files.single.path!;
                      });
                    }
                  },
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildDescriptionField() {
    return TextFormField(
      controller: _descriptionController,
      decoration: const InputDecoration(labelText: 'Description', prefixIcon: Icon(Icons.description_outlined)),
      maxLines: 3,
    );
  }

  Widget _buildTagsField() {
    return TextFormField(
      controller: _tagsController,
      decoration: const InputDecoration(
        labelText: 'Tags',
        prefixIcon: Icon(Icons.tag),
        hintText: 'comma, separated, tags',
      ),
    );
  }
}
