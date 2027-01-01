import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = FreezerInventoryViewModel()
    @State private var selectedLocation = StorageLocation.freezer.rawValue
    @State private var draftItem = FreezerItem(description: "", quantity: 1, shelf: "")
    @State private var isShowingSheet = false
    @State private var editingItemID: UUID?

    var body: some View {
        NavigationStack {
            VStack {
                StorageLocationPicker(selection: $selectedLocation)

                HStack {
                    Image(systemName: "magnifyingglass")
                    TextField("Search", text: $viewModel.searchText)
                        .textFieldStyle(.roundedBorder)
                        .padding(.horizontal)

                    Button("Clear search", systemImage: "x.circle") {
                        viewModel.searchText = ""
                    }
                    .foregroundStyle(.black)
                }

                List {
                    ForEach(viewModel.filteredItems) { item in
                        ItemDisplay(
                            item: Binding(
                                get: { item },
                                set: { viewModel.updateItem($0) }
                            )
                        )
                        .contentShape(.rect)
                        .onTapGesture {
                            draftItem = item
                            editingItemID = item.id
                            isShowingSheet = true
                        }
                    }
                    .onDelete { indices in
                        viewModel.deleteItems(at: indices)
                    }
                }
            }
            .navigationTitle("Freezer Inventory")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Add item", systemImage: "plus") {
                        draftItem = FreezerItem(description: "", quantity: 1, shelf: "")
                        editingItemID = nil
                        isShowingSheet = true
                    }
                }
            }
            .sheet(isPresented: $isShowingSheet) {
                FreezerItemSheet(
                    item: $draftItem,
                    isEditing: editingItemID != nil,
                    onSave: {
                        if editingItemID != nil {
                            viewModel.updateItem(draftItem)
                        } else {
                            viewModel.addItem(draftItem)
                        }
                        isShowingSheet = false
                    },
                    onCancel: {
                        isShowingSheet = false
                    }
                )
                .environmentObject(viewModel)
            }
        }
    }
}

#Preview {
    ContentView()
}
