import SwiftUI

/// Captures the user's outward postcode before the main app flow begins.
struct SetupView: View {
    @Environment(\.accessibilityReduceMotion) private var accessibilityReduceMotion
    @State private var viewModel: SetupViewModel

    init(viewModel: SetupViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: RippleSpacing.xLarge) {
                VStack(alignment: .leading, spacing: RippleSpacing.medium) {
                    Text("Find the cleanest moment.")
                        .font(.largeTitle.weight(.semibold))
                        .foregroundStyle(RippleColor.primaryText)

                    Text("Enter your outward postcode to load NESO regional carbon forecasts for your area.")
                        .font(.title3)
                        .foregroundStyle(RippleColor.secondaryText)
                }

                VStack(alignment: .leading, spacing: RippleSpacing.medium) {
                    Text("Outward postcode")
                        .font(.headline)
                        .foregroundStyle(RippleColor.primaryText)

                    TextField("For example M1 or SW1A", text: $viewModel.postcode)
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled()
                        .keyboardType(.asciiCapable)
                        .textContentType(.postalCode)
                        .padding(.horizontal, RippleSpacing.medium)
                        .padding(.vertical, RippleSpacing.small)
                        .background(RippleColor.surface, in: RoundedRectangle(cornerRadius: RippleCornerRadius.medium))

                    Text(viewModel.helperText)
                        .font(.footnote)
                        .foregroundStyle(RippleColor.secondaryText)

                    if let errorMessage = viewModel.errorMessage {
                        Label(errorMessage, systemImage: "exclamationmark.triangle.fill")
                            .font(.footnote)
                            .foregroundStyle(RippleColor.warning)
                    }

                    Label(
                        accessibilityReduceMotion
                            ? "Reduced motion is already respected on this device."
                            : "Ripple keeps motion subtle and optional.",
                        systemImage: "figure.walk.motion"
                    )
                    .font(.footnote)
                    .foregroundStyle(RippleColor.secondaryText)
                }
            }
            .padding(.horizontal, RippleSpacing.screenMargin)
            .padding(.top, RippleSpacing.xLarge)
            .padding(.bottom, RippleSpacing.xLarge)
        }
        .background(RippleColor.screenBackground)
        .navigationTitle("Set Up")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            Button {
                Task {
                    await viewModel.submit()
                }
            } label: {
                HStack {
                    if viewModel.isSaving {
                        ProgressView()
                            .controlSize(.small)
                    }

                    Text(viewModel.isSaving ? "Checking Postcode" : "Continue")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                }
                .padding(.vertical, RippleSpacing.small)
            }
            .buttonStyle(.borderedProminent)
            .disabled(viewModel.canSubmit == false)
            .padding(.horizontal, RippleSpacing.screenMargin)
            .padding(.vertical, RippleSpacing.medium)
            .background(.bar)
        }
    }
}

#Preview("Setup") {
    NavigationStack {
        SetupView(viewModel: RipplePreviewSupport.setupViewModel())
    }
}
