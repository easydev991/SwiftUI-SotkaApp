import SwiftData
import SwiftUI
import SWUtils

struct MoreScreen: View {
    @Environment(\.locale) private var locale
    @Environment(\.currentDay) private var currentDay
    @Environment(AppSettings.self) private var appSettings
    @Environment(StatusManager.self) private var statusManager
    @Environment(\.analyticsService) private var analytics
    @Environment(AuthHelperImp.self) private var authHelper
    let user: User
    @State private var showResetDialog = false
    @State private var showLogoutDialog = false

    var body: some View {
        NavigationStack {
            List {
                Section(.profile) {
                    logoutButtonView
                }
                Section(.settings) {
                    appThemeAndIconButtonView
                    appLanguageButtonView
                    #if DEBUG
                    debugCurrentDayPickerView
                    #endif
                    workoutSettingsButtonView
                }
                if currentDay > 1 {
                    Section(.moreScreenResetProgramSection) {
                        resetProgramButtonView
                    }
                }
                Section(.aboutApp) {
                    rateAppButtonView
                    feedbackButtonView
                    officialSiteButtonView
                    shareAppButtonView
                    appVersionTextView
                }
                Section(.otherApps) {
                    swParksButtonView
                    daysCounterButtonView
                }
                Section(.supportTheProject) {
                    githubButtonView
                }
            }
            .navigationTitle(.more)
            .navigationBarTitleDisplayMode(.inline)
            .trackScreen(.more)
        }
    }
}

private extension MoreScreen {
    var logoutButtonView: some View {
        Button(.logOut) {
            showLogoutDialog = true
        }
        .confirmationDialog(
            .alertLogout,
            isPresented: $showLogoutDialog,
            titleVisibility: .visible
        ) {
            Button(.logOut, role: .destructive) {
                analytics.log(.userAction(action: .logout))
                authHelper.triggerLogout()
            }
        } message: {
            Text(.alertLogoutMessage)
        }
    }

    var appThemeAndIconButtonView: some View {
        NavigationLink(destination: ThemeIconScreen(analytics: analytics)) {
            Text(.themeIconScreenTitle)
        }
        .accessibilityIdentifier("appThemeIconButton")
    }

    @ViewBuilder
    var appLanguageButtonView: some View {
        @Bindable var settings = appSettings
        let isRussian = locale.identifier.split(separator: "_").first == "ru"
        let currentLanguage: AppLanguage = isRussian ? .russian : .english
        Picker(.appLanguage, selection: .constant(currentLanguage)) {
            ForEach(AppLanguage.allCases) {
                Text($0.localizedTitle).tag($0)
            }
        }
        .overlay { Rectangle().opacity(0.0001) }
        .contentShape(.rect)
        .onTapGesture {
            settings.showLanguageAlert.toggle()
        }
        .alert(.alertLanguage, isPresented: $settings.showLanguageAlert) {
            Button(.cancel, role: .cancel) {}
            Button(.goToSettings) {
                analytics.log(.userAction(action: .openLanguageSettings))
                let settingsUrl = URL(string: UIApplication.openSettingsURLString)
                URLOpener.open(settingsUrl)
            }
        }
    }

    #if DEBUG
    var debugCurrentDayPickerView: some View {
        Picker(.currentDay, selection: .init(
            get: { statusManager.currentDayCalculator?.currentDay ?? 1 },
            set: { statusManager.setCurrentDayForDebug($0) }
        )) {
            ForEach(1 ... statusManager.debugPickerMaxDay, id: \.self) { day in
                Text(.day(number: day)).tag(day)
            }
        }
        .pickerStyle(.navigationLink)
    }
    #endif

    var workoutSettingsButtonView: some View {
        NavigationLink(destination: WorkoutSettingsScreen()) {
            Text(.workoutSettingsScreen)
        }
        .accessibilityIdentifier("workoutSettingsButton")
    }

    var feedbackButtonView: some View {
        Button(.sendFeedback) {
            analytics.log(.userAction(action: .openFeedback))
            appSettings.sendFeedback()
        }
        .accessibilityIdentifier("sendFeedbackButton")
    }

    var resetProgramButtonView: some View {
        Button(.moreScreenResetProgramButton) {
            analytics.log(.userAction(action: .openResetProgramDialog))
            showResetDialog = true
        }
        .confirmationDialog(
            .moreScreenResetProgramDialogTitle,
            isPresented: $showResetDialog,
            titleVisibility: .visible
        ) {
            Button(.moreScreenResetProgramDialogConfirm, role: .destructive) {
                analytics.log(.userAction(action: .confirmResetProgram))
                Task {
                    await statusManager.resetProgram()
                }
            }
        } message: {
            Text(.moreScreenResetProgramDialogMessage)
        }
    }

    @ViewBuilder
    var rateAppButtonView: some View {
        if let appReviewLink = Constants.appReviewURL {
            Link(.rateTheApp, destination: appReviewLink)
                .accessibilityIdentifier("rateAppButton")
        }
    }

    @ViewBuilder
    var officialSiteButtonView: some View {
        if let officialSiteLink = Constants.workoutSuURL {
            Link(.officialWebsite, destination: officialSiteLink)
                .accessibilityIdentifier("officialSiteButton")
        }
    }

    @ViewBuilder
    var shareAppButtonView: some View {
        if let model = ShareAppURL(localeIdentifier: locale.identifier, appId: Constants.appId) {
            ShareLink(item: model.url) {
                Text(.shareTheApp)
            }
            .accessibilityIdentifier("shareAppButton")
        }
    }

    var appVersionTextView: some View {
        HStack {
            Text(.appVersion)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text("\(appSettings.appVersion)")
        }
        .foregroundStyle(.secondary)
    }

    @ViewBuilder
    var swParksButtonView: some View {
        if let githubLink = Constants.swParksAppURL {
            Link(.streetWorkoutParks, destination: githubLink)
                .accessibilityIdentifier("swParksButton")
        }
    }

    @ViewBuilder
    var daysCounterButtonView: some View {
        if let daysCounterLink = Constants.daysCounterAppURL {
            Link(.daysCounter, destination: daysCounterLink)
                .accessibilityIdentifier("daysCounterButton")
        }
    }

    @ViewBuilder
    var githubButtonView: some View {
        if let githubLink = Constants.githubPageURL {
            Link(.gitHub, destination: githubLink)
                .accessibilityIdentifier("githubButton")
        }
    }
}

#if DEBUG
#Preview("День 1") {
    MoreScreen(user: .preview)
        .environment(AppSettings())
        .environment(StatusManager.preview)
        .environment(\.currentDay, 1)
        .modelContainer(PreviewModelContainer.make(with: .preview))
}

#Preview("День 2") {
    MoreScreen(user: .preview)
        .environment(AppSettings())
        .environment(StatusManager.preview)
        .environment(\.currentDay, 2)
        .modelContainer(PreviewModelContainer.make(with: .preview))
}
#endif
