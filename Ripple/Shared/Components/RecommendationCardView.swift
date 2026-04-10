import SwiftUI

/// A compact card used to present a recommendation window in the app.
struct RecommendationCardView: View {
    let model: RecommendationCardModel

    var body: some View {
        VStack(alignment: .leading, spacing: RippleSpacing.medium) {
            HStack(alignment: .top, spacing: RippleSpacing.small) {
                Image(systemName: model.symbolName)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(model.isEmphasized ? RippleColor.accent : RippleColor.secondaryText)
                    .frame(width: 28, alignment: .leading)

                VStack(alignment: .leading, spacing: RippleSpacing.xxSmall) {
                    Text(model.overline)
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(RippleColor.secondaryText)

                    Text(model.title)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(RippleColor.primaryText)

                    Text(model.subtitle)
                        .font(.body)
                        .foregroundStyle(RippleColor.primaryText)
                }
            }

            if let detail = model.detail {
                Text(detail)
                    .font(.callout)
                    .foregroundStyle(RippleColor.secondaryText)
            }

            if let footnote = model.footnote {
                Text(footnote)
                    .font(.footnote)
                    .foregroundStyle(RippleColor.secondaryText)
            }
        }
        .padding(RippleSpacing.large)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RippleColor.surface, in: RoundedRectangle(cornerRadius: RippleCornerRadius.large))
        .overlay {
            RoundedRectangle(cornerRadius: RippleCornerRadius.large)
                .stroke(RippleColor.border.opacity(0.18), lineWidth: 1)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(model.accessibilityLabel)
    }
}

/// The text shown inside a recommendation card.
struct RecommendationCardModel: Identifiable, Hashable, Sendable {
    let id: String
    let overline: String
    let title: String
    let subtitle: String
    let detail: String?
    let footnote: String?
    let symbolName: String
    let accessibilityLabel: String
    let isEmphasized: Bool
}
