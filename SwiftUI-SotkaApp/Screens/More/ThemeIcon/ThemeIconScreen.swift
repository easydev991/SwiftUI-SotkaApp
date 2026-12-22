import SWDesignSystem
import SwiftUI

// swiftlint:disable:next banned_import - UIApplication.alternateIconName — смена иконки
import UIKit

struct ThemeIconScreen: View {
    @Environment(AppSettings.self) private var appSettings
    @Environment(\.analyticsService) private var analytics
    @State private var iconViewModel: ViewModel

    init(analytics: AnalyticsService) {
        _iconViewModel = .init(initialValue: ViewModel(analytics: analytics))
    }

    var body: some View {
        List {
            Section {
                themePickerView
            }
            Section(.themeIconScreenIconSection) {
                iconsGridView
                    .buttonStyle(.plain)
            }
        }
        .scrollBounceBehavior(.basedOnSize)
        .navigationTitle(.themeIconScreenTitle)
        .navigationBarTitleDisplayMode(.inline)
        .trackScreen(.themeIcon)
        .onChange(of: appSettings.appTheme) { _, newValue in
            analytics.log(.userAction(action: .selectTheme(theme: String(newValue.rawValue))))
        }
    }

    enum IconVariant: String, CaseIterable, Equatable {
        case primary = "AppIcon1"
        case one = "AppIcon2"
        case two = "AppIcon3"

        var alternateName: String? {
            switch self {
            case .primary:
                nil
            default:
                rawValue
            }
        }

        var listImage: Image {
            Image("\(rawValue)Small")
        }

        @MainActor
        var isSelected: Bool {
            UIApplication.shared.alternateIconName == alternateName
        }

        @MainActor
        var accessibilityLabel: String {
            let baseLabel = switch self {
            case .primary:
                String(localized: .iconVariantPrimary)
            default:
                String(localized: .iconVariant(variantNumber))
            }
            let status = isSelected
                ? String(localized: .iconVariantSelected)
                : String(localized: .iconVariantNotSelected)
            return "\(baseLabel), \(status)"
        }

        init(name: String?) {
            self = IconVariant(rawValue: name ?? "") ?? .primary
        }

        private var variantNumber: Int {
            switch self {
            case .primary: 1
            case .one: 2
            case .two: 3
            }
        }
    }
}

private extension ThemeIconScreen {
    @ViewBuilder
    var themePickerView: some View {
        @Bindable var settings = appSettings
        Picker(.themeIconScreenThemePicker, selection: $settings.appTheme) {
            ForEach(AppTheme.allCases) {
                Text($0.localizedTitle).tag($0)
            }
        }
        .accessibilityIdentifier("themePickerView")
    }

    var iconsGridView: some View {
        LazyVGrid(
            columns: [GridItem(.adaptive(minimum: 65), alignment: .leading)],
            spacing: 32
        ) {
            ForEach(IconVariant.allCases, id: \.self) { icon in
                Button {
                    Task { await iconViewModel.setIcon(icon) }
                } label: {
                    makeView(for: icon)
                }
                .accessibilityLabel(icon.accessibilityLabel)
            }
        }
        .accessibilityIdentifier("appIconsGrid")
    }

    func makeView(for icon: IconVariant) -> some View {
        icon
            .listImage
            .resizable()
            .scaledToFit()
            .frame(width: 64, height: 64)
            .clipShape(.rect(cornerRadius: 16))
            .overlay {
                RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(.secondary.opacity(0.5), lineWidth: 1)
            }
            .drawingGroup()
            .overlay(alignment: .topTrailing) {
                if icon == iconViewModel.currentAppIcon {
                    Image(systemName: "checkmark")
                        .symbolVariant(.circle.fill)
                        .symbolRenderingMode(.palette)
                        .foregroundStyle(.white, Color.swAccent)
                        .offset(x: 6, y: -6)
                        .transition(.opacity.combined(with: .scale))
                        .accessibilityHidden(true)
                }
            }
            .animation(.default, value: icon == iconViewModel.currentAppIcon)
    }
}

#Preview {
    NavigationStack {
        ThemeIconScreen(analytics: AnalyticsService(providers: [NoopAnalyticsProvider()]))
            .environment(AppSettings())
    }
}
