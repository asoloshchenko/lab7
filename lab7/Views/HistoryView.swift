import CoreData
import SwiftUI

struct HistoryView: View {
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \ActivityItem.date, ascending: false)],
        predicate: NSPredicate(format: "isAttended == YES"),
        animation: .default
    )
    private var attended: FetchedResults<ActivityItem>

    private var past: [ActivityItem] {
        attended.filter { $0.date <= Date() }
    }

    var body: some View {
        NavigationStack {
            Group {
                if past.isEmpty {
                    ContentUnavailableView {
                        Label("История пуста", systemImage: "clock")
                    }
                } else {
                    List {
                        Section("Прошедшие") {
                            ForEach(past, id: \.objectID) { activity in
                                NavigationLink {
                                    ActivityDetailView(activity: activity)
                                } label: {
                                    ActivityRow(activity: activity)
                                }
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("История")
        }
    }
}
