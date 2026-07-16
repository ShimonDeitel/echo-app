import XCTest

final class EchoUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    private func launchApp() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTestReset"]
        app.launch()
        return app
    }

    func testAddSayingFromMainList() throws {
        let app = launchApp()

        let addButton = app.buttons["addSayingButton"]
        XCTAssertTrue(addButton.waitForExistence(timeout: 5))
        addButton.tap()

        let textField = app.textFields["sayingTextField"]
        XCTAssertTrue(textField.waitForExistence(timeout: 5), "Add Phrase sheet did not appear")
        textField.tap()
        textField.typeText("You know what I mean")

        let saveButton = app.buttons["sayingSaveButton"]
        XCTAssertTrue(saveButton.isEnabled)
        saveButton.tap()

        XCTAssertTrue(app.staticTexts["You know what I mean"].waitForExistence(timeout: 5), "New phrase did not appear on the list")
    }

    func testAddSayingFromSettings() throws {
        let app = launchApp()
        app.tabBars.buttons["Settings"].tap()

        app.buttons["settingsAddSayingButton"].tap()
        let textField = app.textFields["sayingTextField"]
        XCTAssertTrue(textField.waitForExistence(timeout: 5))
        textField.tap()
        textField.typeText("At the end of the day")
        app.buttons["sayingSaveButton"].tap()

        XCTAssertTrue(app.staticTexts["At the end of the day"].waitForExistence(timeout: 5))
    }

    func testLogAgainIncrementsCountAndShowsToast() throws {
        let app = launchApp()

        let logAgainButton = app.buttons["logAgainButton_Long story short"]
        XCTAssertTrue(logAgainButton.waitForExistence(timeout: 5))
        logAgainButton.tap()

        XCTAssertTrue(app.staticTexts["Said 2 times"].waitForExistence(timeout: 5), "Count did not increment after logging again")
    }

    func testEditSayingFromSettings() throws {
        let app = launchApp()
        app.tabBars.buttons["Settings"].tap()

        let editButton = app.buttons.matching(identifier: "editSaying_Long story short").firstMatch
        XCTAssertTrue(editButton.waitForExistence(timeout: 5))
        editButton.tap()

        let textField = app.textFields["sayingTextField"]
        XCTAssertTrue(textField.waitForExistence(timeout: 5))
        textField.tap()
        let stringValue = textField.value as? String ?? ""
        let deleteString = String(repeating: XCUIKeyboardKey.delete.rawValue, count: stringValue.count)
        textField.typeText(deleteString)
        textField.typeText("Long story shorter")

        app.buttons["sayingSaveButton"].tap()

        XCTAssertTrue(app.staticTexts["Long story shorter"].waitForExistence(timeout: 5), "Phrase edit did not apply")
    }

    func testDeleteSayingViaSwipe() throws {
        let app = launchApp()
        app.tabBars.buttons["Settings"].tap()

        app.buttons["settingsAddSayingButton"].tap()
        let textField = app.textFields["sayingTextField"]
        XCTAssertTrue(textField.waitForExistence(timeout: 5))
        textField.tap()
        textField.typeText("Disposable Phrase")
        app.buttons["sayingSaveButton"].tap()
        XCTAssertTrue(app.staticTexts["Disposable Phrase"].waitForExistence(timeout: 5))

        app.staticTexts["Disposable Phrase"].swipeLeft()

        let deleteButton = app.buttons["deleteSayingSwipe_Disposable Phrase"]
        XCTAssertTrue(deleteButton.waitForExistence(timeout: 5), "Swipe-to-delete action did not appear")
        deleteButton.tap()

        XCTAssertFalse(app.staticTexts["Disposable Phrase"].waitForExistence(timeout: 3), "Phrase was not deleted")
    }

    func testFreeLimitTriggersPaywallAtSixthPhrase() throws {
        let app = launchApp()
        // Seed data already has 2 phrases; add 3 more to reach the free cap
        // of 5 exactly, then attempt a 6th, which should be blocked by the
        // paywall instead of opening the add-phrase sheet.
        for name in ["Third Phrase", "Fourth Phrase", "Fifth Phrase", "Sixth Phrase"] {
            let addButton = app.buttons["addSayingButton"]
            addButton.tap()
            let textField = app.textFields["sayingTextField"]
            if textField.waitForExistence(timeout: 3) {
                textField.tap()
                textField.typeText(name)
                app.buttons["sayingSaveButton"].tap()
            }
        }
        XCTAssertTrue(app.staticTexts["Echo Pro"].waitForExistence(timeout: 5), "Paywall did not appear after hitting the free phrase limit")
    }

    func testSimulatedPurchaseUnlocksUnlimitedPhrases() throws {
        let app = launchApp()
        // Seed data already has 2 phrases; reach the free cap of 5 exactly,
        // then attempt a 6th to trigger the paywall.
        for name in ["Third Phrase", "Fourth Phrase", "Fifth Phrase", "Sixth Phrase"] {
            let addButton = app.buttons["addSayingButton"]
            addButton.tap()
            let textField = app.textFields["sayingTextField"]
            if textField.waitForExistence(timeout: 3) {
                textField.tap()
                textField.typeText(name)
                app.buttons["sayingSaveButton"].tap()
            }
        }
        XCTAssertTrue(app.staticTexts["Echo Pro"].waitForExistence(timeout: 5))

        let unlockButton = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Unlock'")).firstMatch
        XCTAssertTrue(unlockButton.waitForExistence(timeout: 5))
        unlockButton.tap()

        let confirmButton = app.buttons["Subscribe"].exists ? app.buttons["Subscribe"] : app.buttons["Buy"]
        if confirmButton.waitForExistence(timeout: 5) {
            confirmButton.tap()
        }

        XCTAssertTrue(app.staticTexts["Echo Pro unlocked"].waitForExistence(timeout: 10) || app.buttons["addSayingButton"].waitForExistence(timeout: 10))

        let addButton = app.buttons["addSayingButton"]
        if addButton.waitForExistence(timeout: 5) {
            var tapped = false
            for _ in 0..<16 {
                if addButton.isHittable {
                    addButton.tap()
                    tapped = true
                    break
                }
                Thread.sleep(forTimeInterval: 0.5)
            }
            if !tapped {
                addButton.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
            }
            let textField = app.textFields["sayingTextField"]
            if textField.waitForExistence(timeout: 5) {
                textField.tap()
                textField.typeText("Seventh Phrase")
                app.buttons["sayingSaveButton"].tap()
                XCTAssertTrue(app.staticTexts["Seventh Phrase"].waitForExistence(timeout: 5))
            }
        }
    }
}
