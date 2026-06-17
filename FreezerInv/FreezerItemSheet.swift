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
    var existingItems: [FreezerItem] = []
    
    @EnvironmentObject  var viewmodel: FreezerInventoryViewModel
    
    @State private var date = Date()
    @State private var filteredDescriptions: [String] = []
    
    var body: some View {
        NavigationView {
            Form {
                
                TextField("Description", text: $item.description)
                    .onChange(of: item.description) { oldValue, newValue in
                        viewmodel.searchDesc = newValue
                        filteredDescriptions = viewmodel.uniqueDescSet
                    }
                // Suggestions for existing descriptions (vertical list)
                if !filteredDescriptions.isEmpty {
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(filteredDescriptions, id: \.self) { suggestion in
                            Button(action: {
                                item.description = suggestion

                                // If there's a previous item with the same description, copy its shelf
                                if let match = viewmodel.items.last(where: { $0.description == suggestion }) {
                                    item.shelf = match.shelf
                                }

                                // Determine itemNR: if there is a matching description for the same date, increment by one; else set to 1
                                let sameDayMatch = viewmodel.items
                                    .filter { $0.description == suggestion && Calendar.current.isDate($0.date, inSameDayAs: item.date) }
                                    .max(by: { $0.itemNR < $1.itemNR })

                                if let match = sameDayMatch {
                                    item.itemNR = match.itemNR + 1
                                } else {
                                    item.itemNR = 1
                                }

                                filteredDescriptions = []
                            }) {
                                HStack {
                                    Text(suggestion)
                                        .foregroundColor(.primary)
                                    Spacer()
                                }
                                .padding(.vertical, 8)
                                .padding(.horizontal, 12)
                            }
                            .buttonStyle(.plain)
                            Divider()
                        }
                    }
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .padding(.vertical, 4)
                }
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
            FreezerItemSheet(
                item: binding,
                isEditing: false,
                onSave: {},
                onCancel: {},
                existingItems: [
                    FreezerItem(itemNR: 1, description: "Chicken Thighs", date: Date(), quantity: 1, shelf: "Top"),
                    FreezerItem(itemNR: 2, description: "Beef Stew", date: Date(), quantity: 1, shelf: "Middle"),
                    FreezerItem(itemNR: 3, description: "Fish Fillets", date: Date(), quantity: 1, shelf: "Bottom")
                ]
            )
        }
    )
}

