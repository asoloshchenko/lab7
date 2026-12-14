import CoreData
import SwiftUI

struct TimelineView: View {
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \ActivityItem.date, ascending: true)],
        animation: .default
    )
    private var activities: FetchedResults<ActivityItem>

    @State private var showingNewActivity = false

    private var upcoming: [ActivityItem] {
        activities.filter { $0.date >= Date() }
    }

    private var past: [ActivityItem] {
        activities
            .filter { $0.date < Date() }
            .sorted { $0.date > $1.date }
    }

    var body: some View {
        NavigationStack {
            Group {
                if activities.isEmpty {
                    ContentUnavailableView {
                        Label("Пока нет активностей", systemImage: "calendar.badge.plus")
                    } description: {
                        Text("Нажмите +, чтобы добавить первую.")
                    } actions: {
                        Button("Добавить") {
                            showingNewActivity = true
                        }
                        .buttonStyle(.borderedProminent)
                    }
                } else {
                    List {
                        if !upcoming.isEmpty {
                            Section("Ближайшие") {
                                ForEach(upcoming, id: \.objectID) { activity in
                                    link(for: activity)
                                }
                            }
                        }

                        if !past.isEmpty {
                            Section("Прошедшие") {
                                ForEach(past, id: \.objectID) { activity in
                                    link(for: activity)
                                }
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("Активности")
            .safeAreaInset(edge: .bottom, spacing: 0) {
                HStack {
                    Spacer()
                    AddActivityButton {
                        showingNewActivity = true
                    }
                }
                .padding(.trailing, 20)
                .padding(.bottom, 12)
            }
            .sheet(isPresented: $showingNewActivity) {
                NewActivityView()
            }
        }
    }

    private func link(for activity: ActivityItem) -> some View {
        NavigationLink {
            ActivityDetailView(activity: activity)
        } label: {
            ActivityRow(activity: activity)
        }
    }
}
