import AVFoundation

enum CameraAccess {
    static func request() async -> Bool {
        await AVCaptureDevice.requestAccess(for: .video)
    }
}
