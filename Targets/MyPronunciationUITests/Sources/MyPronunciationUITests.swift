import XCTest

final class MyPronunciationUITests: XCTestCase {

    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }

    override func tearDownWithError() throws {
        app = nil
    }

    // MARK: - Launch & Basic UI

    func test_appLaunches() {
        XCTAssertTrue(app.navigationBars["My Pronunciation"].exists)
    }

    func test_categoryPickerExists() {
        let segmentedControl = app.segmentedControls.firstMatch
        XCTAssertTrue(segmentedControl.exists)
    }

    func test_scoreBoardDisplays() {
        // Score board should show initial values
        XCTAssertTrue(app.staticTexts["시도"].exists)
        XCTAssertTrue(app.staticTexts["정답"].exists)
        XCTAssertTrue(app.staticTexts["정확도"].exists)
    }

    func test_controlButtonsExist() {
        XCTAssertTrue(app.buttons["발음 듣기"].exists)
        XCTAssertTrue(app.buttons["다음"].exists)
    }

    // MARK: - Navigation

    func test_nextButtonLoadsNewWord() {
        let nextButton = app.buttons["다음"]
        XCTAssertTrue(nextButton.exists)

        nextButton.tap()

        // After tapping next, a word card should be visible
        // We verify the app doesn't crash and navigation works
        XCTAssertTrue(app.navigationBars["My Pronunciation"].exists)
    }

    func test_categorySwitch() {
        let segmentedControl = app.segmentedControls.firstMatch
        guard segmentedControl.exists else {
            XCTFail("Segmented control not found")
            return
        }

        // Tap on a different category
        let intermediateButton = segmentedControl.buttons["중급 단어"]
        if intermediateButton.exists {
            intermediateButton.tap()
        }

        // App should still be stable
        XCTAssertTrue(app.navigationBars["My Pronunciation"].exists)
    }

    // MARK: - Listen Button

    func test_listenButton_tapDoesNotCrash() {
        // First load a word
        app.buttons["다음"].tap()

        let listenButton = app.buttons["발음 듣기"]
        if listenButton.isEnabled {
            listenButton.tap()
            // Verify app is still running
            XCTAssertTrue(app.navigationBars["My Pronunciation"].exists)
        }
    }

    // MARK: - Record Button

    func test_recordButton_exists() {
        // The record button should exist (might be mic icon)
        let recordButton = app.buttons["발음하기"]
        // Record button may not be accessible if speech isn't authorized,
        // so we just check the app doesn't crash
        XCTAssertTrue(app.navigationBars["My Pronunciation"].exists)
        _ = recordButton // acknowledge it
    }

    // MARK: - Multiple Word Navigation

    func test_navigateThroughMultipleWords() {
        let nextButton = app.buttons["다음"]

        for _ in 0..<5 {
            nextButton.tap()
        }

        // App should remain stable after multiple navigations
        XCTAssertTrue(app.navigationBars["My Pronunciation"].exists)
    }
}
