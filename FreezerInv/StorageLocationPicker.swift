import SwiftUI

enum StorageLocation: String, CaseIterable, Identifiable {
    case all = "All"
    case freezer = "Freezer"
    case drawer = "Drawer"

    var id: Self { self }
}

struct StorageLocationPicker: View {
    @Binding var selection: String

    var body: some View {
        Picker("Location", selection: $selection) {
            ForEach(StorageLocation.allCases) { location in
                Text(location.rawValue)
                    .tag(location.rawValue)
            }
        }
        .pickerStyle(.menu)
        .frame(maxWidth: .infinity, alignment: .trailing)
        .padding(.horizontal)
    }
}
