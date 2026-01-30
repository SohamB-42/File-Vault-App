# The Vault

**The Vault** is a Flutter-based personal vault application for organizing and managing your discoveries, files, and links in a beautiful, intuitive interface.

## Features

### 🗂️ Folder Organization
- Create custom folders to organize your discoveries by project, topic, or any category you choose
- Each folder displays item counts and category preview
- Tap on folders to view all contained discoveries organized by category

### 📂 Category System
- Automatic categorization into **Papers**, **Links**, **Code**, and **Data**
- Visual color-coding for easy identification
- Grouped views within each folder

### ✨ Discovery Management
- **Add discoveries** from the home screen or directly within a folder
- **File attachments**: Link local files with file picker support
- **URL links**: Save important web resources
- **Rich metadata**: Add titles, descriptions, tags, and dates
- **Edit discoveries**: Update folder assignments, categories, and all metadata
- **Quick actions**: Long-press to delete discoveries

### 🔍 Search & Recent Items
- Full-text search across titles, descriptions, folders, and tags
- Recent discoveries view on the home screen
- Instant filtering and results

### 🎨 Premium UI/UX
- Dark gradient theme with glassmorphism effects
- Smooth animations and transitions
- Intuitive navigation with floating action buttons
- Responsive design

### ⚙️ Settings & Data Management
- Reset vault data
- Restore user guide
- Manage folders and categories

## How to Use

### Creating Your First Discovery
1. Tap the **+** button on the home screen
2. Fill in the discovery details:
   - **Title**: Name of your discovery
   - **Type**: Choose File or Link
   - **Folder**: Select destination folder
   - **Category**: Choose from Papers, Links, Code, or Data
   - **Path/URL**: Attach a file or enter a URL
   - **Description**: Add notes about this discovery
   - **Tags**: Add comma-separated tags for easier search
3. Tap **SAVE DISCOVERY**

### Working with Folders
1. Create folders from the home screen using the folder icon
2. Tap on any folder to view its contents
3. Inside a folder, use the **+** button to add discoveries directly to that folder
4. Discoveries are automatically organized by category within the folder

### Editing & Deleting
- **Edit**: Tap on any discovery to view details, then tap the edit icon
- **Delete**: Long-press on any discovery and confirm deletion

### Searching
- Use the search bar on the home screen
- Search works across titles, descriptions, folders, and tags
- Clear search to return to the main view

## Project Structure

```
lib/
├── main.dart                    # App entry point
├── app.dart                     # App configuration and routing
├── data/
│   ├── vault_repository.dart    # Data management and persistence
│   └── repository_provider.dart # Global repository instance
├── models/
│   └── vault_item.dart          # Discovery data model
├── screens/
│   ├── home_screen.dart         # Main dashboard
│   ├── category_screen.dart     # Folder contents view
│   ├── add_item_screen.dart     # Add/edit discovery form
│   ├── item_detail_screen.dart  # Discovery details
│   ├── category_manager_screen.dart # Folder management
│   └── settings_screen.dart     # App settings
├── widgets/
│   └── glass_container.dart     # Glassmorphism widget
└── theme/
    └── app_theme.dart           # App theme configuration
```

## Technical Details

- **Framework**: Flutter (Dart)
- **Storage**: JSON file-based persistence using path_provider
- **File handling**: file_picker for local file selection
- **URL handling**: url_launcher for opening links
- **File opening**: open_filex for viewing attached files

## Getting Started

### Prerequisites
- Flutter SDK 3.0.0 or higher
- Dart SDK

### Installation
1. Clone this repository
2. Run `flutter pub get` to install dependencies
3. Run `flutter run` to launch the app

### How to Install on Android
1. **Build the APK**:
   ```bash
   flutter build apk --release
   ```
   The APK will be generated at: `build/app/outputs/flutter-apk/app-release.apk`

2. **Transfer the APK to your Android device**:
   - Connect your device via USB and copy the APK file, or
   - Upload to cloud storage (Google Drive, Dropbox) and download on your device, or
   - Send via email or messaging app

3. **Install the APK**:
   - Open the APK file on your Android device
   - If prompted, enable **"Install from Unknown Sources"** in your device settings
   - Tap **Install** and wait for the installation to complete
   - Tap **Open** to launch The Vault

4. **Security Note**: Remember to disable "Install from Unknown Sources" after installation for security

### Dependencies
- `uuid`: Unique ID generation
- `path_provider`: Local storage access
- `file_picker`: File selection
- `url_launcher`: URL handling
- `open_filex`: File viewing

## License

This project is open source and available for personal use.
