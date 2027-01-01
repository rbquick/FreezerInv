//
//  FreezerStore.swift
//  FreezerInv
//
//  Created by Brian Quick on 2026-12-30.
//


import Foundation
import Observation

@Observable
final class FreezerStore {
    private let csvFileName = "items.csv"
    private let bookmarkKey = "freezerFolderBookmark"
    var foundFileName = ""

    // Call with the folder picked by the user
    func saveFolder(_ url: URL) throws {
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        #if os(macOS)
        let data = try url.bookmarkData(options: .withSecurityScope)
        #else
        let data = try url.bookmarkData()
        #endif
        UserDefaults.standard.set(data, forKey: bookmarkKey)
    }

    private func savedFolder() throws -> URL {
        guard let data = UserDefaults.standard.data(forKey: bookmarkKey) else {
            throw CocoaError(.fileNoSuchFile)
        }
        var isStale = false
        #if os(macOS)
        let url = try URL(resolvingBookmarkData: data, options: .withSecurityScope,
                          bookmarkDataIsStale: &isStale)
        #else
        let url = try URL(resolvingBookmarkData: data, bookmarkDataIsStale: &isStale)
        #endif
        if isStale { try saveFolder(url) }
        return url
    }

    func load() throws -> String {
        let folder = try savedFolder()
        let scoped = folder.startAccessingSecurityScopedResource()
        defer { if scoped { folder.stopAccessingSecurityScopedResource() } }

        let file = folder.appendingPathComponent(csvFileName)
        foundFileName = sharingStatus(of: file)

        var coordinationError: NSError?
        var result: Result<String, Error> = .failure(CocoaError(.fileReadUnknown))
        NSFileCoordinator().coordinate(readingItemAt: file, options: [],
                                       error: &coordinationError) { safeURL in
            result = Result { try String(contentsOf: safeURL, encoding: .utf8) }
        }
        if let coordinationError { throw coordinationError }
        return try result.get()
    }

    func save(_ text: String) throws {
        let folder = try savedFolder()
        let scoped = folder.startAccessingSecurityScopedResource()
        defer { if scoped { folder.stopAccessingSecurityScopedResource() } }

        let file = folder.appendingPathComponent(csvFileName)
        var coordinationError: NSError?
        var writeError: Error?
        NSFileCoordinator().coordinate(writingItemAt: file, options: .forReplacing,
                                       error: &coordinationError) { safeURL in
            do { try text.write(to: safeURL, atomically: true, encoding: .utf8) }
            catch { writeError = error }
        }
        if let error = coordinationError ?? writeError { throw error }
    }
}