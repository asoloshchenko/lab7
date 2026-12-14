import CoreData
import SwiftUI

struct DayActivitiesView: View {
    let date: Date

    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \ActivityItem.date, ascending: true)]
    )
    private var activities: FetchedResults<ActivityItem>

    @State private var showingNewActivity = false

    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "ru_RU")
        calendar.firstWeekday = 2
        return calendar
    }

    private var dayActivities: [ActivityItem] {
        activities.filter { calendar.isDate($0.date, inSameDayAs: date) }
    }

    private var canAdd: Bool {
        calendar.startOfDay(for: date) >= calendar.startOfDay(for: Date())
    }

    private var newActivityDate: Date {
        let dayStart = calendar.startOfDay(for: date)

        if calendar.isDateInToday(date) {
            let now = Date()
            var components = calendar.dateComponents([.year, .month, .day, .hour], from: now)
            components.hour = (components.hour ?? 0) + 1
            components.minute = 0
            components.second = 0

            var candidate = calendar.date(from: components) ?? now.addingTimeInterval(3600)
            if candidate <= now {
                candidate = now.addingTimeInterval(3600)
            }

            let nextDay = calendar.date(byAdding: .day, value: 1, to: dayStart) ?? dayStart
            let endOfDay = nextDay.addingTimeInterval(-1)

            return min(candidate, endOfDay)
        }

        return calendar.date(bySettingHour: 10, minute: 0, second: 0, of: dayStart) ?? dayStart
    }

    var body: some View {
        Group {
            if dayActivities.isEmpty {
                emptyState
            } else {
                List {
                    ForEach(dayActivities, id: \.objectID) { activity in
                        NavigationLink {
                            ActivityDetailView(activity: activity)
                        } label: {
                            ActivityRow(
                                activity: activity,
                                showsDate: false,
                                showsDetails: true
                            )
                        }
                    }
                }
                .listStyle(.insetGrouped)
            }
        }
        .navigationTitle(AppDate.dayTitle(date))
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if canAdd {
                HStack {
                    Spacer()
                    AddActivityButton {
                        showingNewActivity = true
                    }
                }
                .padding(.trailing, 20)
                .padding(.bottom, 12)
            }
        }
        .sheet(isPresented: $showingNewActivity) {
            NewActivityView(initialDate: newActivityDate)
        }
    }

    private var emptyState: some View {
        ContentUnavailableView {
            Label("На этот день событий нет", systemImage: "calendar")
        } description: {
            Text(
                canAdd
                    ? "Нажмите +, чтобы добавить событие."
                    : "В этот день событий не было."
            )
        }
    }
}
