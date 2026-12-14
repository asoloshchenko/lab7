import CoreData
import SwiftUI
import UserNotifications

@main
struct MyApp: App {
    private let persistence = PersistenceController.shared
    private let notificationDelegate = NotificationDelegate()

    init() {
        UNUserNotificationCenter.current().delegate = notificationDelegate
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistence.container.viewContext)
                .environment(\.locale, Locale(identifier: "ru_RU"))
        }
    }
}
