//
//  ActionViewController.swift
//  FolderColorsAction
//
//  The Quick Action: right-click → Quick Actions → Folder Color.
//  Works for every folder, including ones in iCloud Drive.
//

import Cocoa
import SwiftUI
import UniformTypeIdentifiers

class ActionViewController: NSViewController {

    /// The folders you right-clicked, once Finder has handed them to us.
    private var folders: [URL] = []

    override func loadView() {
        // Show our SwiftUI color picker as this pop-up's content.
        let picker = ColorPickerView(
            choose: { [weak self] color in self?.choose(color) },
            cancel: { [weak self] in self?.cancel() }
        )
        view = NSHostingView(rootView: picker)
        preferredContentSize = view.fittingSize

        loadFolders()
    }

    // MARK: - Getting the folders from Finder

    private func loadFolders() {
        // Finder wraps what you selected in "items", each with "attachments".
        let items = extensionContext?.inputItems as? [NSExtensionItem] ?? []
        let attachments = items.flatMap { $0.attachments ?? [] }

        // Finder labels each attachment as "a folder" (public.folder).
        for attachment in attachments where attachment.hasItemConformingToTypeIdentifier(UTType.folder.identifier) {
            // Unwrap the attachment into the folder's location. This happens in the background.
            attachment.loadItem(forTypeIdentifier: UTType.folder.identifier) { item, _ in
                guard let url = item as? URL else { return }

                // Go back to the main thread before changing our list.
                DispatchQueue.main.async {
                    self.folders.append(url)
                }
            }
        }
    }

    // MARK: - Buttons

    /// Colors every folder, or resets them when `color` is nil, then closes the pop-up.
    private func choose(_ color: FolderColor?) {
        for folder in folders {
            if let color {
                FolderIconMaker.apply(color, to: folder)
            } else {
                FolderIconMaker.reset(folder)
            }
        }
        extensionContext?.completeRequest(returningItems: nil)
    }

    private func cancel() {
        let cancelError = NSError(domain: NSCocoaErrorDomain, code: NSUserCancelledError)
        extensionContext?.cancelRequest(withError: cancelError)
    }
}
