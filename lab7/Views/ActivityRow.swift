import SwiftUI

struct ActivityRow: View {
    @ObservedObject var activity: ActivityItem
    var showsDate = true
    var showsDetails = false

    var body: some View {
        HStack(spacing: 12) {
            thumbnail

            VStack(alignment: .leading, spacing: 4) {
                Text(activity.title)
                    .font(.headline)
                    .lineLimit(2)

                Text("\(showsDate ? AppDate.short(activity.date) : AppDate.time(activity.date)) · \(activity.place)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)

                if showsDetails, !activity.details.isEmpty {
                    Text(activity.details)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }

            Spacer(minLength: 0)

            if activity.isAttended {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
                    .symbolEffect(.bounce, value: activity.isAttended)
                    .accessibilityLabel("Вы участвуете")
            }
        }
        .padding(.vertical, 4)
    }

    private var thumbnail: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(Color.indigo.opacity(0.12))
            .frame(width: 56, height: 56)
            .overlay {
                Image(systemName: activity.kindValue.icon)
                    .font(.title3)
                    .foregroundStyle(.indigo)
            }
    }
}
