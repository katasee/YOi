@testable import YOi

extension ToastCenter {
    var showsSaveFailure: Bool {
        message?.text == ToastMessage.saveFailed.text && message?.style == .failure
    }
}
