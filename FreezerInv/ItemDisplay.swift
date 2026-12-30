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
                HStack {
                    Button("", systemImage: "plus") {
                        if initialQuantity == nil {
                            initialQuantity = item.quantity
                        }
                        item.quantity += 1
                    }
                    .frame(width: 110, height: 44)

                    Button("", systemImage: "minus") {
                        if initialQuantity == nil {
                            initialQuantity = item.quantity
                        }
                        item.quantity = max(0, item.quantity - 1)
                    }
                    .frame(width: 110, height: 44)
                }

                Spacer()

                Button("Cancel", systemImage: "arrow.uturn.backward") {
                    if let initialQuantity {
                        item.quantity = initialQuantity
                        self.initialQuantity = nil
                    }
                }
                .disabled(initialQuantity == nil)
                .frame(width: 110, height: 44)
            }
            .buttonStyle(.bordered)
        }
    }
}
#Preview {
    @Previewable @State var item = FreezerItem(
        description: "Frozen peas",
        quantity: 3,
        shelf: "Top"
    )

    ItemDisplay(item: $item)
        .padding()
}

