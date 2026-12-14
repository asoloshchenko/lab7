import Foundation

enum ActivityKind: String, CaseIterable, Identifiable {
    case lecture
    case workshop
    case gathering

    var id: String { rawValue }

    var title: String {
        switch self {
        case .lecture: "Лекция"
        case .workshop: "Воркшоп"
        case .gathering: "Встреча"
        }
    }

    var icon: String {
        switch self {
        case .lecture: "book.closed"
        case .workshop: "hammer"
        case .gathering: "person.3"
        }
    }
}

extension ActivityItem {
    var kindValue: ActivityKind {
        get { ActivityKind(rawValue: kind) ?? .lecture }
        set { kind = newValue.rawValue }
    }
}
