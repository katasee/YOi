import SwiftUI

struct BookingPushCard: View {
    @Environment(BookingPushSetting.self) private var setting
    @State private var isOn = false

    var body: some View {
        VStack(alignment: .leading, spacing: OnlineBookingMetrics.Spacing.labelSpacing) {
            Toggle(isOn: $isOn) {
                Text("onlineBooking.push.toggle")
                    .font(.elmsSans(.semiBold, OnlineBookingMetrics.Size.title))
                    .foregroundStyle(Color.ink)
            }
            .tint(Color.primaryFill)
            .disabled(setting.isSwitching)
            .frame(minHeight: OnlineBookingMetrics.Size.rowMinHeight)
            .padding(.horizontal, OnlineBookingMetrics.Spacing.cardPadding)
            .padding(.vertical, OnlineBookingMetrics.Spacing.toggleVerticalPadding)
            .cardSurface(padding: 0, cornerRadius: OnlineBookingMetrics.Size.cardCornerRadius)

            if setting.isDenied {
                NotificationsDeniedNotice(textKey: "onlineBooking.push.denied")
            }

            BookingFootnote(textKey: "onlineBooking.push.footer")
        }
        .animation(.default, value: setting.isDenied)
        .onAppear(perform: showSetting)
        .onChange(of: isOn) { _, isOn in
            switchPush(isOn)
        }
        .onChange(of: setting.isOn, showSetting)
    }

    private func showSetting() {
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            isOn = setting.isOn
        }
    }

    private func switchPush(_ isOn: Bool) {
        guard isOn != setting.isOn else { return }

        Task { @MainActor in
            if isOn {
                await setting.enable()
            } else {
                await setting.disable()
            }

            self.isOn = setting.isOn
        }
    }
}

#if DEBUG
#Preview {
    let setting = OnlineBookingPreviewData.pushSetting(access: .denied)

    BookingPushCard()
        .environment(setting)
        .task { await setting.enable() }
        .padding()
        .frame(maxHeight: .infinity, alignment: .top)
        .background(Color.background)
}
#endif
