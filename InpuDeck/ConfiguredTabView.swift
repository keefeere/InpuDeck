import SwiftUI
import UIKit

/// Shared production tab rendering and edge navigation. Selection uses stable
/// IDs so hiding/reordering a tab cannot select a different page by accident.
struct ConfiguredTabView<Content: View>: View {
    @Binding var selection: AppTab
    @AppStorage("tabConfiguration") private var rawConfiguration = ""
    @AppStorage("expertMode") private var expertMode = false
    private let content: (AppTab) -> Content

    init(selection: Binding<AppTab>, @ViewBuilder content: @escaping (AppTab) -> Content) {
        _selection = selection
        self.content = content
    }

    private var configuration: AppTabConfiguration { AppTabConfiguration(rawValue: rawConfiguration) }

    var body: some View {
        GeometryReader { geometry in
            TabView(selection: Binding(
                get: { configuration.resolvedSelection(selection) },
                set: { selection = configuration.resolvedSelection($0) }
            )) {
                ForEach(configuration.visibleTabs) { tab in
                    content(tab)
                        .tabItem { tabLabel(tab) }
                        .tag(tab)
                }
            }
            .id(expertMode)
            .background(EdgeTabNavigation { direction in
                if let next = configuration.adjacent(to: selection, direction: direction) {
                    withAnimation(.easeOut(duration: 0.2)) { selection = next }
                }
            })
        }
        .onAppear { selection = configuration.resolvedSelection(selection) }
        .onChange(of: rawConfiguration) { _, _ in
            selection = configuration.resolvedSelection(selection)
        }
    }

    @ViewBuilder
    private func tabLabel(_ tab: AppTab) -> some View {
        if expertMode {
            icon(tab, offset: -18).accessibilityLabel(localized(tab.titleKey))
        } else {
            Label {
                Text(localized(tab.titleKey))
            } icon: {
                icon(tab, offset: 0)
            }
        }
    }

    @ViewBuilder
    private func icon(_ tab: AppTab, offset: CGFloat) -> some View {
        // 15 % larger than the default, in the same box as the other tabs so
        // the glyphs sit level with their neighbours in expert mode, where
        // the labels are hidden.
        if let asset = tab.assetName {
            Image(asset)
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: 28, height: 28)
                .offset(y: offset)
        } else {
            Image(systemName: tab.systemImage)
                .font(.system(size: 25))
                .frame(width: 30, height: 30)
        }
    }
}
