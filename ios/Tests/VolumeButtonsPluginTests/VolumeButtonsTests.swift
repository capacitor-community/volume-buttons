import Capacitor
import XCTest
@testable import VolumeButtonsPlugin

final class VolumeButtonsTests: XCTestCase {
    @MainActor
    func testHandlerCanStopAndRestartWithoutAnAttachedWindow() {
        let handler = VolumeButtonsHandler()
        handler.hostWindow = { nil }

        XCTAssertFalse(handler.isStarted)
        handler.startHandler(true)
        XCTAssertTrue(handler.isStarted)

        handler.stopHandler()
        XCTAssertFalse(handler.isStarted)
        handler.startHandler(true)
        XCTAssertTrue(handler.isStarted)
        handler.stopHandler()
        XCTAssertFalse(handler.isStarted)
    }

    @MainActor
    func testClearWatchEndsTheActiveCallbackAndAllowsAnotherWatch() {
        let plugin = VolumeButtonsPlugin()
        let endedFirst = expectation(description: "First callback released")
        let rejectedDuplicate = expectation(description: "Duplicate watch returned a terminal error")
        let clearedFirst = expectation(description: "First clear resolved")
        let endedSecond = expectation(description: "Second callback released")
        let clearedSecond = expectation(description: "Second clear resolved")

        plugin.watchVolume(makeCall("watchVolume", id: "1") { result, call in
            XCTAssertNil(result?.data)
            XCTAssertEqual(call?.keepAlive, false)
            endedFirst.fulfill()
        })
        plugin.watchVolume(makeCall("watchVolume", id: "2") { result, call in
            XCTAssertEqual(result?.data?["watchError"] as? String, "Volume buttons has already been watched")
            XCTAssertEqual(call?.keepAlive, false)
            rejectedDuplicate.fulfill()
        })
        plugin.clearWatch(makeCall("clearWatch", id: "3") { _, _ in clearedFirst.fulfill() })
        plugin.watchVolume(makeCall("watchVolume", id: "4") { result, call in
            XCTAssertNil(result?.data)
            XCTAssertEqual(call?.keepAlive, false)
            endedSecond.fulfill()
        })
        plugin.clearWatch(makeCall("clearWatch", id: "5") { _, _ in clearedSecond.fulfill() })

        wait(for: [rejectedDuplicate, endedFirst, clearedFirst, endedSecond, clearedSecond], timeout: 2, enforceOrder: true)
    }

    private func makeCall(
        _ method: String,
        id: String,
        success: @escaping (CAPPluginCallResult?, CAPPluginCall?) -> Void
    ) -> CAPPluginCall {
        CAPPluginCall(callbackId: id, methodName: method, options: [:], success: success) { error in
            XCTFail(error?.message ?? "Unexpected native error")
        }
    }
}
