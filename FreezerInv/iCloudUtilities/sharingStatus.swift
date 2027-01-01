//
//  File.swift
//  FreezerInv
//
//  Created by Brian Quick on 2026-12-30.
//

import SwiftUI
     func sharingStatus(of url: URL) -> String {
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }

        do {
            let values = try url.resourceValues(forKeys: [
                .isUbiquitousItemKey,
                .ubiquitousItemIsSharedKey,
                .ubiquitousSharedItemCurrentUserRoleKey,
                .ubiquitousSharedItemCurrentUserPermissionsKey,
                .ubiquitousSharedItemOwnerNameComponentsKey
            ])

            guard values.isUbiquitousItem == true else { return "Not an iCloud file" }
            guard values.ubiquitousItemIsShared == true else { return "Not shared" }

            let access = values.ubiquitousSharedItemCurrentUserPermissions == .readWrite
                ? "can edit" : "view only"

            if values.ubiquitousSharedItemCurrentUserRole == .owner {
                return "Shared by you (\(access))"
            }

            let owner = values.ubiquitousSharedItemOwnerNameComponents
                .map { PersonNameComponentsFormatter().string(from: $0) }
                ?? "someone else"
            return "Shared by \(owner) (\(access))"
        } catch {
            return "Could not check: \(error.localizedDescription)"
        }
    }
