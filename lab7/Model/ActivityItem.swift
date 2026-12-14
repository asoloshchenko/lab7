import CoreData

@objc(ActivityItem)
final class ActivityItem: NSManagedObject {
    @NSManaged var id: UUID
    @NSManaged var title: String
    @NSManaged var kind: String
    @NSManaged var place: String
    @NSManaged var date: Date
    @NSManaged var details: String
    @NSManaged var imageName: String?
    @NSManaged var isAttended: Bool
    @NSManaged var rating: Int16
    @NSManaged var createdAt: Date
}

extension ActivityItem {
    @nonobjc class func fetchRequest() -> NSFetchRequest<ActivityItem> {
        NSFetchRequest<ActivityItem>(entityName: "ActivityItem")
    }
}
