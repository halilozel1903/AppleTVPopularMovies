import XCTest

/// Uses the buttons of the remote.
final class CatalogTests: AppTestCase {
    private let keyNotice = "Add your TMDb key"

    private func press(_ button: XCUIRemote.Button) {
        XCUIRemote.shared.press(button)
        sleep(2)
    }

    /// Runs in CI without the secret TMDB_API_KEY, and for everyone who has just cloned the project.
    func testAsksForAKey() throws {
        sleep(5)
        try XCTSkipUnless(app.staticTexts[keyNotice].exists, "This build has a key")
        let retry = app.buttons["Try Again"]
        waitFor(retry)
        XCTAssertTrue(retry.hasFocus)
        try screenshot("add-key")
        press(.select)
        waitFor(app.staticTexts[keyNotice])
    }

    func testBrowsesTheCatalog() throws {
        sleep(5)
        try XCTSkipIf(app.staticTexts[keyNotice].exists, "This build has no key")
        waitFor(app.staticTexts["Popular"], timeout: 40)
        sleep(10) // the posters load on their own
        press(.right)
        sleep(3)
        try screenshot("catalog")

        press(.select)
        waitFor(app.staticTexts["Cast"], timeout: 40)
        sleep(8)
        try screenshot("movie")

        press(.menu)
        waitFor(app.staticTexts["Popular"])
    }
}
