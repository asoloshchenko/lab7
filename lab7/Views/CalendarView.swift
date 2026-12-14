import CoreData
import SwiftUI

struct CalendarView: View {
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \ActivityItem.date, ascending: true)]
    )
    private var activities: FetchedResults<ActivityItem>

    @State private var month = Date()

    private let weekdays = ["Пн", "Вт", "Ср", "Чт", "Пт", "Сб", "Вс"]
    private let columns = Array(
        repeating: GridItem(.flexible(), spacing: 4),
        count: 7
    )

    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "ru_RU")
        calendar.firstWeekday = 2
        return calendar
    }

    private var monthStart: Date {
        calendar.date(from: calendar.dateComponents([.year, .month], from: month)) ?? month
    }

    private var eventCounts: [Date: Int] {
        Dictionary(grouping: activities, by: { calendar.startOfDay(for: $0.date) })
            .mapValues { $0.count }
    }

    private var days: [CalendarDay] {
        let start = monthStart
        let firstWeekday = calendar.component(.weekday, from: start)
        let leading = (firstWeekday - calendar.firstWeekday + 7) % 7
        let gridStart = calendar.date(byAdding: .day, value: -leading, to: start) ?? start

        return (0..<42).map { offset in
            let date = calendar.date(byAdding: .day, value: offset, to: gridStart) ?? gridStart

            return CalendarDay(
                date: date,
                isCurrentMonth: calendar.isDate(date, equalTo: start, toGranularity: .month),
                isToday: calendar.isDateInToday(date),
                eventCount: eventCounts[calendar.startOfDay(for: date)] ?? 0
            )
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    monthHeader
                    weekdayHeader

                    LazyVGrid(columns: columns, spacing: 8) {
                        ForEach(days) { day in
                            dayCell(day)
                        }
                    }

                    Text("Точки — события. Нажмите на день, чтобы посмотреть подробности.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.top, 8)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
            .navigationTitle("Календарь")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Сегодня") {
                        withAnimation(.snappy) {
                            month = Date()
                        }
                    }
                    .disabled(calendar.isDate(monthStart, equalTo: Date(), toGranularity: .month))
                }
            }
            .navigationDestination(for: Date.self) { date in
                DayActivitiesView(date: date)
            }
        }
    }

    private var monthHeader: some View {
        HStack {
            Button {
                shiftMonth(by: -1)
            } label: {
                Image(systemName: "chevron.left")
                    .font(.headline)
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel("Предыдущий месяц")

            Spacer()

            Text(AppDate.monthTitle(monthStart))
                .font(.title3.bold())

            Spacer()

            Button {
                shiftMonth(by: 1)
            } label: {
                Image(systemName: "chevron.right")
                    .font(.headline)
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel("Следующий месяц")
        }
        .buttonStyle(.plain)
    }

    private var weekdayHeader: some View {
        HStack(spacing: 4) {
            ForEach(weekdays, id: \.self) { weekday in
                Text(weekday)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
            }
        }
    }

    @ViewBuilder
    private func dayCell(_ day: CalendarDay) -> some View {
        if day.isCurrentMonth {
            NavigationLink(value: day.date) {
                DayCell(day: day, isCurrentMonth: true)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("\(AppDate.dayTitle(day.date)), событий: \(day.eventCount)")
        } else {
            DayCell(day: day, isCurrentMonth: false)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }

    private func shiftMonth(by value: Int) {
        withAnimation(.snappy) {
            month = calendar.date(byAdding: .month, value: value, to: monthStart) ?? monthStart
        }
    }
}

private struct CalendarDay: Identifiable {
    let date: Date
    let isCurrentMonth: Bool
    let isToday: Bool
    let eventCount: Int

    var id: Date { date }
}

private struct DayCell: View {
    let day: CalendarDay
    let isCurrentMonth: Bool

    private var dayNumber: String {
        "\(Calendar.current.component(.day, from: day.date))"
    }

    var body: some View {
        VStack(spacing: 4) {
            ZStack {
                if day.isToday, isCurrentMonth {
                    Circle()
                        .fill(Color.indigo)
                        .frame(width: 30, height: 30)
                }

                Text(dayNumber)
                    .font(.callout)
                    .fontWeight(day.isToday ? .semibold : .regular)
                    .foregroundStyle(numberColor)
            }
            .frame(height: 30)

            HStack(spacing: 3) {
                if isCurrentMonth {
                    ForEach(0..<min(day.eventCount, 3), id: \.self) { _ in
                        Circle()
                            .fill(Color.indigo)
                            .frame(width: 4, height: 4)
                    }
                }
            }
            .frame(height: 6)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 4)
    }

    private var numberColor: Color {
        if !isCurrentMonth {
            return Color.gray.opacity(0.45)
        }
        if day.isToday {
            return .white
        }
        return .primary
    }
}
