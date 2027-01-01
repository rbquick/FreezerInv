//
//  FindiCloudFile.swift
//  FreezerInv
//
//  Created by Brian Quick on 2026-12-30.
//

import SwiftUI
import UniformTypeIdentifiers

struct FindiCloudFile: View {
    @State private var showPicker = false
    @State private var csvFile: URL?
    @State private var message = ""

    var body: some View {
        VStack(spacing: 16) {
            Button("Find CSV file") { showPicker = true }

            if let csvFile {
                Text(csvFile.lastPathComponent)
                ShareLink("Share file", item: csvFile)
            }

            Text(message)
        }
        .padding()
        .fileImporter(isPresented: $showPicker,
                      allowedContentTypes: [.commaSeparatedText]) { result in
            do {
                csvFile = try localCopy(of: result.get())
                message = ""
            } catch {
                csvFile = nil
                message = error.localizedDescription
            }
        }
    }

    // Copies the picked file into the app's temporary folder
    private func localCopy(of url: URL) throws -> URL {
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }

        let copy = FileManager.default.temporaryDirectory
            .appendingPathComponent(url.lastPathComponent)
        if FileManager.default.fileExists(atPath: copy.path) {
            try FileManager.default.removeItem(at: copy)
            
        }
        try FileManager.default.copyItem(at: url, to: copy)
        let csvString = "from FindiCloudFile"
        do {
            try csvString.write(to: url, atomically: true, encoding: .utf8)
        } catch {
            print("Failed to save CSV: \(error)")
        }
        return copy
    }
}
