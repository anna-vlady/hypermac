//
//  ContentView.swift
//  FolderColors
//
//  Created by Anna Vladimirskaya on 10/18/26.
//

import SwiftUI

struct ContentView: View {
    /// Six equal columns, so the colors wrap into rows of six.
    private let columns = Array(repeating: GridItem(.fixed(48)), count: 6)

    var body: some View {
        VStack(spacing: 16) {
            // A grid of all the colored folders.
            LazyVGrid(columns: columns) {
                ForEach(FolderColor.allCases) { color in
                    Image(nsImage: FolderIconMaker.icon(for: color))
                        .resizable()
                        .frame(width: 48, height: 48)
                }
            }

            Text("FolderColors")
                .font(.title)

            Text("Right-click any folder in Finder and choose\nQuick Actions → Folder Color.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)

            Button("Open Extension Settings") {
                NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.ExtensionsPreferences")!)
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(32)
    }
}

#Preview {
    ContentView()
}
