import SwiftUI
import Foundation
import Combine

class FreezerInventoryViewModel: ObservableObject {
    @Published var items: [FreezerItem] = []
    @Published var searchText = ""
    @Published var searchDesc = ""

    private var uniqueDesc: [String] = []
    private let freezerFolderName = "freezer"
    private let csvFileName = "items.csv"
     var foundFileName = ""
    private let bookmarkKey = "freezerFolderBookmark"

    private func csvFileURL() throws -> URL {
        guard let data = UserDefaults.standard.data(forKey: bookmarkKey) else {
            throw CocoaError(.fileNoSuchFile)
        }
        var isStale = false
        #if os(macOS)
        let folderURL = try URL(resolvingBookmarkData: data, options: .withSecurityScope,
                                bookmarkDataIsStale: &isStale)
        #else
        let folderURL = try URL(resolvingBookmarkData: data, bookmarkDataIsStale: &isStale)
        #endif
        if isStale { try saveFolder(folderURL) }
        return folderURL.appending(path: csvFileName)

//        let fileManager = FileManager.default
//        guard let documentsURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first else {
//            return nil
//        }
//
//        let freezerURL = documentsURL.appendingPathComponent(freezerFolderName)
//        if !fileManager.fileExists(atPath: freezerURL.path) {
//            try? fileManager.createDirectory(at: freezerURL, withIntermediateDirectories: true)
//        }
//        let fullURL = freezerURL.appendingPathComponent(csvFileName)
//        foundFileName = sharingStatus(of: fullURL)
//        return fullURL
    }
    private func saveFolder(_ url: URL) throws {
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        #if os(macOS)
        let data = try url.bookmarkData(options: .withSecurityScope)
        #else
        let data = try url.bookmarkData()
        #endif
        UserDefaults.standard.set(data, forKey: bookmarkKey)
    }

    private func ensureCSVFileExists() {
        guard let fileURL = try? csvFileURL(),
              !FileManager.default.fileExists(atPath: fileURL.path) else { return }

        do {
            try "id,description,quantity,shelf\n".write(to: fileURL, atomically: true, encoding: .utf8)
        } catch {
            print("Failed to create initial CSV: \(error)")
        }
    }

    private func saveItemsToCSV() {
        guard let fileURL = try? csvFileURL() else { return }
        let header = "id,description,quantity,shelf\n"
        let rows = items.map {
            "\($0.id.uuidString),\($0.description),\($0.quantity),\($0.shelf)"
        }
        let csvString = header + rows.joined(separator: "\n")
        do {
            try csvString.write(to: fileURL, atomically: true, encoding: .utf8)
        } catch {
            print("Failed to save CSV: \(error)")
        }
    }

    private func loadItemsFromCSV() {
        guard let fileURL = try? csvFileURL(),
              FileManager.default.fileExists(atPath: fileURL.path) else { return }

        do {
            let csvString = try String(contentsOf: fileURL, encoding: .utf8)
            let lines = csvString.components(separatedBy: "\n")
            let loadedItems = lines.dropFirst().compactMap { line -> FreezerItem? in
                let parts = line.components(separatedBy: ",")
                let descriptionIndex =  1
                let quantityIndex =  2
                let shelfIndex =  3

                guard parts.count > shelfIndex,
                      let id = UUID(uuidString: parts[0]),
                      let quantity = Int(parts[quantityIndex]) else { return nil }

                return FreezerItem(
                    id: id,
                    description: parts[descriptionIndex],
                    quantity: quantity,
                    shelf: parts[shelfIndex]
                )
            }
            items = loadedItems.sorted {
                $0.description.localizedCaseInsensitiveCompare($1.description) == .orderedAscending
            }
        } catch {
            print("Failed to load CSV: \(error)")
        }
    }

    var filteredItems: [FreezerItem] {
        let base = searchText.isEmpty
            ? items
            : items.filter {
                $0.description.localizedCaseInsensitiveContains(searchText) ||
                $0.shelf.localizedCaseInsensitiveContains(searchText)
            }

        return base.sorted {
            $0.description.localizedCaseInsensitiveCompare($1.description) == .orderedAscending
        }
    }

    var uniqueDescSet: [String] {
        guard !searchDesc.isEmpty else { return [] }
        return uniqueDesc.filter {
            $0.localizedCaseInsensitiveContains(searchDesc)
        }
    }

    func addItem(_ item: FreezerItem) {
        items.append(item)
        sortItems()
        saveItemsToCSV()
        uniqueDesc = uniqueDescCreate()
    }

    func removeItem(withId id: UUID) {
        items.removeAll { $0.id == id }
        saveItemsToCSV()
    }

    func deleteItems(at offsets: IndexSet) {
        items.remove(atOffsets: offsets)
        saveItemsToCSV()
        uniqueDesc = uniqueDescCreate()
    }

    func updateItem(_ newItem: FreezerItem) {
        if let index = items.firstIndex(where: { $0.id == newItem.id }) {
            items[index] = newItem
            sortItems()
            saveItemsToCSV()
            uniqueDesc = uniqueDescCreate()
        }
    }

    func lastShelf(forDescription description: String) -> String? {
        items.last(where: { $0.description == description })?.shelf
    }

    func uniqueDescCreate() -> [String] {
        Array(Set(items.map(\.description))).sorted()
    }

    private func sortItems() {
        items.sort {
            $0.description.localizedCaseInsensitiveCompare($1.description) == .orderedAscending
        }
    }

    init() {
        ensureCSVFileExists()
        Task { @MainActor in
            loadItemsFromCSV()
            uniqueDesc = uniqueDescCreate()
        }
    }
}
