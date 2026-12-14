import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            TimelineView()
                .tabItem {
                    Label("Лента", systemImage: "list.bullet")
                }

            CalendarView()
                .tabItem {
                    Label("Календарь", systemImage: "calendar")
                }

            HistoryView()
                .tabItem {
                    Label("История", systemImage: "clock.arrow.circlepath")
                }

            ProfileView()
                .tabItem {
                    Label("Профиль", systemImage: "person.crop.circle")
                }
        }
        .tint(.indigo)
    }
}
