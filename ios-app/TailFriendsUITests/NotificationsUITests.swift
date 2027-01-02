import XCTest

final class NotificationsUITests: XCTestCase {
    func testFigmaNotificationRowsAndGroupsAreVisible() {
        let app = launchNotificationsPreview()

        XCTAssertTrue(app.staticTexts["notifications.title"].exists)
        XCTAssertTrue(app.staticTexts["notifications.section.today"].exists)
        XCTAssertTrue(app.staticTexts["notifications.section.week"].exists)
        XCTAssertTrue(app.otherElements["notifications.group.today"].exists)
        XCTAssertTrue(app.otherElements["notifications.group.week"].exists)

        for identifier in ["feeding", "shedding", "weight", "growth", "saved-feeding"] {
            XCTAssertTrue(app.otherElements["notifications.row.\(identifier)"].exists)
        }

        // Figma 02-1: 행 높이 63 + 구분선 1, 카드 안쪽 여백 17, 카드와 다음 제목 사이 18.
        let feeding = app.otherElements["notifications.row.feeding"].frame
        let shedding = app.otherElements["notifications.row.shedding"].frame
        let today = app.otherElements["notifications.group.today"].frame
        XCTAssertEqual(shedding.minY - feeding.minY, 64, accuracy: 1)
        XCTAssertEqual(feeding.minX - today.minX, 17, accuracy: 1)
        XCTAssertEqual(app.staticTexts["notifications.section.week"].frame.minY - today.maxY, 18, accuracy: 2)

        let screenshot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        screenshot.name = "Figma-02-1-Notifications-iPhone-17e"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }

    func testMarkAllReadUpdatesUnreadAccessibilityState() {
        let app = launchNotificationsPreview()
        let feeding = app.otherElements["notifications.row.feeding"]
        let shedding = app.otherElements["notifications.row.shedding"]
        XCTAssertTrue(feeding.waitForExistence(timeout: 5))
        XCTAssertEqual(feeding.value as? String, "읽지 않음")
        XCTAssertEqual(shedding.value as? String, "읽지 않음")

        app.buttons["notifications.readAll"].tap()

        XCTAssertEqual(feeding.value as? String, "읽음")
        XCTAssertEqual(shedding.value as? String, "읽음")
        XCTAssertEqual(app.buttons["notifications.readAll"].value as? String, "모두 읽음")
    }

    func testBackReturnsToHomePreview() {
        let app = launchNotificationsPreview()
        app.buttons["notifications.back"].tap()
        XCTAssertTrue(app.otherElements["home.header"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts["notifications.title"].exists)
    }

    private func launchNotificationsPreview() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-notifications")
        app.launch()
        return app
    }
}
