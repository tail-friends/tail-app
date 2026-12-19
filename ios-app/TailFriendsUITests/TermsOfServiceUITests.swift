import XCTest

final class TermsOfServiceUITests: XCTestCase {
    func testPreviewShowsFigmaCopyAndAllFourClauses() {
        let app = launchTermsPreview()

        XCTAssertTrue(app.staticTexts["terms.title"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["terms.effectiveDate"].exists)
        XCTAssertTrue(app.scrollViews["terms.scroll"].exists)

        let expectedBodies = [
            "이 약관은 꼬리친구(이하 \"서비스\")가 제공하는 파충류 사육 기록 및 캐릭터 서비스의 이용 조건과 절차, 회원과 서비스의 권리·의무를 정하는 것을 목적으로 합니다.",
            "회원은 Apple, 카카오, Google 계정으로 가입할 수 있으며, 약관에 동의함으로써 이용계약이 성립됩니다.",
            "회원이 업로드한 사진은 캐릭터 생성 목적으로만 사용되며, 생성 완료 후 원본은 회원의 요청에 따라 삭제할 수 있습니다.",
            "회원은 마이 > 계정 관리에서 언제든지 탈퇴할 수 있으며, 탈퇴 시 기록과 캐릭터는 즉시 삭제됩니다."
        ]

        for number in 1...4 {
            XCTAssertTrue(app.staticTexts["terms.article.\(number).title"].exists)
            XCTAssertEqual(
                app.staticTexts["terms.article.\(number).body"].label,
                expectedBodies[number - 1]
            )
        }

        let screenshot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        screenshot.name = "Figma-01-2-Terms-iPhone-17e"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }

    func testBackLeavesLocalTermsPreview() {
        let app = launchTermsPreview()
        XCTAssertTrue(app.staticTexts["terms.title"].waitForExistence(timeout: 5))

        app.buttons["terms.back"].tap()

        XCTAssertTrue(app.staticTexts["login.brand"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts["terms.title"].exists)
    }

    private func launchTermsPreview() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-terms-of-service")
        app.launch()

        let notice = app.alerts["디자인 미리보기"]
        XCTAssertTrue(notice.waitForExistence(timeout: 5))
        notice.buttons["미리보기 열기"].tap()
        return app
    }
}
