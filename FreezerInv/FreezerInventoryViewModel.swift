//
//  FreezerInventoryViewModel.swift
//  FreezerInv
//
//  Created by Brian Quick on 2026-06-07.
//

import SwiftUI
import Foundation
import Combine
import CloudKit

class FreezerInventoryViewModel: ObservableObject {
    @Published var items: [FreezerItem] = []

    // For searching
    @Published var searchText: String = ""
    
    private let freezerFolderName = "freezer"
    private let csvFileName = "items.csv"

    private var csvFileURL: URL? {
        let fileManager = FileManager.default

        // Try iCloud Drive (default container)
        if let containerURL = fileManager.url(forUbiquityContainerIdentifier: nil) {
            let freezerURL = containerURL
                .appendingPathComponent("Documents")
                .appendingPathComponent(freezerFolderName)
            if !fileManager.fileExists(atPath: freezerURL.path) {
                try? fileManager.createDirectory(at: freezerURL, withIntermediateDirectories: true)
            }
            return freezerURL.appendingPathComponent(csvFileName)
        }

        // Fallback to local Documents if iCloud container is unavailable
        if let localDocs = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first {
            let freezerURL = localDocs.appendingPathComponent(freezerFolderName)
            if !fileManager.fileExists(atPath: freezerURL.path) {
                try? fileManager.createDirectory(at: freezerURL, withIntermediateDirectories: true)
            }
            return freezerURL.appendingPathComponent(csvFileName)
        }

        return nil
    }
    
    private func iso8601String(from date: Date) -> String {
        ISO8601DateFormatter().string(from: date)
    }
    
    private func ensureCSVFileExists() {
        guard let fileURL = csvFileURL else { return }
        let fileManager = FileManager.default
        if !fileManager.fileExists(atPath: fileURL.path) {
            let header = "id,itemNR,description,date,quantity,shelf\n"
            do {
                try header.write(to: fileURL, atomically: true, encoding: .utf8)
            } catch {
                print("Failed to create initial CSV: \(error)")
            }
        }
    }
    
    private func saveItemsToCSV() {
        guard let fileURL = csvFileURL else { return }
        let header = "id,itemNR,description,date,quantity,shelf\n"
        let rows = items.map { "\($0.id.uuidString),\($0.itemNR),\($0.description),\(iso8601String(from: $0.date)),\($0.quantity),\($0.shelf)" }
        let csvString = header + rows.joined(separator: "\n")
        do {
            try csvString.write(to: fileURL, atomically: true, encoding: .utf8)
        } catch {
            print("Failed to save CSV: \(error)")
        }
    }
    
    private func loadItemsFromCSV() {
        guard let fileURL = csvFileURL, FileManager.default.fileExists(atPath: fileURL.path) else { return }
        do {
            let csvString = try String(contentsOf: fileURL, encoding: .utf8)
            let lines = csvString.components(separatedBy: "\n").dropFirst() // drop header
            let items: [FreezerItem] = lines.compactMap { line in
                let parts = line.components(separatedBy: ",")
                guard parts.count == 6,
                      let id = UUID(uuidString: parts[0]),
                      let itemNR = Int(parts[1]),
                      let date = ISO8601DateFormatter().date(from: parts[3]),
                      let quantity = Int(parts[4]) else { return nil }
                let description = parts[2]
                let shelf = parts[5]
                return FreezerItem(id: id, itemNR: itemNR, description: description, date: date, quantity: quantity, shelf: shelf)
            }
            self.items = items
        } catch {
            print("Failed to load CSV: \(error)")
        }
    }

    // Computed property for filtered items
    var filteredItems: [FreezerItem] {
        if searchText.isEmpty {
            return items
        } else {
            return items.filter { item in
                item.description.localizedCaseInsensitiveContains(searchText) ||
                item.shelf.localizedCaseInsensitiveContains(searchText)
            }
        }
    }

    // Add item
    func addItem(_ item: FreezerItem) {
        items.append(item)
        saveItemsToCSV()
    }

    // Remove item by id
    func removeItem(withId id: UUID) {
        items.removeAll { $0.id == id }
        saveItemsToCSV()
    }
        func deleteItems(at offsets: IndexSet) {
            items.remove(atOffsets: offsets)
        }

    // Update an existing item (by id)
    func updateItem(_ newItem: FreezerItem) {
        if let idx = items.firstIndex(where: { $0.id == newItem.id }) {
            items[idx] = newItem
            saveItemsToCSV()
        }
    }

    // Find most recent shelf for a description
    func lastShelf(forDescription desc: String) -> String? {
        items.last(where: { $0.description == desc })?.shelf
    }

    // Get all unique descriptions (for suggestions)
    var allDescriptions: [String] {
        Array(Set(items.map { $0.description })).sorted()
    }
    
    init() {
        ensureCSVFileExists()
        loadItemsFromCSV()
    }
}

