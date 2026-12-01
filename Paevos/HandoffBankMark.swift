import SwiftUI

struct HandoffBankMark: View {
    let institution: String
    private var asset: String? {
        ["chase": "Chase", "ally": "Ally", "capital one": "Capone", "wells fargo": "Wells", "bank of america": "Bofa", "chime": "Chime"][institution.lowercased()]
    }
    var body: some View {
        Group {
            if let asset {
                Image("HandoffBank" + asset).resizable().scaledToFit()
            } else {
                Image(systemName: "building.columns").foregroundStyle(.secondary)
            }
        }.frame(width: 24, height: 24).accessibilityHidden(true)
    }
}
