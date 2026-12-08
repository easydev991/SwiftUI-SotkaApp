import SWDesignSystem
import SwiftData
import SwiftUI

/// Экран списка инфопостов с группировкой по секциям
struct InfopostsListScreen: View {
    @Environment(\.analyticsService) private var analytics
    @Environment(InfopostsService.self) private var infopostsService
    @Environment(\.modelContext) private var modelContext
    @State private var aboutInfopost: Infopost?

    var body: some View {
        VStack(spacing: 12) {
            displayModePickerView
            List(infopostsService.sectionsForDisplay) { sectionDisplay in
                Section(header: makeHeaderView(for: sectionDisplay)) {
                    if !sectionDisplay.isCollapsed {
                        ForEach(sectionDisplay.infoposts) { infopost in
                            makeView(for: infopost)
                        }
                    }
                }
            }
        }
        .listStyle(.plain)
        .navigationTitle(.infoposts)
        .trackScreen(.infopostsList)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                aboutProgramButtonView
            }
        }
        .onAppear {
            try? infopostsService.loadFavoriteIds(modelContext: modelContext)
            if aboutInfopost == nil {
                aboutInfopost = infopostsService.loadAboutInfopost()
            }
        }
        .onChange(of: infopostsService.displayMode) { _, _ in
            analytics.log(
                .userAction(
                    action: .selectInfopostDisplayMode(
                        newDisplayMode: infopostsService.displayMode.rawValue
                    )
                )
            )
        }
    }
}

private extension InfopostsListScreen {
    @ViewBuilder
    var displayModePickerView: some View {
        if infopostsService.showDisplayModePicker {
            @Bindable var service = infopostsService
            Picker(.infopostsDisplayMode, selection: $service.displayMode) {
                ForEach(InfopostsDisplayMode.allCases) {
                    Text($0.localizedTitle).tag($0)
                }
            }
            .pickerStyle(.segmented)
            .padding([.top, .horizontal])
        }
    }

    func makeHeaderView(for sectionDisplay: InfopostSectionDisplay) -> some View {
        Button {
            withAnimation {
                infopostsService.didTapSection(sectionDisplay.section)
            }
        } label: {
            HStack(spacing: 12) {
                Text(sectionDisplay.localizedTitle)
                    .frame(maxWidth: .infinity, alignment: .leading)
                ChevronView()
                    .rotationEffect(.degrees(sectionDisplay.isCollapsed ? 0 : 90))
                    .animation(.default, value: sectionDisplay.isCollapsed)
            }
        }
        .buttonStyle(.plain)
    }

    func makeView(for infopost: Infopost) -> some View {
        NavigationLink(destination: InfopostDetailScreen(infopost: infopost)) {
            HStack(spacing: 12) {
                makeIndicatorView(for: infopost)
                Text(infopost.title)
            }
        }
        .swipeActions(edge: .leading, allowsFullSwipe: false) {
            makeReadActionView(for: infopost)
        }
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            makeFavoriteActionView(for: infopost)
        }
    }

    @ViewBuilder
    func makeIndicatorView(for infopost: Infopost) -> some View {
        if let isRead = try? infopostsService.isPostRead(infopost, modelContext: modelContext),
           !isRead {
            Circle()
                .fill(.blue)
                .frame(width: 8, height: 8)
        }
    }

    @ViewBuilder
    func makeReadActionView(for infopost: Infopost) -> some View {
        if let isRead = try? infopostsService.isPostRead(infopost, modelContext: modelContext),
           !isRead {
            Button {
                analytics.log(.userAction(action: .markInfopostRead))
                try? infopostsService.markPostAsRead(day: infopost.dayNumber, modelContext: modelContext)
            } label: {
                Image(systemName: "checkmark.circle.fill")
            }
            .tint(.blue)
        }
    }

    @ViewBuilder
    func makeFavoriteActionView(for infopost: Infopost) -> some View {
        if infopost.isFavoriteAvailable {
            let isFavorite = infopostsService.isFavorite(infopost, modelContext: modelContext)
            Button {
                analytics.log(
                    .userAction(
                        action: .infopostFavoriteChanged(
                            isFavorite: !isFavorite,
                            infopostId: infopost.id
                        )
                    )
                )
                withAnimation {
                    try? infopostsService.changeFavorite(id: infopost.id, modelContext: modelContext)
                }
            } label: {
                Image(systemName: isFavorite ? "star.slash.fill" : "star.fill")
            }
        }
    }

    @ViewBuilder
    var aboutProgramButtonView: some View {
        if let aboutInfopost {
            NavigationLink(destination: InfopostDetailScreen(infopost: aboutInfopost)) {
                Image(systemName: "info.circle")
            }
            .accessibilityIdentifier("aboutProgramButtonView")
        }
    }
}
