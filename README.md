# hypermac

A small macOS app for coloring folders from Finder.

Right-click any folder → **Quick Actions → Folder Color**, and pick one of 12 colors (or Reset). Works for regular folders and folders in iCloud Drive, and for several selected folders at once.

## How it works

- **`FolderColors/FolderIconMaker.swift`**: the engine. It takes the standard macOS folder icon, keeps its shading, paints it in the chosen color, and saves it onto the folder with `NSWorkspace.setIcon`. The picture is stored inside the folder, so the color stays even if the app is deleted.
- **`FolderColorsAction/`**: the Quick Action (an Action Extension). It receives the selected folders from Finder and shows the color grid.
- **`FolderColors/ContentView.swift`**: the app window, which previews the colors and links to the extension settings.

## Setup

1. Open `FolderColors.xcodeproj` in Xcode and press ⌘R.
2. If Folder Color doesn't appear under Quick Actions, enable it in **System Settings → General → Login Items & Extensions → Finder**, or in Finder via **Quick Actions → Customize…**

Requires macOS 15.2 or later.
