import XCTest

final class PaywallScreenshotTests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testCapturePaywallScreenshot() throws {
        let app = XCUIApplication()
        // This flag tells StoreManager to skip the real StoreKit fetch
        // and immediately show the paywall with a mock $1.99 price.
        app.launchArguments = ["-UI_TESTING_PAYWALL"]
        app.launch()

        // Wait up to 10 seconds for the paywall Subscribe button to appear.
        // The button text matches what PaywallView renders.
        let subscribeButton = app.buttons.matching(
            NSPredicate(format: "label CONTAINS[c] 'subscribe' OR label CONTAINS[c] '$1.99' OR label CONTAINS[c] 'start' OR label CONTAINS[c] 'free trial'")
        ).firstMatch

        let appeared = subscribeButton.waitForExistence(timeout: 10)

        // Take the screenshot regardless — if button didn't appear we still
        // want to see what the screen looks like for debugging.
        let screenshot = XCUIScreen.main.screenshot()
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = "paywall_screenshot"
        attachment.lifetime = .keepAlways
        add(attachment)

        // Also save via simctl io for the artifact path the YAML expects
        // (we do this from the YAML after the test; the attachment above is backup)

        XCTAssertTrue(appeared, "Paywall subscribe button did not appear within 10s")
    }
}
