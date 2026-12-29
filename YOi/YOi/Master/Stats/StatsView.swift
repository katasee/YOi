import SwiftUI

struct StatsView: View {
    let viewModel: StatsViewModel

    @Environment(\.currency) private var currency

    var body: some View {
        VStack(spacing: 0) {
            monthRow

            content
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.background)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarRole(.editor)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("stats.title")
                    .font(.elmsSans(.semiBold, 17))
                    .foregroundStyle(Color.ink)
            }
        }
        .task {
            await viewModel.observeSlots()
        }
        .task {
            await viewModel.observeSummaries()
        }
        .task {
            await viewModel.refreshStats()
        }
    }

    private var monthRow: some View {
        MonthHeader(
            title: viewModel.monthTitle,
            canGoBack: viewModel.canGoBack,
            canGoForward: viewModel.canGoForward,
            onPrevious: viewModel.showPreviousMonth,
            onNext: viewModel.showNextMonth
        )
        .padding(.horizontal, StatsMetrics.Spacing.horizontalPadding)
        .padding(.top, StatsMetrics.Spacing.monthTopPadding)
    }

    private var content: some View {
        ScrollView {
            VStack(spacing: StatsMetrics.Spacing.cardSpacing) {
                if viewModel.hasFailed {
                    ListStatusOverlay(
                        hasLoaded: true,
                        isEmpty: true,
                        titleKey: "stats.loadFailed.title",
                        messageKey: "stats.loadFailed.message",
                        hasFailed: true
                    )
                } else if let stats = viewModel.stats(currency: currency) {
                    MonthStatsCards(stats: stats)
                } else {
                    ContentUnavailableView {
                        Text("stats.noData")
                            .font(.elmsSans(.bold, 18))
                            .foregroundStyle(Color.ink)
                    }
                }
            }
            .padding(.horizontal, StatsMetrics.Spacing.horizontalPadding)
            .padding(.top, StatsMetrics.Spacing.contentTopPadding)
            .padding(.bottom, StatsMetrics.Spacing.contentBottomPadding)
        }
        .scrollIndicators(.hidden)
        .overlay {
            if viewModel.hasLoaded == false {
                ProgressView()
                    .tint(Color.ink)
            }
        }
    }
}

#if DEBUG
#Preview {
    NavigationStack {
        StatsView(
            viewModel: StatsViewModel(
                slotRepository: FakeSlotRepository(slots: StatsPreviewData.slots),
                summaryRepository: FakeMonthlySummaryRepository(summaries: StatsPreviewData.summaries)
            )
        )
    }
}
#endif
