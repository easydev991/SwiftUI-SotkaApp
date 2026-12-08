import SWDesignSystem
import SwiftUI

/// Вьюха с днями сотки (текущий день и оставшиеся дни)
struct HomeDayCountView: View {
    @Environment(\.isIPad) private var isIpad
    private let calculator: DayCalculator

    /// Инициализатор
    /// - Parameter calculator: Калькулятор текущего дня
    init(calculator: DayCalculator) {
        self.calculator = calculator
    }

    var body: some View {
        ZStack {
            if calculator.isOver {
                finishedView
            } else {
                notFinishedView
                    .frame(height: isIpad ? 120 : 90)
            }
        }
        .foregroundStyle(Color.swMainText)
    }
}

private extension HomeDayCountView {
    var isFirstProgramCompletionDay: Bool {
        calculator.currentDay == DayCalculator.baseProgramDays
    }

    static func formattedDayString(for day: Int) -> String {
        guard day < DayCalculator.baseProgramDays else {
            return String(day)
        }
        return String(format: "%02d", day)
    }

    @ViewBuilder
    var finishedView: some View {
        if isFirstProgramCompletionDay {
            firstFinishedView
        } else {
            extendedFinishedView
        }
    }

    var firstFinishedView: some View {
        VStack(spacing: isIpad ? 8 : 4) {
            VStack(spacing: isIpad ? 20 : 12) {
                Text(.congratulationsTitle)
                    .font(.title2)
                makeNumberView(for: calculator.currentDay)
                    .frame(height: isIpad ? 110 : 80)
            }
            Text(.congratulationsSubtitle)
                .padding(.bottom, isIpad ? 12 : 8)
            Text(.congratulationsBody)
                .multilineTextAlignment(.center)
            rateAppButtonView
        }
        .padding(.horizontal)
        .bold()
        .frame(maxWidth: .infinity)
    }

    var extendedFinishedView: some View {
        VStack(spacing: isIpad ? 20 : 12) {
            makeNumberView(for: calculator.currentDay)
                .frame(height: isIpad ? 110 : 80)
            rateAppButtonView
        }
        .padding(.horizontal)
        .bold()
        .frame(maxWidth: .infinity)
    }

    var notFinishedView: some View {
        HStack(spacing: 0) {
            let currentDayTitle = String(localized: .currentDay)
            let daysLeftTitle = String(localized: .daysLeft)
            makeDayStackView(title: currentDayTitle, day: calculator.currentDay)
            Rectangle()
                .fill(Color.swSeparators)
                .frame(width: 1, height: isIpad ? 110 : 80)
            makeDayStackView(title: daysLeftTitle, day: calculator.daysLeft)
        }
    }

    func makeDayStackView(title: String, day: Int) -> some View {
        VStack(spacing: isIpad ? 8 : 4) {
            Text(title)
                .font(isIpad ? .body : .footnote)
                .bold()
            makeNumberView(for: day)
        }
        .frame(maxWidth: .infinity)
    }

    func makeNumberView(for day: Int) -> some View {
        HStack(spacing: isIpad ? 4 : 2) {
            let formattedDay = Self.formattedDayString(for: day)
            let digits = Array(formattedDay)

            ForEach(digits.indices, id: \.self) { index in
                Image("n\(digits[index])")
                    .resizable()
                    .scaledToFit()
            }
        }
    }

    @ViewBuilder
    private var rateAppButtonView: some View {
        if let appReviewLink = Constants.appReviewURL {
            Link(.rateTheApp, destination: appReviewLink)
                .buttonStyle(SWButtonStyle(icon: .star, mode: .filled, size: .small))
                .padding(.top, 8)
                .accessibilityIdentifier("rateAppButton")
        }
    }
}

#if DEBUG
#Preview("День 1") {
    HomeDayCountView(calculator: .init(previewDay: 1))
        .padding()
}

#Preview("День 49") {
    HomeDayCountView(calculator: .init(previewDay: 49))
        .padding()
}

#Preview("День 100") {
    HomeDayCountView(calculator: .init(previewDay: 100))
        .padding()
}

#Preview("День 101 (с продлением)") {
    HomeDayCountView(calculator: .init(previewDay: 101, extensionCount: 1))
        .padding()
}
#endif
