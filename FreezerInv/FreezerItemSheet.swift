import SwiftUI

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

    @EnvironmentObject private var viewModel: FreezerInventoryViewModel
    @State private var filteredDescriptions: [String] = []

    var body: some View {
        NavigationStack {
            Form {
                TextField("Description", text: $item.description)
                    .onChange(of: item.description) { _, newValue in
                        viewModel.searchDesc = newValue
                        filteredDescriptions = viewModel.uniqueDescSet
                    }

                if !filteredDescriptions.isEmpty {
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(filteredDescriptions, id: \.self) { suggestion in
                            Button {
                                item.description = suggestion
                                if let match = viewModel.items.last(where: { $0.description == suggestion }) {
                                    item.shelf = match.shelf
                                }
                                filteredDescriptions = []
                            } label: {
                                HStack {
                                    Text(suggestion)
                                        .foregroundStyle(.primary)
                                    Spacer()
                                }
                                .padding(.vertical, 8)
                                .padding(.horizontal, 12)
                            }
                            .buttonStyle(.plain)
                            Divider()
                        }
                    }
                    .padding(.vertical, 4)
                }

                TextField("Shelf", text: $item.shelf)
                Stepper(value: $item.quantity, in: 1...1000) {
                    Text("Quantity: \(item.quantity)")
                }
            }
            .navigationTitle(isEditing ? "Edit Item" : "Add Item")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", action: onCancel)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: onSave)
                }
            }
        }
    }
}

#Preview {
    @Previewable @State var previewItem = FreezerItem(description: "", quantity: 1, shelf: "")
    StatefulPreviewWrapper(previewItem) { binding in
        FreezerItemSheet(
            item: binding,
            isEditing: false,
            onSave: {},
            onCancel: {}
        )
        .environmentObject(FreezerInventoryViewModel())
    }
}
