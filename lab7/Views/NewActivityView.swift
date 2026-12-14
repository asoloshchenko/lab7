import CoreData
import PhotosUI
import SwiftUI
import UIKit

struct NewActivityView: View {
    @Environment(\.managedObjectContext) private var context
    @Environment(\.dismiss) private var dismiss

    let activity: ActivityItem?
    private let originalImageName: String?

    @State private var title: String
    @State private var kind: ActivityKind
    @State private var place: String
    @State private var date: Date
    @State private var details: String
    @State private var imageName: String?
    @State private var pickerItem: PhotosPickerItem?
    @State private var imageData: Data?
    @State private var errorMessage: String?
    @State private var isSaving = false

    init(activity: ActivityItem? = nil, initialDate: Date? = nil) {
        self.activity = activity
        originalImageName = activity?.imageName

        let fallbackDate = Date().addingTimeInterval(3600)
        let proposedDate = activity?.date ?? initialDate ?? fallbackDate
        let resolvedDate = activity == nil && proposedDate < Date() ? fallbackDate : proposedDate

        _title = State(initialValue: activity?.title ?? "")
        _kind = State(initialValue: activity?.kindValue ?? .lecture)
        _place = State(initialValue: activity?.place ?? "")
        _date = State(initialValue: resolvedDate)
        _details = State(initialValue: activity?.details ?? "")
        _imageName = State(initialValue: activity?.imageName)
        _pickerItem = State(initialValue: nil)
        _imageData = State(initialValue: nil)
        _errorMessage = State(initialValue: nil)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Основное") {
                    TextField("Название", text: $title)

                    Picker("Тип", selection: $kind) {
                        ForEach(ActivityKind.allCases) { kind in
                            Label(kind.title, systemImage: kind.icon)
                                .tag(kind)
                        }
                    }

                    TextField("Место", text: $place)

                    if activity == nil {
                        DatePicker(
                            "Дата и время",
                            selection: $date,
                            in: Date()...
                        )
                    } else {
                        DatePicker("Дата и время", selection: $date)
                    }
                }

                Section("Описание") {
                    TextField("Детали", text: $details, axis: .vertical)
                        .lineLimit(3...6)
                }

                Section("Фото") {
                    PhotosPicker(selection: $pickerItem, matching: .images) {
                        if let image = previewImage {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFill()
                                .frame(maxWidth: .infinity)
                                .frame(height: 180)
                                .clipped()
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        } else {
                            Label("Выбрать фото", systemImage: "photo")
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                        }
                    }

                    if imageData != nil || imageName != nil {
                        Button("Убрать фото", role: .destructive) {
                            imageData = nil
                            imageName = nil
                            pickerItem = nil
                        }
                    }
                }
            }
            .navigationTitle(activity == nil ? "Новая" : "Изменить")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Сохранить") {
                        save()
                    }
                    .disabled(!canSave)
                }
            }
            .onChange(of: pickerItem) { _, newItem in
                Task {
                    if let data = try? await newItem?.loadTransferable(type: Data.self) {
                        imageData = data
                    }
                }
            }
            .alert(
                "Ошибка",
                isPresented: Binding(
                    get: { errorMessage != nil },
                    set: { if !$0 { errorMessage = nil } }
                )
            ) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage ?? "")
            }
        }
    }

    private var previewImage: UIImage? {
        if let imageData,
           let image = UIImage(data: imageData) {
            return image
        }

        guard let imageName else { return nil }
        return UIImage(contentsOfFile: ImageStore.url(for: imageName).path)
    }

    private var canSave: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !place.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !isSaving
    }

    private func save() {
        isSaving = true

        do {
            var finalImageName = imageName

            if let imageData {
                finalImageName = try ImageStore.save(imageData)
            }

            if let originalImageName,
               originalImageName != finalImageName {
                ImageStore.delete(originalImageName)
            }

            if let activity {
                update(activity, imageName: finalImageName)
            } else {
                let activity = ActivityItem(context: context)
                activity.id = UUID()
                activity.isAttended = false
                activity.rating = 0
                activity.createdAt = Date()
                update(activity, imageName: finalImageName)
            }

            PersistenceController.shared.save()

            if let activity, activity.isAttended {
                Notifications.cancel(id: activity.id)

                if activity.date > Date() {
                    let id = activity.id
                    let title = activity.title
                    let place = activity.place
                    let date = activity.date

                    Task {
                        _ = await Notifications.schedule(
                            id: id,
                            title: title,
                            place: place,
                            date: date
                        )
                    }
                }
            }

            dismiss()
        } catch {
            errorMessage = error.localizedDescription
            isSaving = false
        }
    }

    private func update(_ activity: ActivityItem, imageName: String?) {
        activity.title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        activity.kind = kind.rawValue
        activity.place = place.trimmingCharacters(in: .whitespacesAndNewlines)
        activity.date = date
        activity.details = details.trimmingCharacters(in: .whitespacesAndNewlines)
        activity.imageName = imageName
    }
}
