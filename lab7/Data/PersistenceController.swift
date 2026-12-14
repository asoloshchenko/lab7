import CoreData

final class PersistenceController {
    static let shared = PersistenceController()

    let container: NSPersistentContainer

    private init() {
        container = NSPersistentContainer(name: "Activities")
        container.loadPersistentStores { _, error in
            if let error {
                fatalError("Не удалось открыть Core Data: \(error)")
            }
        }
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }

    func save() {
        let context = container.viewContext
        guard context.hasChanges else { return }

        do {
            try context.save()
        } catch {
            print("Ошибка сохранения Core Data: \(error)")
        }
    }

    private func add(
        title: String,
        kind: ActivityKind,
        place: String,
        date: Date,
        details: String,
        attended: Bool,
        rating: Int16,
        to context: NSManagedObjectContext
    ) {
        let activity = ActivityItem(context: context)
        activity.id = UUID()
        activity.title = title
        activity.kind = kind.rawValue
        activity.place = place
        activity.date = date
        activity.details = details
        activity.imageName = nil
        activity.isAttended = attended
        activity.rating = rating
        activity.createdAt = Date()
    }

    private func day(_ offset: Int, hour: Int, minute: Int = 0) -> Date {
        let calendar = Calendar.current
        let base = calendar.date(byAdding: .day, value: offset, to: Date()) ?? Date()
        return calendar.date(bySettingHour: hour, minute: minute, second: 0, of: base) ?? base
    }
}
