// This SwiftUI view provides an add/edit sheet for FreezerItem.
// It uses @Binding to pass data back, and supports both add and edit modes.
import SwiftUI

// Helper to provide a Binding in previews
struct StatefulPreviewWrapper<Value, Content: View>: View {
    @State private var value: Value
    private let content: (Binding<Value>) -> Content

    init(_ value: Value, @ViewBuilder content: @escaping (Binding<Value>) -> Content) {
        _value = State(initialValue: value)
        self.content = content
    }

    var body: some View {
        content($value)
    }
}

struct FreezerItemSheet: View {
    @Binding var item: FreezerItem
    var isEditing: Bool
    var onSave: () -> Void
    var onCancel: () -> Void
    
    @State private var date = Date()
    
    var body: some View {
        NavigationView {
            Form {
                
                TextField("Description", text: $item.description)
                Stepper(value: $item.itemNR, in: 0...1000000) {
                                    Text("Item Number: \(item.itemNR)")
                                }
                TextField("Shelf", text: $item.shelf)
                DatePicker("Date", selection: $item.date, displayedComponents: .date)
                Stepper(value: $item.quantity, in: 1...1000) {
                    Text("Quantity: \(item.quantity)")
                }
               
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

#Preview {
    @Previewable @State var previewItem: FreezerItem = FreezerItem(itemNR: 0, description: "", date: Date(), quantity: 1, shelf: "")
    AnyView(
        StatefulPreviewWrapper(previewItem) { binding in
            FreezerItemSheet(item: binding, isEditing: false, onSave: {}, onCancel: {})
        }
    )
}
