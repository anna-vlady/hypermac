//
//  FolderIconMaker.swift
//  FolderColors
//
//  The "engine": makes colored folder pictures and puts them on folders.
//  Shared by the app and the Quick Action extension.
//

import AppKit
import UniformTypeIdentifiers

enum FolderColor: String, CaseIterable, Identifiable {
    case red, orange, yellow, green, teal, cyan, blue, indigo, purple, pink, brown, graphite

    var id: String { rawValue }

    var name: String { rawValue.capitalized }

    /// The color as a hex code (like on a website): red, green, blue, two digits each.
    var hex: UInt32 {
        switch self {
        case .red:      return 0xE5484D
        case .orange:   return 0xF2762E
        case .yellow:   return 0xF5C518
        case .green:    return 0x30A46C
        case .teal:     return 0x12A594
        case .cyan:     return 0x05A2C2
        case .blue:     return 0x3E63DD
        case .indigo:   return 0x5B5BD6
        case .purple:   return 0x8E4EC6
        case .pink:     return 0xD6409F
        case .brown:    return 0xA0704B
        case .graphite: return 0x6F6F6F
        }
    }

    var nsColor: NSColor {
        NSColor(srgbRed: CGFloat((hex >> 16) & 0xFF) / 255,
                green: CGFloat((hex >> 8) & 0xFF) / 255,
                blue: CGFloat(hex & 0xFF) / 255,
                alpha: 1)
    }
}

enum FolderIconMaker {

    /// The standard macOS folder picture.
    static var defaultFolderIcon: NSImage {
        NSWorkspace.shared.icon(for: .folder)
    }

    /// How bright the front of the normal folder is (0 = black, 1 = white). Measured from the macOS icon.
    static let frontBrightness: CGFloat = 0.77

    /// A copy of the standard folder picture, painted in `color`.
    /// The front comes out exactly `color`; the tab and edges stay darker, like the real folder.
    static func icon(for color: FolderColor) -> NSImage {
        let base = defaultFolderIcon
        let size = NSSize(width: 1024, height: 1024)

        // The drawing code runs again at every size Finder asks for, so the icon stays sharp.
        //creates a picture whose contents come from drawing instructions, the code between { }
        return NSImage(size: size, flipped: false) { rect in
            // Ask for the folder picture at the size we're drawing, so it isn't blurry.
            var proposedRect = rect
            guard let context = NSGraphicsContext.current?.cgContext,
                  let folder = base.cgImage(forProposedRect: &proposedRect, context: NSGraphicsContext.current, hints: nil)
            else { return false }

            // 1. Draw the normal folder.
            context.draw(folder, in: rect)

            // 2. Make it black and white: keep only the light and dark parts (the shading).
            context.setBlendMode(.saturation)
            context.setFillColor(NSColor.white.cgColor)
            context.fill(rect)

            // 3. Brighten it so the front becomes pure white. The tab and edges stay gray.
            context.setBlendMode(.colorDodge)
            context.setFillColor(NSColor(white: 1 - frontBrightness, alpha: 1).cgColor)
            context.fill(rect)

            // 4. Multiply by the color: white turns into exactly `color`, gray into a darker shade of it.
            context.setBlendMode(.multiply)
            context.setFillColor(color.nsColor.cgColor)
            context.fill(rect)

            // 5. Cut away the paint that landed outside the folder's shape.
            context.setBlendMode(.destinationIn)
            context.draw(folder, in: rect)
            return true
        }
    }

    /// Puts a colored picture on the folder at `url`.
    @discardableResult
    static func apply(_ color: FolderColor, to url: URL) -> Bool {
        let worked = NSWorkspace.shared.setIcon(icon(for: color), forFile: url.path, options: [])
        tellFinderToRedraw(url)
        return worked
    }

    /// Removes the custom picture so the folder looks normal again.
    @discardableResult
    static func reset(_ url: URL) -> Bool {
        let worked = NSWorkspace.shared.setIcon(nil, forFile: url.path, options: [])
        tellFinderToRedraw(url)
        return worked
    }

    /// Finder keeps icons in memory and sometimes misses a change.
    /// Marking the folder (and the folder it's in) as just modified makes Finder look again.
    private static func tellFinderToRedraw(_ url: URL) {
        for folder in [url, url.deletingLastPathComponent()] {
            var copy = folder
            var values = URLResourceValues()
            values.contentModificationDate = Date()
            try? copy.setResourceValues(values)
            NSWorkspace.shared.noteFileSystemChanged(folder.path)
        }
    }
}
