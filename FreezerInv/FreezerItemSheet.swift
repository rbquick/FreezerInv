// This SwiftUI view provides an add/edit sheet for FreezerItem.
// It uses @Binding to pass data back, and supports both add and edit modes.
import SwiftUI

struct FreezerItemSheet: View {
    @Binding var item: FreezerItem
    var isEditing: Bool
    var onSave: () -> Void
    var onCancel: () -> Void
    
    @State private var date = Date()
    
    var body: some View {
        NavigationView {
            Form {
                Stepper(value: $item.itemNR, in: 0...1000000) {
                    Text("Item Number: \(item.itemNR)")
                }
                TextField("Description", text: $item.description)
                DatePicker("Date", selection: $item.date, displayedComponents: .date)
                Stepper(value: $item.quantity, in: 1...1000) {
                    Text("Quantity: \(item.quantity)")
                }
                TextField("Shelf", text: $item.shelf)
            }
            .navigationTitle(isEditing ? "Edit Item" : "Add Item")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { onCancel() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { onSave() }
                }
            }
        }
    }
}


