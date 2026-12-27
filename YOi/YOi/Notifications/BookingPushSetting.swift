import Foundation
import Observation

@MainActor
@Observable
final class BookingPushSetting {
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
    }

    var isOn: Bool {
        device.isOn
    }

    func enable() async {
        guard isSwitching == false else { return }

        isSwitching = true
        await askAndConnect()
        isSwitching = false
    }

    func disable() async {
        guard isSwitching == false else { return }

        isSwitching = true
        await device.disconnect()
        isSwitching = false
    }

    func refreshAtLaunch() async {
        guard isOn else { return }

        if await scheduler.access() == .notDetermined {
            device.disownToken()
            _ = await scheduler.requestAccess()
        }

        await refreshAccess()

        guard isOn else { return }

        try? await device.connect()
    }

    func refreshAccess() async {
        switch await scheduler.access() {
        case .granted:
            isDenied = false
        case .denied where isOn:
            isDenied = true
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
