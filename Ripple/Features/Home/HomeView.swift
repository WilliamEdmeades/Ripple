import SwiftUI

/// Shows the favorite task recommendation and the rest of the saved tasks.
struct HomeView: View {
    @State private var viewModel: HomeViewModel
    let openTaskDetail: (UUID) -> Void
    let openTaskEditor: () -> Void
    let openSettings: () -> Void

    init(
        viewModel: HomeViewModel,
        openTaskDetail: @escaping (UUID) -> Void,
        openTaskEditor: @escaping () -> Void,
        openSettings: @escaping () -> Void
    ) {
        _viewModel = State(initialValue: viewModel)
        self.openTaskDetail = openTaskDetail
        self.openTaskEditor = openTaskEditor
        self.openSettings = openSettings
    }

    var body: some View {
        Group {
            switch viewModel.state {
            case .loading:
                loadingView
            case let .content(content):
                contentView(content: content, staleMessage: nil)
            case let .stale(content, message):
                contentView(content: content, staleMessage: message)
            case let .empty(emptyState):
                ContentUnavailableView {
                    Label(emptyState.title, systemImage: "checklist")
                } description: {
                    Text(emptyState.message)
                } actions: {
                    Button("Add Task", action: openTaskEditor)
                        .buttonStyle(.borderedProminent)
                }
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
        .navigationTitle("Ripple")
        .navigationBarTitleDisplayMode(.large)
        .task {
            await viewModel.loadIfNeeded()
        }
        .onAppear {
            Task {
                await viewModel.refreshIfLoaded()
            }
        }
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    openSettings()
                } label: {
                    Label("Settings", systemImage: "gearshape")
                }
                .labelStyle(.iconOnly)
            }

            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    openTaskEditor()
                } label: {
                    Label("Add Task", systemImage: "plus")
                }
                .labelStyle(.iconOnly)
            }
        }
    }

    private var loadingView: some View {
        ContentUnavailableView {
            Label("Loading forecast", systemImage: "bolt.horizontal.circle")
        } description: {
            Text("Ripple is checking the next 48 hours for the cleanest available windows.")
        } actions: {
            ProgressView()
        }
    }

    private func contentView(
        content: HomeViewModel.HomeContent,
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
                Button {
                    openTaskDetail(content.heroTaskID)
                } label: {
                    RecommendationCardView(model: content.heroCard)
                        .rippleSweep(trigger: content.highlightDate)
                }
                .buttonStyle(.plain)
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
            } footer: {
                Text(content.heroExplanation)
            }

            if content.rows.isEmpty == false {
                Section("Saved Tasks") {
                    ForEach(content.rows) { row in
                        Button {
                            openTaskDetail(row.id)
                        } label: {
                            HStack(alignment: .top, spacing: RippleSpacing.medium) {
                                Image(systemName: row.symbolName)
                                    .font(.title3)
                                    .foregroundStyle(RippleColor.accent)
                                    .frame(width: 28)

                                VStack(alignment: .leading, spacing: RippleSpacing.xxSmall) {
                                    HStack(spacing: RippleSpacing.xSmall) {
                                        Text(row.title)
                                            .font(.headline)
                                            .foregroundStyle(RippleColor.primaryText)

                                        if row.isFavorite {
                                            Label("Favorite", systemImage: "star.fill")
                                                .font(.caption)
                                                .labelStyle(.iconOnly)
                                                .foregroundStyle(RippleColor.warning)
                                                .accessibilityHidden(true)
                                        }
                                    }

                                    Text(row.subtitle)
                                        .font(.body)
                                        .foregroundStyle(RippleColor.primaryText)

                                    Text(row.detail)
                                        .font(.callout)
                                        .foregroundStyle(RippleColor.secondaryText)
                                }

                                Spacer(minLength: RippleSpacing.small)

                                Image(systemName: "chevron.right")
                                    .font(.footnote.weight(.semibold))
                                    .foregroundStyle(.tertiary)
                            }
                            .padding(.vertical, RippleSpacing.xxxSmall)
                            .accessibilityElement(children: .ignore)
                            .accessibilityLabel(row.accessibilityLabel)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            Section {
                LabeledContent("Region", value: content.regionName)
                LabeledContent("Forecast", value: content.lastUpdatedLabel)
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

#Preview("Home") {
    NavigationStack {
        HomeView(
            viewModel: RipplePreviewSupport.homeViewModel(),
            openTaskDetail: { _ in },
            openTaskEditor: {},
            openSettings: {}
        )
    }
}
