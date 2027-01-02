import PhotosUI
import SwiftUI

struct PhotoImportView: View {
    let model: ImportViewModel
    let onBack: (() -> Void)?
    let onRead: () -> Void

    @Environment(\.openURL) private var openURL
    @State private var pickedItems: [PhotosPickerItem] = []
    @State private var isAdding = false
    @State private var isCameraShown = false
    @State private var isCameraDenied = false
    @State private var hasFailedPhoto = false

    var body: some View {
        SetupScreenLayout(glow: .importing) {
            VStack(alignment: .leading, spacing: 0) {
                SetupHeader(progress: SetupScreen.photo.progress, onBack: onBack)

                SetupTitle(titleKey: "setup.photo.title", accentKey: "setup.photo.accent")
                    .lineLimit(1)
                    .minimumScaleFactor(ImportMetrics.titleScale)
                    .padding(.top, ImportMetrics.Spacing.titleTop)

                Text("setup.photo.subtitle \(ImportViewModel.maxPages)")
                    .font(.elmsSans(.regular, ImportMetrics.FontSize.subtitle))
                    .foregroundStyle(SetupPalette.text)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, ImportMetrics.Spacing.subtitleTop)

                if model.pages.isEmpty == false || isAdding {
                    PhotoPages(
                        pages: model.pages,
                        isAdding: isAdding,
                        onRemove: model.removePage
                    )
                    .padding(.top, ImportMetrics.Spacing.sectionTop)
                }

                if model.freePages > 0 {
                    sources
                        .disabled(isAdding)
                        .padding(.top, ImportMetrics.Spacing.sectionTop)
                }

                if hasFailedPhoto {
                    ImportNote(textKey: "setup.photo.failed")
                        .padding(.top, ImportMetrics.Spacing.noteTop)
                }
            }
        } footer: {
            SetupPrimaryButton(
                titleKey: "setup.photo.read",
                systemImage: "arrow.right",
                isEnabled: model.pages.isEmpty == false && isAdding == false,
                action: onRead
            )
        }
        .onChange(of: pickedItems) { _, items in
            addFromLibrary(items)
        }
        .fullScreenCover(isPresented: $isCameraShown) {
            CameraPicker(onPhoto: addFromCamera, onClose: { isCameraShown = false })
                .ignoresSafeArea()
        }
    }

    private var sources: some View {
        VStack(spacing: ImportMetrics.Spacing.cards) {
            if CameraPicker.isAvailable {
                ImportSourceCard(
                    titleKey: "setup.photo.camera.title",
                    subtitleKey: isCameraDenied ? "setup.photo.camera.denied" : "setup.photo.camera.subtitle",
                    systemImage: "camera",
                    action: openCamera
                )
            }

            PhotosPicker(
                selection: $pickedItems,
                maxSelectionCount: model.freePages,
                matching: .images
            ) {
                ImportSourceCardLabel(
                    titleKey: "setup.photo.library.title",
                    subtitleKey: "setup.photo.library.subtitle",
                    systemImage: "photo.on.rectangle"
                )
            }
            .buttonStyle(PressableButtonStyle())
        }
    }

    private func openCamera() {
        guard isCameraDenied == false else {
            if let url = URL(string: UIApplication.openSettingsURLString) {
                openURL(url)
            }

            return
        }

        Task { @MainActor in
            if await CameraAccess.request() {
                isCameraShown = true
            } else {
                isCameraDenied = true
            }
        }
    }

    private func addFromCamera(_ photo: UIImage) {
        isAdding = true
        hasFailedPhoto = false

        Task { @MainActor in
            add(await PhotoPage.make(from: photo))
            isAdding = false
        }
    }

    private func addFromLibrary(_ items: [PhotosPickerItem]) {
        guard items.isEmpty == false else { return }

        pickedItems = []
        isAdding = true
        hasFailedPhoto = false

        Task { @MainActor in
            for item in items {
                add(await page(from: item))
            }

            isAdding = false
        }
    }

    private func page(from item: PhotosPickerItem) async -> PhotoPage? {
        guard let data = try? await item.loadTransferable(type: Data.self) else { return nil }

        return await PhotoPage.make(from: data)
    }

    private func add(_ page: PhotoPage?) {
        if let page {
            model.addPages([page])
        } else {
            hasFailedPhoto = true
        }
    }
}

#if DEBUG
#Preview {
    PhotoImportView(model: .sample, onBack: {}, onRead: {})
        .preferredColorScheme(.dark)
}
#endif
