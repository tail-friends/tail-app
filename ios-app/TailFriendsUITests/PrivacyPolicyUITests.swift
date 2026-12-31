import XCTest

final class PrivacyPolicyUITests: XCTestCase {
    func testPreviewNoticeMustBeAcceptedBeforeShowingPolicy() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-privacy-policy")
        app.launch()

        let notice = app.alerts["디자인 미리보기"]
        XCTAssertTrue(notice.waitForExistence(timeout: 5))
        XCTAssertTrue(notice.staticTexts["이 화면은 Figma 디자인 미리보기입니다. 시행일과 개인정보 수집·이용·사진 처리·파기 문구는 미확정 시안이며, 실제 개인정보 처리방침이나 구현된 서비스 동작이 아닙니다."].exists)
        notice.buttons["취소"].tap()

        XCTAssertTrue(app.staticTexts["login.brand"].waitForExistence(timeout: 3))
        XCTAssertFalse(app.staticTexts["privacyPolicy.title"].exists)
    }

    func testPreviewShowsOriginalDateAndAllFourFigmaArticles() {
        let app = launchPolicyPreview()

        XCTAssertTrue(app.staticTexts["privacyPolicy.title"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.staticTexts["privacyPolicy.effectiveDate"].exists)
        XCTAssertTrue(app.buttons["privacyPolicy.back"].exists)
        XCTAssertTrue(app.scrollViews["privacyPolicy.scroll"].exists)

        let screenshot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        screenshot.name = "Figma-09-9-iPhone-17e"
        screenshot.lifetime = .keepAlways
        add(screenshot)

        XCTAssertEqual(
            app.staticTexts["privacyPolicy.article.2.title"].frame.midY - app.staticTexts["privacyPolicy.article.1.title"].frame.midY,
            79, accuracy: 1
        )

        for index in 1...4 {
            XCTAssertTrue(app.staticTexts["privacyPolicy.article.\(index).title"].exists)
            XCTAssertTrue(app.staticTexts["privacyPolicy.article.\(index).body"].exists)
        }
    }

    func testBackReturnsFromPreviewToLoginWithoutDataActions() {
        let app = launchPolicyPreview()
        let title = app.staticTexts["privacyPolicy.title"]
        XCTAssertTrue(title.waitForExistence(timeout: 5))

        let back = app.buttons["privacyPolicy.back"]
        XCTAssertTrue(back.waitForExistence(timeout: 5))
        back.tap()

        XCTAssertTrue(app.staticTexts["login.brand"].waitForExistence(timeout: 3))
        XCTAssertFalse(app.staticTexts["privacyPolicy.title"].exists)
    }

    private func launchPolicyPreview() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-privacy-policy")
        app.launch()

        let notice = app.alerts["디자인 미리보기"]
        XCTAssertTrue(notice.waitForExistence(timeout: 5))
        notice.buttons["미리보기 열기"].tap()
        return app
    }
}
