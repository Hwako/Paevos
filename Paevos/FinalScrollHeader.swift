import SwiftUI

/// The v10 scrolled references retain a small header above the content.
struct FinalScrolledHeader: ViewModifier {
    let title: String
    var brand = false
    @State private var visible = false
    func body(content: Content) -> some View {
        content
            .onScrollGeometryChange(for: Bool.self) { geometry in
                geometry.contentOffset.y + geometry.contentInsets.top > 90
            } action: { _, value in visible = value }
            .overlay(alignment: .top) {
                if visible {
                    Group {
                        if brand {
                            FinalHeader().padding(.horizontal, V10.inset)
                        } else {
                            Text(title).pFont(V10.section, .medium)
                                .frame(maxWidth: .infinity).frame(height: 48)
                        }
                    }
                    .padding(.bottom, 12).background(.ultraThinMaterial)
                }
            }
    }
}
