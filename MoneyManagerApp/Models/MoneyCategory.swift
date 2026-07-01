import Foundation
import SwiftData

@Model
final class MoneyCategory {
    var uid: String
    var name: String
    var kindRaw: String
    var icon: String
    var createdAt: Date

    var kind: CategoryKind {
        get { CategoryKind(rawValue: kindRaw) ?? .expense }
        set { kindRaw = newValue.rawValue }
    }

    init(name: String, kind: CategoryKind, icon: String = "tag") {
        self.uid = UUID().uuidString
        self.name = name
        self.kindRaw = kind.rawValue
        self.icon = icon
        self.createdAt = Date()
    }
}
