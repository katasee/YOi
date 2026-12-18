import SwiftUI

struct MorningDigestSection: View {
    @Environment(\.openURL) private var openURL
    @Environment(MorningDigest.self) private var digest
    @State private var isEnabled = false
    @State private var time = MorningDigest.defaultTime
    @State private var showsWheel: Bool

    init(showsWheel: Bool = false) {
        _showsWheel = State(initialValue: showsWheel)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: ProfileMetrics.Spacing.sectionLabelSpacing) {
            SectionLabel(titleKey: "profile.section.notifications")

            VStack(spacing: 0) {
                toggleRow

                if isEnabled {
                    divider
                    timeRow

                    if showsWheel {
                        TimeWheel(time: $time, hours: 0...23)
                    }
                }
            }
            .padding(.horizontal, ProfileMetrics.Spacing.cardPadding)
            .padding(.vertical, ProfileMetrics.Spacing.listVerticalPadding)
            .cardSurface(padding: 0, cornerRadius: ProfileMetrics.Size.cardCornerRadius)

            if digest.isDenied {
                deniedNotice
            }

            Text("profile.digest.footer")
                .font(.elmsSans(.regular, NotificationsMetrics.Size.footer))
                .foregroundStyle(Color.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, ProfileMetrics.Spacing.cardPadding)
        }
        .animation(.default, value: isEnabled)
        .animation(.default, value: showsWheel)
        .onAppear(perform: loadSettings)
        .onChange(of: isEnabled) { _, isOn in
            switchDigest(isOn)
        }
        .onChange(of: digest.isEnabled) { _, isOn in
            isEnabled = isOn
        }
        .onChange(of: time) { _, time in
            guard time != digest.time else { return }

            digest.setTime(time)
        }
    }

    private var toggleRow: some View {
        Toggle(isOn: $isEnabled) {
            Text("profile.digest.toggle")
                .font(.elmsSans(.semiBold, NotificationsMetrics.Size.rowTitle))
                .foregroundStyle(Color.ink)
        }
        .tint(Color.primaryFill)
        .frame(minHeight: ProfileMetrics.Size.rowMinHeight)
    }

    private var timeRow: some View {
        Button(action: toggleWheel) {
            HStack(spacing: ProfileMetrics.Spacing.rowSpacing) {
                Text("profile.digest.time")
                    .font(.elmsSans(.semiBold, NotificationsMetrics.Size.rowTitle))
                    .foregroundStyle(Color.ink)

                Spacer(minLength: 0)

                Text(verbatim: DateFormat.displayTime(DateFormat.storageTime(minutesOfDay: time.minutesOfDay)))
                    .font(.elmsSans(.medium, NotificationsMetrics.Size.value))
                    .foregroundStyle(showsWheel ? Color.accentColor : Color.textSecondary)
            }
            .frame(minHeight: ProfileMetrics.Size.rowMinHeight)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }

    private var deniedNotice: some View {
        HStack(alignment: .firstTextBaseline, spacing: NotificationsMetrics.Spacing.deniedSpacing) {
            Image(systemName: "bell.slash")
                .font(.elmsSans(.semiBold, NotificationsMetrics.Size.deniedIcon))
                .foregroundStyle(Color.destructive)

            VStack(alignment: .leading, spacing: NotificationsMetrics.Spacing.deniedSpacing) {
                Text("profile.digest.denied")
                    .font(.elmsSans(.regular, NotificationsMetrics.Size.footer))
                    .foregroundStyle(Color.ink)
                    .fixedSize(horizontal: false, vertical: true)

                Button("profile.digest.openSettings", action: openSettings)
                    .font(.elmsSans(.semiBold, NotificationsMetrics.Size.footer))
                    .foregroundStyle(Color.accentColor)
            }

            Spacer(minLength: 0)
        }
        .padding(NotificationsMetrics.Spacing.deniedPadding)
        .background(Color.destructiveSoft, in: .rect(cornerRadius: ProfileMetrics.Size.cardCornerRadius))
    }

    private var divider: some View {
        Color.hairline
            .frame(height: ProfileMetrics.Size.dividerHeight)
    }

    private func loadSettings() {
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            isEnabled = digest.isEnabled
            time = digest.time
        }
    }

    private func switchDigest(_ isOn: Bool) {
        guard isOn != digest.isEnabled else { return }

        guard isOn else {
            digest.disable()
            return
        }

        Task { @MainActor in
            await digest.enable()
            isEnabled = digest.isEnabled
        }
    }

    private func toggleWheel() {
        showsWheel.toggle()
    }

    private func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            openURL(url)
        }
    }
}

#if DEBUG
#Preview {
    let digest = MorningDigest(
        scheduler: FakeNotificationScheduler(access: .granted),
        slotRepository: FakeSlotRepository(),
        eventRepository: FakeEventRepository(),
        clientRepository: FakeClientRepository()
    )

    MorningDigestSection(showsWheel: true)
        .environment(digest)
        .task { await digest.enable() }
        .padding()
        .frame(maxHeight: .infinity, alignment: .top)
        .background(Color.background)
}
#endif
