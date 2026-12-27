import Foundation
import Testing
@testable import YOi

@MainActor
struct BookingPushSettingTests {
    private let defaults = UserDefaults(suiteName: UUID().uuidString)!
    private let registrar = FakePushRegistrar()
    private let repository = FakeDeviceRepository()
    private let scheduler = FakeNotificationScheduler()
    private let toastCenter = ToastCenter()

    @Test func enableAsksAndConnects() async {
        let setting = makeSetting()

        await setting.enable()

        #expect(setting.isOn)
        #expect(setting.isSwitching == false)
        #expect(repository.tokens.count == 1)
        #expect(toastCenter.message == nil)
    }

    @Test func aRefusedPermissionShowsTheNotice() async {
        scheduler.grantsAccess = false
        let setting = makeSetting()

        await setting.enable()

        #expect(setting.isOn == false)
        #expect(setting.isDenied)
        #expect(registrar.registerCount == 0)
    }

    @Test(arguments: [
        (DeviceError.network, "onlineBooking.failure.network"),
        (.generic, "common.failure.save")
    ])
    func aFailureGoesBackWithAToast(error: DeviceError, key: String) async {
        repository.error = error
        let setting = makeSetting()

        await setting.enable()

        #expect(setting.isOn == false)
        #expect(toastCenter.message?.text == Bundle.main.localizedString(forKey: key, value: nil, table: nil))
    }

    @Test func disableDisconnects() async {
        let setting = makeSetting()
        await setting.enable()

        await setting.disable()

        #expect(setting.isOn == false)
        #expect(repository.tokens.isEmpty)
    }

    @Test func launchSavesTheTokenAgain() async {
        await makeSetting().enable()

        await makeSetting().refreshAtLaunch()

        #expect(repository.saveCount == 2)
    }

    @Test func aFailedLaunchRefreshStaysOnSilently() async {
        await makeSetting().enable()
        repository.error = .network
        let setting = makeSetting()

        await setting.refreshAtLaunch()

        #expect(setting.isOn)
        #expect(toastCenter.message == nil)
    }

    @Test func aPhoneRestoredFromABackupAsksAgain() async {
        await makeSetting().enable()
        scheduler.accessValue = .notDetermined

        let setting = makeSetting()
        await setting.refreshAtLaunch()

        #expect(scheduler.accessValue == .granted)
        #expect(setting.isOn)
        #expect(repository.saveCount == 2)
    }

    @Test func aRestoredPhoneThatRefusesTurnsOff() async {
        await makeSetting().enable()
        scheduler.accessValue = .notDetermined
        scheduler.grantsAccess = false

        let setting = makeSetting()
        await setting.refreshAtLaunch()

        #expect(setting.isOn == false)
        #expect(setting.isDenied)
        #expect(repository.saveCount == 1)
        #expect(repository.removeCount == 0)
    }

    @Test func launchWithTheSwitchOffRegistersNothing() async {
        scheduler.accessValue = .granted

        await makeSetting().refreshAtLaunch()

        #expect(registrar.registerCount == 0)
    }

    @Test func accessTakenAwayTurnsItOff() async {
        let setting = makeSetting()
        await setting.enable()

        scheduler.accessValue = .denied
        await setting.refreshAccess()

        #expect(setting.isOn == false)
        #expect(setting.isDenied)
        #expect(repository.tokens.isEmpty)
    }

    @Test func accessGivenBackHidesTheNoticeAndStaysOff() async {
        scheduler.accessValue = .denied
        let setting = makeSetting()
        await setting.enable()

        scheduler.accessValue = .granted
        await setting.refreshAccess()

        #expect(setting.isDenied == false)
        #expect(setting.isOn == false)
    }

    private func makeSetting() -> BookingPushSetting {
        BookingPushSetting(
            device: BookingPushDevice(
                registrar: registrar,
                repository: repository,
                defaults: defaults
            ),
            scheduler: scheduler,
            toastCenter: toastCenter
        )
    }
}
