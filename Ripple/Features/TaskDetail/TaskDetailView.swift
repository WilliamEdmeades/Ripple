import SwiftUI

/// Shows one saved task with its best and fallback recommendation windows.
struct TaskDetailView: View {
    @State private var viewModel: TaskDetailViewModel
    let openTaskEditor: () -> Void

    init(
        viewModel: TaskDetailViewModel,
        openTaskEditor: @escaping () -> Void
    ) {
        _viewModel = State(initialValue: viewModel)
        self.openTaskEditor = openTaskEditor
    }

    var body: some View {
        Group {
            switch viewModel.state {
            case .loading:
                ContentUnavailableView {
                    Label("Loading task", systemImage: "clock")
                } description: {
                    Text("Ripple is checking the cleanest upcoming times for this task.")
                } actions: {
                    ProgressView()
                }
            case let .content(content):
                contentView(content: content, staleMessage: nil)
            case let .stale(content, message):
                contentView(content: content, staleMessage: message)
            case let .failure(failureState):
                ContentUnavailableView {
                    Label(failureState.title, systemImage: "wifi.exclamationmark")
                } description: {
                    Text(failureState.message)
                } actions: {
                    Button("Try Again") {
                        Task {
                            await viewModel.refresh(forceRemote: true)
                        }
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
        }
        .navigationTitle(navigationTitle)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.loadIfNeeded()
        }
        .onAppear {
            Task {
                await viewModel.refreshIfLoaded()
            }
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    openTaskEditor()
                } label: {
                    Label("Edit Task", systemImage: "square.and.pencil")
                }
                .labelStyle(.iconOnly)
            }
        }
    }

    private var navigationTitle: String {
        switch viewModel.state {
        case let .content(content):
            return content.taskName
        case let .stale(content, _):
            return content.taskName
        case .failure, .loading:
            return "Task"
        }
    }

    private func contentView(
        content: TaskDetailViewModel.TaskDetailContent,
        staleMessage: String?
    ) -> some View {
        List {
            if let staleMessage {
                Section {
                    Label(staleMessage, systemImage: "exclamationmark.triangle.fill")
                        .font(.callout)
                        .foregroundStyle(RippleColor.warning)
                }
            }

            Section {
                HStack(alignment: .top, spacing: RippleSpacing.medium) {
                    Image(systemName: content.iconSystemName)
                        .font(.title2.weight(.semibold))
                        .foregroundStyle(RippleColor.accent)
                        .frame(width: 32)

                    VStack(alignment: .leading, spacing: RippleSpacing.xxSmall) {
                        Text(content.taskName)
                            .font(.title2.weight(.semibold))

                        Text(content.scheduleLabel)
                            .font(.body)
                            .foregroundStyle(RippleColor.secondaryText)
                    }
                }

                LabeledContent("Region", value: content.regionName)
                LabeledContent("Forecast", value: content.lastUpdatedLabel)
            }

            Section("Best Window") {
                if let bestCard = content.bestCard {
                    RecommendationCardView(model: bestCard)
                        .rippleSweep(trigger: content.highlightDate)
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                } else {
                    Text("No suitable window appears in the current forecast.")
                        .foregroundStyle(RippleColor.secondaryText)
                }
            }

            if content.fallbackCards.isEmpty == false {
                Section("Other Good Times") {
                    ForEach(content.fallbackCards) { card in
                        RecommendationCardView(model: card)
                            .listRowInsets(EdgeInsets())
                            .listRowBackground(Color.clear)
                    }
                }
            }

            Section("Why Ripple Picked It") {
                Text(content.explanation)

                if let comparisonNote = content.comparisonNote {
                    Text(comparisonNote)
                        .foregroundStyle(RippleColor.secondaryText)
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(RippleColor.screenBackground)
        .refreshable {
            await viewModel.refresh(forceRemote: true)
        }
    }
}

#Preview("Task Detail") {
    NavigationStack {
        TaskDetailView(
            viewModel: RipplePreviewSupport.taskDetailViewModel(),
            openTaskEditor: {}
        )
    }
}
