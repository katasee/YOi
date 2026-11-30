import SwiftUI

struct EmailDivider: View {
    var body: some View {
        HStack(spacing: AuthMetrics.Spacing.dividerLabel) {
            line

            Text("auth.divider.email")
                .font(.elmsSans(.regular, AuthMetrics.FontSize.divider))
                .foregroundStyle(Color.textSecondary)

            line
        }
        .padding(.vertical, AuthMetrics.Spacing.dividerVertical)
    }

    private var line: some View {
        Rectangle()
            .fill(Color.hairline)
            .frame(height: AuthMetrics.Size.dividerLine)
    }
}

#Preview {
    EmailDivider()
        .padding()
        .background(Color.background)
}
