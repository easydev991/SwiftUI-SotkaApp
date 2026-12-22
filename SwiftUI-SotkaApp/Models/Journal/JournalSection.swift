import Foundation
import SwiftUI

struct JournalSection: Identifiable, Hashable {
    let title: String
    let days: [Int]

    var id: String {
        "\(title)-\(days.first ?? 0)-\(days.last ?? 0)"
    }
}
