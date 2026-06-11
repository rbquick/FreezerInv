//
//  FreezerItem.swift
//  FreezerInv
//
//  Created by Brian Quick on 2026-06-07.
//

import Foundation

struct FreezerItem: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var itemNR: Int
    var description: String
    var date: Date
    var quantity: Int
    var shelf: String
}
