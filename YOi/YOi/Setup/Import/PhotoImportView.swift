import PhotosUI
import SwiftUI

struct PhotoImportView: View {
    let model: ImportViewModel
    let onBack: (() -> Void)?
    let onRead: () -> Void

    @Environment(\.openURL) private var openURL
    @State private var pickedItems: [PhotosPickerItem] = []
    @State private var isCameraShown = false
    @State private var isCameraDenied = false

    var body: some View {
        SetupScreenLayout(glow: .importing) {
            VStack(alignment: .leading, spacing: 0) {
                SetupHeader(progress: SetupScreen.photo.progress, onBack: onBack)

                ImportHeading(
                    titleKey: "setup.photo.title",
                    accentKey: "setup.photo.accent",
                    subtitleKey: "setup.photo.subtitle \(ImportViewModel.maxPages)"
                )

                if model.pages.isEmpty == false || model.isAddingPages {
                    PhotoPages(
                        pages: model.pages,
                        isAdding: model.isAddingPages,
                        onRemove: model.removePage
                    )
                    .padding(.top, ImportMetrics.Spacing.sectionTop)
                }

                if model.freePages > 0 {
                    sources
                        .disabled(model.isAddingPages)
                        .padding(.top, ImportMetrics.Spacing.sectionTop)
                }

                if model.hasFailedPhoto {
                    ImportNote(textKey: "setup.photo.failed")
                        .padding(.top, ImportMetrics.Spacing.noteTop)
                }
            }
        } footer: {
            SetupPrimaryButton(
                titleKey: "setup.photo.read",
                systemImage: "arrow.right",
                isEnabled: model.pages.isEmpty == false && model.isAddingPages == false,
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
        model.addPhotos([{ await PhotoPage.make(from: photo) }])
    }

    private func addFromLibrary(_ items: [PhotosPickerItem]) {
        guard items.isEmpty == false else { return }

        pickedItems = []
        model.addPhotos(items.map { item in
            { await page(from: item) }
        })
    }

    private func page(from item: PhotosPickerItem) async -> PhotoPage? {
        guard let data = try? await item.loadTransferable(type: Data.self) else { return nil }

        return await PhotoPage.make(from: data)
    }
}

#if DEBUG
#Preview {
    PhotoImportView(model: .sample, onBack: {}, onRead: {})
        .preferredColorScheme(.dark)
}
#endif
