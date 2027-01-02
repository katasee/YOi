import SwiftUI

private struct PhotoPageTile: View {
    let page: PhotoPage
    let onRemove: () -> Void

    var body: some View {
        Color.clear
            .aspectRatio(ImportMetrics.Size.pageAspect, contentMode: .fit)
            .overlay {
                Image(uiImage: page.preview)
                    .resizable()
                    .scaledToFill()
                    .allowsHitTesting(false)
            }
            .clipShape(.rect(cornerRadius: ImportMetrics.Size.pageCorner))
            .overlay(alignment: .topTrailing) {
                Button(action: onRemove) {
                    Image(systemName: "xmark")
                        .font(.elmsSans(.semiBold, ImportMetrics.FontSize.remove))
                        .foregroundStyle(Color.ink)
                        .frame(width: ImportMetrics.Size.remove, height: ImportMetrics.Size.remove)
                        .raisedSurface(.circle)
                        .frame(width: ImportMetrics.Size.removeTap, height: ImportMetrics.Size.removeTap)
                        .contentShape(.rect)
                }
                .buttonStyle(PressableButtonStyle())
                .accessibilityLabel(Text("setup.photo.remove"))
                .padding(ImportMetrics.Spacing.removeInset)
            }
    }
}

struct PhotoPages: View {
    let pages: [PhotoPage]
    let isAdding: Bool
    let onRemove: (PhotoPage.ID) -> Void

    var body: some View {
        LazyVGrid(columns: ImportMetrics.pageColumns, spacing: ImportMetrics.Spacing.pages) {
            ForEach(pages) { page in
                PhotoPageTile(page: page, onRemove: { onRemove(page.id) })
            }

            if isAdding {
                Color.clear
                    .aspectRatio(ImportMetrics.Size.pageAspect, contentMode: .fit)
                    .overlay {
                        ProgressView()
                    }
                    .importCard(cornerRadius: ImportMetrics.Size.pageCorner)
            }
        }
    }
}

#if DEBUG
#Preview {
    PhotoPages(
        pages: SetupPreviewData.pages,
        isAdding: true,
        onRemove: { _ in }
    )
    .padding()
    .background(Color.background)
    .preferredColorScheme(.dark)
}
#endif
