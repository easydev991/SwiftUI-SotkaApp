import SwiftUI
import TipKit

/// Подсказка для статистики прогресса
struct ProgressStatsTip: Tip {
    static let reachedTenthDay = Event(id: "reachedTenthDay")

    var id: String {
        "ProgressTip.StatsView"
    }

    var title: Text {
        Text(.progressTipStatsViewTitle)
    }

    var message: Text? {
        Text(.progressTipStatsViewMessage)
    }

    var rules: [Rule] {
        #Rule(Self.reachedTenthDay) { $0.donations.count > 0 }
    }

    var options: [any TipOption] {
        [MaxDisplayCount(2)]
    }
}
