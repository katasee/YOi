import SwiftUI

struct PhotoReadingView: View {
    let model: ImportViewModel
    let onStop: () -> Void
    let onContinue: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            page

            VStack(alignment: .leading, spacing: ImportMetrics.Spacing.readingText) {
                status
                    .frame(minHeight: ImportMetrics.Size.statusHeight, alignment: .bottom)
                    .animation(ImportMetrics.countChange, value: model.readPagesCount)

                Text("setup.reading.subtitle")
                    .font(.elmsSans(.regular, ImportMetrics.FontSize.subtitle))
                    .foregroundStyle(SetupPalette.note)
                    .fixedSize(horizontal: false, vertical: true)

                SetupPrimaryButton(
                    titleKey: "setup.reading.action",
                    systemImage: "arrow.right",
                    isEnabled: model.hasReadAllPages,
                    action: onContinue
                )
            }
            .padding(.horizontal, SetupMetrics.Spacing.horizontalPadding)
            .padding(.bottom, SetupMetrics.Spacing.footerBottom)
        }
        .overlay(alignment: .topLeading) {
            stopButton
                .padding(.leading, SetupMetrics.Spacing.horizontalPadding)
                .padding(.top, SetupMetrics.Spacing.contentTop)
        }
        .setupBackground(.reading)
    }

    private var page: some View {
        Color.clear
            .overlay(alignment: .top) {
                if let shownPage {
                    Image(uiImage: shownPage.preview)
                        .resizable()
                        .scaledToFill()
                }
            }
            .clipShape(.rect(cornerRadius: ImportMetrics.Size.readingCorner))
            .overlay {
                if model.readingPage != nil {
                    ScanLine()
                }
            }
            .rotationEffect(ImportMetrics.pageTilt)
            .padding(.horizontal, ImportMetrics.Spacing.readingInset)
            .padding(.top, ImportMetrics.Spacing.readingTop)
            .mask {
                VStack(spacing: 0) {
                    Color.black

                    LinearGradient(
                        colors: [.black, .clear],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .frame(height: ImportMetrics.Size.readingFade)
                }
                .ignoresSafeArea()
            }
            .allowsHitTesting(false)
    }

    private var shownPage: PhotoPage? {
        model.readingPage ?? model.pages.last
    }

    private var countTitle: String {
        let count = model.readEntriesCount

        return String(localized: "setup.reading.count \(count)")
            .replacing(count.formatted(), with: "")
            .trimmingCharacters(in: .whitespaces)
    }

    @ViewBuilder
    private var status: some View {
        if model.readPagesCount > 0 {
            HStack(alignment: .bottom, spacing: ImportMetrics.Spacing.count) {
                Text(model.readEntriesCount, format: .number)
                    .font(.elmsSans(.bold, ImportMetrics.FontSize.count))
                    .tracking(ImportMetrics.FontSize.countTracking)
                    .foregroundStyle(SetupPalette.accent)
                    .contentTransition(.numericText())

                statusTitle(Text(verbatim: countTitle))
                    .padding(.bottom, ImportMetrics.Spacing.countBottom)
            }
        } else {
            statusTitle(Text("setup.reading.title"))
        }
    }

    private func statusTitle(_ text: Text) -> some View {
        text
            .font(.elmsSans(.semiBold, ImportMetrics.FontSize.readingTitle))
            .tracking(ImportMetrics.FontSize.readingTracking)
            .foregroundStyle(Color.ink)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var stopButton: some View {
        Button(action: onStop) {
            Image(systemName: "xmark")
                .font(.elmsSans(.semiBold, SetupMetrics.FontSize.back))
                .foregroundStyle(Color.ink)
                .frame(width: SetupMetrics.Size.backButton, height: SetupMetrics.Size.backButton)
                .raisedSurface(.circle)
                .contentShape(.circle)
        }
        .buttonStyle(PressableButtonStyle())
        .accessibilityLabel(Text("setup.reading.stop"))
    }
}

#if DEBUG
#Preview {
    PhotoReadingView(model: .sample, onStop: {}, onContinue: {})
        .preferredColorScheme(.dark)
}
#endif
