import SwiftUI

/// Creates or edits a saved flexible task.
struct TaskEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: TaskEditorViewModel

    init(viewModel: TaskEditorViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        Form {
            if viewModel.showsTemplatePicker {
                Section {
                    Picker("Template", selection: $viewModel.selectedPreset) {
                        Text("None")
                            .tag(Optional<TaskKind>.none)

                        ForEach(TaskKind.allCases) { preset in
                            Label(preset.defaultName, systemImage: preset.defaultIconSystemName)
                                .tag(Optional(preset))
                        }
                    }
                    .onChange(of: viewModel.selectedPreset) { _, newValue in
                        viewModel.applyPreset(newValue)
                    }
                } header: {
                    Text("Quick Start")
                } footer: {
                    Text(viewModel.templateFooterText)
                }
            }

            Section {
                TextField("Task name", text: $viewModel.name)
                    .textInputAutocapitalization(.words)
                    .autocorrectionDisabled()

                Picker("Icon", selection: $viewModel.iconSystemName) {
                    ForEach(TaskEditorViewModel.IconOption.allCases) { option in
                        Label(option.label, systemImage: option.rawValue)
                            .tag(option.rawValue)
                    }
                }

                Picker("Duration", selection: $viewModel.durationMinutes) {
                    ForEach(TaskEditorViewModel.durationOptions, id: \.self) { minutes in
                        Text(viewModel.durationLabel(for: minutes))
                            .tag(minutes)
                    }
                }
            } header: {
                Text("Task")
            } footer: {
                Text(viewModel.taskFooterText)
            }

            Section {
                Picker("Earliest start", selection: $viewModel.earliestStartHour) {
                    ForEach(TaskEditorViewModel.hourOptions, id: \.self) { hour in
                        Text(viewModel.hourLabel(for: hour))
                            .tag(hour)
                    }
                }

                Picker("Latest end", selection: $viewModel.latestEndHour) {
                    ForEach(TaskEditorViewModel.hourOptions, id: \.self) { hour in
                        Text(viewModel.hourLabel(for: hour))
                            .tag(hour)
                    }
                }
            } header: {
                Text("Allowed Hours")
            } footer: {
                Text(viewModel.allowedHoursFooterText)
            }

            Section {
                Toggle("Favorite task", isOn: $viewModel.isFavorite)
            } header: {
                Text("Preferences")
            } footer: {
                Text(viewModel.favoriteFooterText)
            }

            if let errorMessage = viewModel.errorMessage {
                Section {
                    Label(errorMessage, systemImage: "exclamationmark.triangle.fill")
                        .font(.footnote)
                        .foregroundStyle(RippleColor.warning)
                }
            }
        }
        .navigationTitle(viewModel.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(viewModel.saveButtonTitle) {
                    if viewModel.save() {
                        dismiss()
                    }
                }
                .disabled(viewModel.canSave == false)
            }
        }
    }
}

#Preview("Task Editor") {
    NavigationStack {
        TaskEditorView(viewModel: RipplePreviewSupport.taskEditorViewModel())
    }
}
