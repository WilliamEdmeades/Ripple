import SwiftUI

/// Shows Ripple's small settings and trust notes.
struct SettingsView: View {
    @State private var viewModel: SettingsViewModel

    init(viewModel: SettingsViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        Group {
            switch viewModel.state {
            case .loading:
                ContentUnavailableView {
                    Label("Loading settings", systemImage: "gearshape")
                } description: {
                    Text("Ripple is loading the small set of settings stored on this device.")
                } actions: {
                    ProgressView()
                }
            case let .failure(title, message):
                ContentUnavailableView {
                    Label(title, systemImage: "gearshape.2")
                } description: {
                    Text(message)
                }
            case .ready:
                Form {
                    Section {
                        TextField("Outward postcode", text: $viewModel.postcode)
                            .textInputAutocapitalization(.characters)
                            .autocorrectionDisabled()
                            .keyboardType(.asciiCapable)
                            .textContentType(.postalCode)

                        LabeledContent("Region", value: viewModel.regionName)

                        Button("Update Postcode") {
                            Task {
                                await viewModel.savePostcode()
                            }
                        }
                        .disabled(viewModel.canSavePostcode == false)
                    } header: {
                        Text("Location")
                    } footer: {
                        Text("Ripple uses your outward postcode to match NESO regional forecasts.")
                    }

                    Section {
                        LabeledContent("Forecast source", value: "NESO Carbon Intensity API")
                        Text("Regional forecast data comes from NESO. Ripple only stores a small local cache so the app can recover gracefully when the network drops.")
                            .foregroundStyle(RippleColor.secondaryText)
                    } header: {
                        Text("Source")
                    }

                    Section {
                        Text("Ripple stores your postcode, saved tasks, and forecast cache on this device. There are no accounts, no cloud sync, and no third-party analytics.")
                            .foregroundStyle(RippleColor.secondaryText)
                    } header: {
                        Text("Privacy")
                    }

                    Section {
                        Button {
                            Task {
                                await viewModel.refreshForecast()
                            }
                        } label: {
                            if viewModel.isRefreshing {
                                Label("Refreshing Forecast", systemImage: "arrow.clockwise")
                            } else {
                                Label("Refresh Forecast", systemImage: "arrow.clockwise")
                            }
                        }
                        .disabled(viewModel.canRefresh == false)

                        if let infoMessage = viewModel.infoMessage {
                            Label(infoMessage, systemImage: "checkmark.circle.fill")
                                .font(.footnote)
                                .foregroundStyle(RippleColor.success)
                        }

                        if let errorMessage = viewModel.errorMessage {
                            Label(errorMessage, systemImage: "exclamationmark.triangle.fill")
                                .font(.footnote)
                                .foregroundStyle(RippleColor.warning)
                        }
                    } header: {
                        Text("Refresh")
                    }

                    Section {
                        Text("Ripple helps everyday household choices line up with cleaner electricity, turning a regional forecast into one calm, practical decision at a time.")
                            .foregroundStyle(RippleColor.secondaryText)
                    } header: {
                        Text("About Ripple")
                    }
                }
            }
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            viewModel.loadIfNeeded()
        }
        .onAppear {
            viewModel.refreshIfLoaded()
        }
    }
}

#Preview("Settings") {
    NavigationStack {
        SettingsView(viewModel: RipplePreviewSupport.settingsViewModel())
    }
}
