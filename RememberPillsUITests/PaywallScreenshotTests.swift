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
        let subscribeButton = app.buttons.matching(
            NSPredicate(format: "label CONTAINS[c] 'subscribe' OR label CONTAINS[c] '$1.99' OR label CONTAINS[c] 'start' OR label CONTAINS[c] 'free trial'")
        ).firstMatch

        let appeared = subscribeButton.waitForExistence(timeout: 10)

        // Take the screenshot.
        let screenshot = XCUIScreen.main.screenshot()

        // PRIMARY: Write PNG directly to /tmp so the CI script can copy it
        // regardless of xcresult attachment format changes in Xcode 26.
        let tmpURL = URL(fileURLWithPath: "/tmp/paywall_screenshot.png")
        try? screenshot.pngRepresentation.write(to: tmpURL)

        // SECONDARY: Also attach to xcresult the standard way (belt + suspenders).
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = "paywall_screenshot"
        attachment.lifetime = .keepAlways
        add(attachment)

        XCTAssertTrue(appeared, "Paywall subscribe button did not appear within 10s")
    }
}
