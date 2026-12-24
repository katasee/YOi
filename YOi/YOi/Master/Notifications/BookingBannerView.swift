import SwiftUI

struct BookingBannerView: View {
    private struct Countdown: Equatable {
        let banner: BookingBanner
        let isPaused: Bool
    }

    let banner: BookingBanner
    let onOpen: () -> Void
    let onDismiss: () -> Void

    @GestureState(resetTransaction: Transaction(animation: .snappy)) private var drag: CGFloat?

    private enum Layout {
        static let duration: Duration = .seconds(6)
        static let dismissDistance: CGFloat = 36
        static let shadowOpacity: Double = 0.18
        static let shadowRadius: CGFloat = 20
        static let shadowY: CGFloat = 12
    }

    var body: some View {
        VStack(spacing: BookingNotificationsMetrics.Spacing.grabberSpacing) {
            HStack(spacing: BookingNotificationsMetrics.Spacing.contentSpacing) {
                IconBadge(systemName: "bell")

                VStack(alignment: .leading, spacing: BookingNotificationsMetrics.Spacing.lineSpacing) {
                    Text(verbatim: banner.title)
                        .font(.elmsSans(.bold, BookingNotificationsMetrics.Size.bannerTitle))
                        .foregroundStyle(Color.ink)

                    ForEach(banner.details, id: \.self) { line in
                        Text(verbatim: line)
                            .font(.elmsSans(.regular, BookingNotificationsMetrics.Size.rowDetail))
                            .foregroundStyle(Color.textSecondary)
                    }
                }
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)

                Text(verbatim: banner.actionTitle)
                    .font(.elmsSans(.semiBold, BookingNotificationsMetrics.Size.bannerTitle))
                    .foregroundStyle(Color.wine)
                    .fixedSize()
            }

            Capsule()
                .fill(Color.stroke)
                .frame(
                    width: BookingNotificationsMetrics.Size.grabberWidth,
                    height: BookingNotificationsMetrics.Size.grabberHeight
                )
        }
        .cardSurface(
            padding: BookingNotificationsMetrics.Spacing.cardPadding,
            cornerRadius: BookingNotificationsMetrics.Size.bannerCornerRadius
        )
        .background {
            RoundedRectangle(cornerRadius: BookingNotificationsMetrics.Size.bannerCornerRadius)
                .fill(Color.card)
                .shadow(
                    color: Color.shadow.opacity(Layout.shadowOpacity),
                    radius: Layout.shadowRadius,
                    x: 0,
                    y: Layout.shadowY
                )
        }
        .contentShape(.rect)
        .onTapGesture(perform: onOpen)
        .gesture(swipe)
        .offset(y: drag ?? 0)
        .task(id: Countdown(banner: banner, isPaused: drag != nil), hideWhenTimeIsUp)
    }

    private var swipe: some Gesture {
        DragGesture()
            .updating($drag) { value, drag, _ in
                drag = min(value.translation.height, 0)
            }
            .onEnded { value in
                guard value.translation.height < -Layout.dismissDistance else { return }

                onDismiss()
            }
    }

    @MainActor
    @Sendable
    private func hideWhenTimeIsUp() async {
        guard drag == nil, (try? await Task.sleep(for: Layout.duration)) != nil else { return }

        onDismiss()
    }
}

#if DEBUG
#Preview {
    BookingBannerView(
        banner: .one(NotificationPreviewData.notifications(now: .now)[0]),
        onOpen: {},
        onDismiss: {}
    )
    .padding()
    .frame(maxHeight: .infinity, alignment: .top)
    .background(Color.background)
}
#endif
