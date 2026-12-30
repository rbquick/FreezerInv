//
//  ItemDisplay.swift
//  FreezerInv
//
//  Created by Brian Quick on 2026-12-29.
//

import SwiftUI

struct ItemDisplay: View {
    @Binding var item: FreezerItem
    @State private var initialQuantity: Int?

    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                Text(item.description)
                    .font(.headline)
                Text("Qty: \(item.quantity)")
                Spacer()
                Text("Shelf: \(item.shelf)")
            }
            .font(.subheadline)
            HStack {
                Button("Add one", systemImage: "plus") {
                    if initialQuantity == nil {
                        initialQuantity = item.quantity
                    }
                    item.quantity += 1
                }

                Button("Subtract one", systemImage: "minus") {
                    if initialQuantity == nil {
                        initialQuantity = item.quantity
                    }
                    item.quantity = max(0, item.quantity - 1)
                }

                Button("Cancel", systemImage: "arrow.uturn.backward") {
                    if let initialQuantity {
                        item.quantity = initialQuantity
                        self.initialQuantity = nil
                    }
                }
                .disabled(initialQuantity == nil)
            }
            .buttonStyle(.bordered)
        }
    }
}
