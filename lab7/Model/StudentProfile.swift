import CoreData

@objc(StudentProfile)
final class StudentProfile: NSManagedObject {
    @NSManaged var name: String
    @NSManaged var faculty: String
    @NSManaged var group: String
    @NSManaged var course: Int16
}

extension StudentProfile {
    @nonobjc class func fetchRequest() -> NSFetchRequest<StudentProfile> {
        NSFetchRequest<StudentProfile>(entityName: "StudentProfile")
    }
}
