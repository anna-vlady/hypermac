//
//  ColorPickerView.swift
//  FolderColorsAction
//
//  The pop-up's contents: a grid of colored folders, Reset and Cancel.
//

import SwiftUI

struct ColorPickerView: View {
    /// What to do when a color is clicked. `nil` means Reset.
    let choose: (FolderColor?) -> Void
    let cancel: () -> Void

    /// Six equal columns, so the colors wrap into rows of six.
    private let columns = Array(repeating: GridItem(.fixed(44), spacing: 8), count: 6)

    var body: some View {
        VStack(spacing: 12) {
            Text("Folder Color")
                .font(.headline)

            // One button per color, showing a folder in that color.
            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(FolderColor.allCases) { color in
                    Button {
                        choose(color)
                    } label: {
                        Image(nsImage: FolderIconMaker.icon(for: color))
                            .resizable()
                            .frame(width: 44, height: 44)
                    }
                    .buttonStyle(.plain)
                    .help(color.name)
                }
            }

            HStack {
                Button("Reset") { choose(nil) }
                Spacer()
                Button("Cancel", action: cancel)
                    .keyboardShortcut(.cancelAction)
            }
        }
        .padding(16)
        .frame(width: 340)
    }
}

#Preview {
    ColorPickerView(choose: { _ in }, cancel: {})
}
