import XCTest

/// Not a correctness test, and not run by `flutter test` or CI. Its only
/// job is to sit alongside `flutter test integration_test/recording_flow_test.dart`
/// (started separately -- see mobile/README.md's "iOS: dismissing the
/// microphone permission dialog" section) and dismiss the real OS
/// microphone-permission dialog that `xcrun simctl privacy grant` does not
/// reliably suppress on every Simulator/Xcode combination.
///
/// `flutter test` launches and drives the app directly over the Dart VM
/// service; it never runs under XCTest, so nothing in that process can
/// register a UI interruption monitor. This separate XCTest process exists
/// purely to provide one: `addUIInterruptionMonitor` only intercepts
/// system-level alerts (ones XCTest's own automation session polls for,
/// which app-internal code can never dismiss on its own) for the process
/// that registered it, so it has to run as its own XCTest target attached
/// to the same app instance.
final class RunnerUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = true
    }

    func testDismissSystemAlerts() throws {
        let app = XCUIApplication()

        addUIInterruptionMonitor(withDescription: "System permission alert") { alert in
            let allowLabels = ["OK", "Allow", "Allow While Using App", "Allow Once"]
            for label in allowLabels {
                let button = alert.buttons[label]
                if button.exists {
                    button.tap()
                    return true
                }
            }
            return false
        }

        // Attach to the instance `flutter test` already launched instead of
        // starting a second one: `.activate()` foregrounds an already-running
        // app without resetting it, unlike `.launch()`.
        app.activate()

        // Interruption monitors are only checked when the test evaluates an
        // element query (e.g. `.exists`) -- `XCUIApplication.wait(for:)`
        // does not trigger that check, so this must be a real (read-only,
        // side-effect-free) query, polled for the duration of the
        // recording-flow test run on the other process.
        let deadline = Date().addingTimeInterval(180)
        while Date() < deadline {
            _ = app.staticTexts.firstMatch.exists
            usleep(300_000)
        }
    }
}
