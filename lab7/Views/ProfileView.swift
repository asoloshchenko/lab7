import CoreData
import SwiftUI

struct ProfileView: View {
    @FetchRequest(sortDescriptors: [])
    private var profiles: FetchedResults<StudentProfile>

    @State private var name = ""
    @State private var faculty = ""
    @State private var group = ""
    @State private var course = 1
    @State private var loaded = false
    @State private var savedTrigger = 0

    var body: some View {
        NavigationStack {
            Form {
                if let profile = profiles.first {
                    Section {
                        HStack(spacing: 16) {
                            avatar

                            VStack(alignment: .leading, spacing: 4) {
                                Text(name.isEmpty ? "Имя" : name)
                                    .font(.headline)
                                Text(faculty.isEmpty ? "Факультет" : faculty)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.vertical, 4)
                    }

                    Section("Студент") {
                        LabeledContent("Имя") {
                            TextField("Имя", text: $name)
                                .multilineTextAlignment(.trailing)
                        }

                        LabeledContent("Факультет") {
                            TextField("Факультет", text: $faculty)
                                .multilineTextAlignment(.trailing)
                        }

                        LabeledContent("Группа") {
                            TextField("Группа", text: $group)
                                .multilineTextAlignment(.trailing)
                        }

                        Picker("Курс", selection: $course) {
                            ForEach(1...6, id: \.self) { value in
                                Text("\(value) курс").tag(value)
                            }
                        }
                    }

                    Section {
                        Button("Сохранить") {
                            save(profile)
                        }
                        .disabled(!hasChanges(profile) || name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    } footer: {
                        Text("Данные хранятся локально на устройстве.")
                    }
                } else {
                    ContentUnavailableView(
                        "Нет профиля",
                        systemImage: "person.crop.circle.badge.exclamationmark"
                    )
                }
            }
            .navigationTitle("Профиль")
            .onAppear(perform: load)
            .sensoryFeedback(.success, trigger: savedTrigger)
        }
    }

    private var avatar: some View {
        Circle()
            .fill(
                LinearGradient(
                    colors: [.indigo, .purple],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .frame(width: 64, height: 64)
            .overlay {
                Text(initials)
                    .font(.title2.bold())
                    .foregroundStyle(.white)
            }
    }

    private var initials: String {
        let letters = name
            .split(separator: " ")
            .prefix(2)
            .compactMap { $0.first }

        return letters.isEmpty ? "?" : String(letters).uppercased()
    }

    private func load() {
        guard !loaded, let profile = profiles.first else { return }

        name = profile.name
        faculty = profile.faculty
        group = profile.group
        course = Int(profile.course)
        loaded = true
    }

    private func hasChanges(_ profile: StudentProfile) -> Bool {
        let newName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let newFaculty = faculty.trimmingCharacters(in: .whitespacesAndNewlines)
        let newGroup = group.trimmingCharacters(in: .whitespacesAndNewlines)

        return newName != profile.name
            || newFaculty != profile.faculty
            || newGroup != profile.group
            || course != Int(profile.course)
    }

    private func save(_ profile: StudentProfile) {
        profile.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        profile.faculty = faculty.trimmingCharacters(in: .whitespacesAndNewlines)
        profile.group = group.trimmingCharacters(in: .whitespacesAndNewlines)
        profile.course = Int16(course)

        PersistenceController.shared.save()
        savedTrigger += 1
    }
}
