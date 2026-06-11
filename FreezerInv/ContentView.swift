//
//  ContentView.swift
//  FreezerInv
//
//  Created by Brian Quick on 2026-06-07.
//

import SwiftUI
import Combine

struct ContentView: View {
    @StateObject var viewModel: FreezerInventoryViewModel
    @State private var draftItem: FreezerItem = FreezerItem(itemNR: 0, description: "", date: Date(), quantity: 1, shelf: "")
    @State private var isShowingSheet = false
    @State private var editingItemNR: Int? = nil

    init(viewModel: FreezerInventoryViewModel = FreezerInventoryViewModel()) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            VStack {
                TextField("Search", text: $viewModel.searchText)
                    .textFieldStyle(.roundedBorder)
                    .padding(.horizontal)
                List {
                    ForEach(viewModel.filteredItems) { item in
                        VStack(alignment: .leading) {
                            Text("#\(item.itemNR): \(item.description)")
                                .font(.headline)
                            HStack {
                                Text("Date: \(item.date, formatter: dateFormatter)")
                                Spacer()
                                Text("Qty: \(item.quantity)")
                                Spacer()
                                Text("Shelf: \(item.shelf)")
                            }.font(.subheadline)
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            draftItem = item
                            editingItemNR = item.itemNR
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
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        // New itemNR is max + 1 or 1 if empty
                        let newItemNR = (viewModel.items.map { $0.itemNR }.max() ?? 0) + 1
                        draftItem = FreezerItem(itemNR: newItemNR, description: "", date: Date(), quantity: 1, shelf: "")
                        editingItemNR = nil
                        isShowingSheet = true
                    }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $isShowingSheet) {
                NavigationStack {
                    Form {
                        Section(header: Text("Description")) {
                            TextField("Description", text: $draftItem.description)
                        }
                        Section(header: Text("Date")) {
                            DatePicker("Date", selection: $draftItem.date, displayedComponents: .date)
                        }
                        Section(header: Text("Number")) {
                            Stepper(value: $draftItem.itemNR, in: 0...100) {
                                               Text("\(draftItem.itemNR)")
                                           }
                        }
                        Section(header: Text("Quantity")) {
                            Stepper(value: $draftItem.quantity, in: 1...100) {
                                Text("\(draftItem.quantity)")
                            }
                        }
                        Section(header: Text("Shelf")) {
                            TextField("Shelf", text: $draftItem.shelf)
                        }
                    }
                    .navigationTitle(editingItemNR == nil ? "Add Item" : "Edit Item")
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Cancel") {
                                isShowingSheet = false
                            }
                        }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Save") {
                                if let editingNR = editingItemNR {
                                    viewModel.updateItem(draftItem)
                                } else {
                                    viewModel.addItem(draftItem)
                                }
                                isShowingSheet = false
                            }
                            .disabled(draftItem.description.isEmpty || draftItem.shelf.isEmpty)
                        }
                    }
                }
            }
        }
    }
}

private let dateFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.dateStyle = .medium
    return formatter
}()

// Assuming FreezerItem and FreezerInventoryViewModel are defined like this:

//struct FreezerItem: Identifiable, Equatable {
//    let itemNR: Int
//    var description: String
//    var date: Date
//    var quantity: Int
//    var shelf: String
//
//    var id: Int { itemNR }
//}
//
//class FreezerInventoryViewModel: ObservableObject {
//    @Published var items: [FreezerItem] = []
//    @Published var searchText: String = ""
//
//    var filteredItems: [FreezerItem] {
//        if searchText.isEmpty {
//            return items
//        } else {
//            return items.filter {
//                $0.description.localizedCaseInsensitiveContains(searchText) ||
//                $0.shelf.localizedCaseInsensitiveContains(searchText)
//            }
//        }
//    }
//
//    func addItem(_ item: FreezerItem) {
//        items.append(item)
//        items.sort { $0.itemNR < $1.itemNR }
//    }
//
//    func updateItem(_ item: FreezerItem) {
//        if let index = items.firstIndex(where: { $0.itemNR == item.itemNR }) {
//            items[index] = item
//            items.sort { $0.itemNR < $1.itemNR }
//        }
//    }
//
//    func deleteItems(at offsets: IndexSet) {
//        items.remove(atOffsets: offsets)
//    }
//}

#Preview {
    let viewModel = FreezerInventoryViewModel()
    viewModel.items = [
        FreezerItem(itemNR: 1, description: "Chicken Thighs", date: Date(), quantity: 2, shelf: "Top"),
        FreezerItem(itemNR: 2, description: "Beef Stew", date: Date().addingTimeInterval(-86400), quantity: 1, shelf: "Middle"),
        FreezerItem(itemNR: 3, description: "Fish Fillets", date: Date().addingTimeInterval(-172800), quantity: 3, shelf: "Bottom")
    ]
    return ContentView(viewModel: viewModel)
}
