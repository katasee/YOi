import SwiftUI

struct CabinetContent: View {
    let state: CabinetState
    let onOpenProfile: () -> Void
    let onOpenStats: () -> Void
    let onOpenBooking: () -> Void
    let onCopyLink: () -> Void
    let onOpenTile: (CabinetTile) -> Void

    @State private var viewportHeight: CGFloat = 0

    var body: some View {
        VStack(spacing: 0) {
            LargeTitleHeader(titleKey: "cabinet.title") {
                RoundIconButton(
                    systemImage: "person.crop.circle",
                    accessibilityLabel: "profile.action.open",
                    action: onOpenProfile
                )
            }

            ScrollViewReader { scroll in
                ScrollView {
                    VStack(spacing: CabinetMetrics.Spacing.cardSpacing) {
                        IncomeCard(
                            monthName: state.monthName,
                            income: state.income,
                            onOpen: onOpenStats
                        )

                        bookingCard

                        CabinetTileGrid(statuses: state.statuses, onOpen: onOpenTile)
                    }
                    .padding(.horizontal, CabinetMetrics.Spacing.horizontalPadding)
                    .padding(.top, CabinetMetrics.Spacing.contentTopPadding)
                    .padding(.bottom, CabinetMetrics.Spacing.contentBottomPadding)
                    .frame(minHeight: viewportHeight)
                }
                .scrollIndicators(.hidden)
                .scrollBounceBehavior(.basedOnSize)
                .onGeometryChange(for: CGFloat.self) { proxy in
                    proxy.size.height
                } action: { height in
                    viewportHeight = height
                }
                .environment(\.onboardingScroll, scroll)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.background)
    }

    @ViewBuilder
    private var bookingCard: some View {
        switch state.booking {
        case .off:
            BookingOffCard(onEnable: onOpenBooking)
        case .unknown:
            BookingOnCard(
                link: nil,
                statusText: nil,
                onOpen: onOpenBooking,
                onCopy: onCopyLink
            )
        case .on(let link, let statusText):
            BookingOnCard(
                link: link,
                statusText: statusText,
                onOpen: onOpenBooking,
                onCopy: onCopyLink
            )
        }
    }
}

#if DEBUG
#Preview {
    CabinetContent(
        state: CabinetPreviewData.working,
        onOpenProfile: {},
        onOpenStats: {},
        onOpenBooking: {},
        onCopyLink: {},
        onOpenTile: { _ in }
    )
}
#endif
