import SwiftUI

extension OpenURLAction {
    @MainActor
    func writeToSupport(toastCenter: ToastCenter?) {
        self(AppLinks.support) { accepted in
            guard !accepted else { return }

            UIPasteboard.general.string = AppLinks.supportEmail
            toastCenter?.show(.supportAddressCopied)
        }
    }
}

private extension ToastMessage {
    static var supportAddressCopied: ToastMessage {
        ToastMessage(text: String(localized: "support.copied"), style: .success)
    }
}
