import Foundation
import UserNotifications

final class NotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }
}

@MainActor
enum Notifications {
    static func schedule(id: UUID, title: String, place: String, date: Date) async -> Bool {
        let center = UNUserNotificationCenter.current()

        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound])
            guard granted else { return false }

            let content = UNMutableNotificationContent()
            content.title = "Скоро активность"
            content.body = "\(title) — \(place), \(AppDate.short(date))"
            content.sound = .default

            let fireDate = max(date.addingTimeInterval(-3600), Date().addingTimeInterval(60))
            let interval = max(60, fireDate.timeIntervalSinceNow)
            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: false)
            let request = UNNotificationRequest(
                identifier: id.uuidString,
                content: content,
                trigger: trigger
            )

            try await center.add(request)
            return true
        } catch {
            print("Не удалось запланировать уведомление: \(error)")
            return false
        }
    }

    static func cancel(id: UUID) {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: [id.uuidString])
    }
}
