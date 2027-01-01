//
//  FreezerStoreSetup.swift
//  FreezerInv
//
//  Created by Brian Quick on 2026-12-30.
//

import SwiftUI
import UniformTypeIdentifiers

struct FreezerStoreSetup: View {
    @State private var store = FreezerStore()
    @State private var showPicker = false
    @State private var csv = ""
    @State private var message = ""
    
    var body: some View {
        VStack {
            Button("Choose freezer folder") { showPicker = true }
            Button("Reload") { reload() }
            Text(store.foundFileName)
            Text(message)
            ScrollView { Text(csv) }
        }
        .onAppear { reload() }
        .fileImporter(isPresented: $showPicker,
                      allowedContentTypes: [.folder]) { result in
            do {
                try store.saveFolder(result.get())
                reload()
            } catch {
                message = error.localizedDescription
            }
        }
    }
    
    private func reload() {
        do {
            csv = try store.load()
            message = ""
        } catch {
            message = error.localizedDescription
        }
    }
}
