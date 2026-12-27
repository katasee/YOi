import Foundation
import Observation

@MainActor
@Observable
final class BookingPushSetting {
    private(set) var isOn: Bool
    private(set) var isDenied = false
    private(set) var isSwitching = false

    private let device: BookingPushDevice
    private let scheduler: NotificationScheduler
    private let toastCenter: ToastCenter

    init(
        device: BookingPushDevice,
        scheduler: NotificationScheduler,
        toastCenter: ToastCenter
    ) {
        self.device = device
        self.scheduler = scheduler
        self.toastCenter = toastCenter
        isOn = device.isOn
    }

    func enable() async {
        guard isSwitching == false else { return }

        isSwitching = true
        await askAndConnect()
        isOn = device.isOn
        isSwitching = false
    }

    func disable() async {
        guard isSwitching == false else { return }

        isSwitching = true
        isOn = false
        await device.disconnect()
        isSwitching = false
    }

    func refreshAtLaunch() async {
        await refreshAccess()

        guard device.isOn else { return }

        try? await device.connect()
        isOn = device.isOn
    }

    func refreshAccess() async {
        switch await scheduler.access() {
        case .granted:
            isDenied = false
        case .denied where device.isOn:
            isDenied = true
            isOn = false
            await device.disconnect()
        default:
            break
        }
    }

    private func askAndConnect() async {
        if await scheduler.access() == .notDetermined {
            _ = await scheduler.requestAccess()
        }

        guard await scheduler.access() == .granted else {
            isDenied = true
            return
        }

        isDenied = false

        do {
            try await device.connect()
        } catch is CancellationError {
            return
        } catch DeviceError.network {
            toastCenter.show(.offline)
        } catch {
            toastCenter.reportSaveFailure()
        }
    }
}

private extension ToastMessage {
    static var offline: ToastMessage {
        ToastMessage(text: String(localized: "onlineBooking.failure.network"), style: .failure)
    }
}
