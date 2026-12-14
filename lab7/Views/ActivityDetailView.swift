import CoreData
import SwiftUI
import UIKit

struct ActivityDetailView: View {
    @ObservedObject var activity: ActivityItem

    @Environment(\.managedObjectContext) private var context
    @Environment(\.dismiss) private var dismiss

    @State private var showDeleteConfirmation = false
    @State private var showNotificationsAlert = false
    @State private var pendingDelete = false
    @State private var showingEdit = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header

                VStack(alignment: .leading, spacing: 12) {
                    Label(activity.kindValue.title, systemImage: activity.kindValue.icon)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.indigo)

                    Text(activity.title)
                        .font(.largeTitle.bold())

                    Label(activity.place, systemImage: "mappin.and.ellipse")
                        .foregroundStyle(.secondary)

                    Label(
                        AppDate.full(activity.date),
                        systemImage: "calendar"
                    )
                    .foregroundStyle(.secondary)

                    if !activity.details.isEmpty {
                        Text(activity.details)
                            .padding(.top, 4)
                    }
                }
                .padding(.horizontal)

                attendButton

                if activity.isAttended, activity.date > Date() {
                    Label("Напомним за час до начала", systemImage: "bell.badge")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal)
                        .transition(.opacity)
                }

                ratingView
                deleteButton
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Изменить") {
                    showingEdit = true
                }
            }
        }
        .sheet(isPresented: $showingEdit) {
            NewActivityView(activity: activity)
        }
        .onDisappear {
            guard pendingDelete else { return }
            deleteActivity()
        }
    }

    @ViewBuilder
    private var header: some View {
        if let name = activity.imageName,
           let image = UIImage(contentsOfFile: ImageStore.url(for: name).path) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity)
                .frame(height: 240)
                .clipped()
        } else {
            LinearGradient(
                colors: [.indigo, .purple.opacity(0.8)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .frame(height: 180)
            .overlay {
                Image(systemName: activity.kindValue.icon)
                    .font(.system(size: 54))
                    .foregroundStyle(.white)
            }
        }
    }

    private var attendButton: some View {
        Button {
            withAnimation(.snappy) {
                activity.isAttended.toggle()
            }
            PersistenceController.shared.save()

            if activity.isAttended {
                if activity.date > Date() {
                    scheduleReminder()
                }
            } else {
                Notifications.cancel(id: activity.id)
            }
        } label: {
            Label(
                activity.isAttended ? "Отменить участие" : "Участвую",
                systemImage: activity.isAttended ? "checkmark.circle.fill" : "plus.circle"
            )
            .font(.headline)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 6)
        }
        .buttonStyle(.borderedProminent)
        .tint(activity.isAttended ? .green : .indigo)
        .padding(.horizontal)
        .sensoryFeedback(.success, trigger: activity.isAttended)
        .alert("Уведомления отключены", isPresented: $showNotificationsAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Разрешите уведомления в настройках, чтобы получать напоминания.")
        }
    }

    private var ratingView: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Ваша оценка")
                    .font(.headline)

                Spacer()

                if activity.rating > 0 {
                    Text("\(activity.rating) из 5")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }

            HStack(spacing: 8) {
                ForEach(1...5, id: \.self) { value in
                    Button {
                        withAnimation(.snappy) {
                            activity.rating = activity.rating == Int16(value) ? 0 : Int16(value)
                        }
                        PersistenceController.shared.save()
                    } label: {
                        Image(systemName: Int(activity.rating) >= value ? "star.fill" : "star")
                            .font(.title2)
                            .foregroundStyle(Int(activity.rating) >= value ? Color.yellow : Color.gray)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Оценка \(value)")
                }

                Spacer()
            }
        }
        .padding(.horizontal)
        .sensoryFeedback(.selection, trigger: activity.rating)
    }

    private var deleteButton: some View {
        Button(role: .destructive) {
            showDeleteConfirmation = true
        } label: {
            Label("Удалить активность", systemImage: "trash")
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.bordered)
        .padding(.horizontal)
        .padding(.bottom, 30)
        .alert("Удалить активность?", isPresented: $showDeleteConfirmation) {
            Button("Удалить", role: .destructive) {
                pendingDelete = true
                dismiss()
            }
            Button("Отмена", role: .cancel) {}
        } message: {
            Text("Действие нельзя отменить.")
        }
    }

    private func scheduleReminder() {
        let id = activity.id
        let title = activity.title
        let place = activity.place
        let date = activity.date

        Task {
            let scheduled = await Notifications.schedule(
                id: id,
                title: title,
                place: place,
                date: date
            )

            if !scheduled {
                showNotificationsAlert = true
            } else if !activity.isAttended {
                Notifications.cancel(id: id)
            }
        }
    }

    private func deleteActivity() {
        Notifications.cancel(id: activity.id)
        ImageStore.delete(activity.imageName)
        context.delete(activity)
        PersistenceController.shared.save()
    }
}
