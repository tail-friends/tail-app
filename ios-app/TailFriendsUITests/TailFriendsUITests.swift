import XCTest

final class TailFriendsUITests: XCTestCase {
    func testCreatureEditPreviewEditsSampleFieldsAndKeepsSaveAvailable() {
        let app = launchCreatureEditPreview()

        let name = app.textFields["creatureEdit.name"]
        XCTAssertTrue(name.waitForExistence(timeout: 5))
        XCTAssertEqual(name.value as? String, "욱이")
        XCTAssertEqual(app.staticTexts["creatureEdit.morph.count"].label, "9/40")
        // Figma 05-1: 저장 버튼은 화면 아래에서 24pt 위, 종 칸은 성별 선택 바보다 190pt 위에 있다.
        XCTAssertEqual(app.buttons["creatureEdit.save"].frame.maxY, app.frame.maxY - 24, accuracy: 1)
        XCTAssertEqual(
            app.buttons["creatureEdit.sex.male"].frame.midY - app.buttons["creatureEdit.species"].frame.midY,
            187, accuracy: 2
        )

        let initialScreenshot = XCTAttachment(screenshot: app.screenshot())
        initialScreenshot.name = "Figma 05-1 creature edit initial iPhone 17e"
        initialScreenshot.lifetime = .keepAlways
        add(initialScreenshot)

        name.tap()
        name.typeText("!\n")
        XCTAssertEqual(name.value as? String, "욱이!")
        XCTAssertEqual(app.staticTexts["creatureEdit.name.count"].label, "3/30")

        let female = app.buttons["creatureEdit.sex.female"]
        female.tap()
        XCTAssertEqual(female.value as? String, "선택됨")
        XCTAssertTrue(app.buttons["creatureEdit.save"].isEnabled)

        app.buttons["creatureEdit.save"].tap()
        XCTAssertTrue(app.staticTexts["creatureDetailRecordEmpty.description"].waitForExistence(timeout: 5))

    }

    func testCreatureEditSavesWhileKeyboardIsOpen() {
        let app = launchCreatureEditPreview()
        app.textFields["creatureEdit.name"].tap()

        let done = app.buttons["creatureEdit.keyboard.done"]
        XCTAssertTrue(done.waitForExistence(timeout: 5))
        let save = app.buttons["creatureEdit.save"]
        XCTAssertLessThanOrEqual(save.frame.maxY, done.frame.minY, "The keyboard toolbar must not cover Save")

        save.tap()
        XCTAssertTrue(app.staticTexts["creatureDetailRecordEmpty.description"].waitForExistence(timeout: 5))
    }

    func testCreatureEditMultilineMemoStaysAboveSaveWhileTyping() {
        let app = launchCreatureEditPreview()
        let scrollView = app.scrollViews["creatureEdit.scroll"]
        let memo = app.textViews["creatureEdit.memo"]
        let save = app.buttons["creatureEdit.save"]
        for _ in 0..<4 where !memo.exists || memo.frame.maxY > save.frame.minY { scrollView.swipeUp() }
        memo.tap()
        XCTAssertTrue(app.buttons["creatureEdit.keyboard.done"].waitForExistence(timeout: 5))

        memo.typeText("\nsecond\nthird")
        // CI에서는 위치를 한 번 재는 데 몇 초가 걸려, 여러 번 재고 위치가 바뀔 때마다 남긴다.
        let start = Date()
        var elapsed: TimeInterval = 0
        var sampleCount = 0
        var positions: [String] = []
        var isAbove = false
        repeat {
            if sampleCount > 0 { Thread.sleep(forTimeInterval: 0.5) }
            let memoFrame = memo.frame
            let saveFrame = save.frame
            isAbove = memoFrame.maxY <= saveFrame.minY + 1
            elapsed = Date().timeIntervalSince(start)
            sampleCount += 1
            let position = String(format: "memo bottom %.1f, save top %.1f", memoFrame.maxY, saveFrame.minY)
            if positions.last?.hasSuffix(position) != true {
                positions.append(String(format: "%.1fs ", elapsed) + position)
            }
        } while !isAbove && (sampleCount < 3 || elapsed < 20)

        let history = positions.joined(separator: " | ") + String(format: " (%d samples, %.1fs)", sampleCount, elapsed)
        XCTContext.runActivity(named: "Memo and Save positions: \(history)") { _ in }
        XCTAssertTrue(isAbove, "Save must not cover the memo field: \(history)")
    }

    func testCreatureEditCharacterButtonOpensExistingCharacterPreview() {
        let app = launchCreatureEditPreview()
        app.buttons["creatureEdit.characterEdit"].tap()
        XCTAssertTrue(app.descendants(matching: .any)["characterResult.previewCard"].waitForExistence(timeout: 5))

        app.buttons["characterResult.close"].tap()
        XCTAssertTrue(app.staticTexts["creatureEdit.title"].waitForExistence(timeout: 5))
    }

    func testFigmaBackgroundFillsScreenToBottomEdge() throws {
        for argument in [
            "--preview-health-management",
            "--preview-photo-health-check",
            "--preview-cohabitation",
            "--preview-creature-wheel"
        ] {
            let app = XCUIApplication()
            app.launchArguments.append(argument)
            app.launch()
            XCTAssertTrue(app.staticTexts.firstMatch.waitForExistence(timeout: 5), argument)

            // Figma 390×844 기준 왼쪽 가장자리의 초록 원 중심과 화면 맨 아래.
            let image = try XCTUnwrap(app.screenshot().image.cgImage, argument)
            let green = try backgroundColor(in: image, x: 6 / 390, y: 581 / 844)
            let bottom = try backgroundColor(in: image, x: 6 / 390, y: 838 / 844)
            assertColor(green, equals: [235, 241, 229], argument)
            assertColor(bottom, equals: [250, 247, 240], argument)
            app.terminate()
        }
    }

    func testBatchConfirmationHeadersStayBelowStatusBar() {
        for (argument, title, next) in [
            ("--preview-batch-feeding-confirmation", "batchFeeding.title", "batchFeeding.hint"),
            ("--preview-batch-cleaning-confirmation", "batchCleaning.title", "batchCleaning.sampleCopy")
        ] {
            let app = XCUIApplication()
            app.launchArguments.append(argument)
            app.launch()
            let header = app.staticTexts[title]
            XCTAssertTrue(header.waitForExistence(timeout: 5), argument)
            // Figma 제목 중심은 81pt. 기기별 상단 안전 영역 차이(최대 15pt)만 허용한다.
            XCTAssertEqual(header.frame.midY, 88, accuracy: 12, argument)
            XCTAssertGreaterThan(app.staticTexts[next].frame.minY, header.frame.maxY, argument)
            app.terminate()
        }
    }

    func testScreensUseSystemStatusBarInsteadOfDrawnOne() {
        for (argument, element) in [
            ("--preview-character-generation", "generation.close"),
            ("--preview-character-result", "characterResult.close"),
            ("--preview-character-not-found", "characterNotFound.close"),
            ("--preview-health-management", "healthOverview.back")
        ] {
            let app = XCUIApplication()
            app.launchArguments.append(argument)
            app.launch()
            XCTAssertTrue(app.buttons[element].waitForExistence(timeout: 5), argument)
            assertNoDrawnStatusBar(in: app, argument)
            app.terminate()
        }

        let app = XCUIApplication()
        app.launchArguments.append("--preview-registration")
        app.launch()
        app.buttons["registration.save"].tap()
        XCTAssertTrue(app.staticTexts["registration.complete.title"].waitForExistence(timeout: 5))
        assertNoDrawnStatusBar(in: app, "registration complete")
    }

    private func assertNoDrawnStatusBar(in app: XCUIApplication, _ message: String) {
        let drawn = app.descendants(matching: .any).matching(
            NSPredicate(format: "label CONTAINS '9:41' OR label CONTAINS '9시 41분'")
        )
        XCTAssertEqual(drawn.count, 0, message)
    }

    private func backgroundColor(in image: CGImage, x: CGFloat, y: CGFloat) throws -> [Int] {
        let point = CGRect(x: Int(CGFloat(image.width) * x), y: Int(CGFloat(image.height) * y), width: 1, height: 1)
        let pixel = try XCTUnwrap(image.cropping(to: point))
        var bytes = [UInt8](repeating: 0, count: 4)
        let context = try XCTUnwrap(CGContext(
            data: &bytes, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
            space: try XCTUnwrap(CGColorSpace(name: CGColorSpace.sRGB)),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        context.draw(pixel, in: CGRect(x: 0, y: 0, width: 1, height: 1))
        return bytes.prefix(3).map(Int.init)
    }

    private func assertColor(_ color: [Int], equals expected: [Int], _ message: String) {
        for (value, target) in zip(color, expected) {
            XCTAssertEqual(value, target, accuracy: 5, "\(message): \(color)")
        }
    }

    func testCreatureEditDeleteCancelReturnsToEditableForm() {
        let app = launchCreatureEditPreview()
        app.buttons["creatureEdit.delete"].tap()
        XCTAssertTrue(app.staticTexts["creatureEdit.delete.title"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["creatureEdit.delete.message"].label, "사진과 일정도 함께 지워지고 되돌릴 수 없어요")
        // Figma 05-2: 제목 중심에서 버튼 중심까지 59.5pt.
        XCTAssertEqual(
            app.buttons["creatureEdit.delete.confirm"].frame.midY - app.staticTexts["creatureEdit.delete.title"].frame.midY,
            59.5, accuracy: 1
        )
        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma 05-2 creature delete confirm"
        screenshot.lifetime = .keepAlways
        add(screenshot)

        // 확인 카드의 버튼이 저장 버튼에 가리지 않아야 한다.
        let save = app.buttons["creatureEdit.save"]
        let isAboveSave = NSPredicate { _, _ in
            app.buttons["creatureEdit.delete.confirm"].frame.maxY <= save.frame.minY
        }
        expectation(for: isAboveSave, evaluatedWith: nil)
        waitForExpectations(timeout: 3)

        app.buttons["creatureEdit.delete.cancel"].tap()
        XCTAssertTrue(app.buttons["creatureEdit.delete"].waitForExistence(timeout: 3))
        XCTAssertFalse(app.staticTexts["creatureEdit.delete.title"].exists)
    }

    func testCreatureEditDeleteConfirmationRoutesToCreatureListPreview() {
        let app = launchCreatureEditPreview()
        app.buttons["creatureEdit.delete"].tap()
        app.buttons["creatureEdit.delete.confirm"].tap()

        XCTAssertTrue(app.staticTexts["creatureList.title"].waitForExistence(timeout: 5))
    }

    func testCreatureEditSpeciesPickerUpdatesSelectedSpecies() {
        let app = launchCreatureEditPreview()
        app.buttons["creatureEdit.species"].tap()

        let search = app.textFields["speciesPicker.search"]
        XCTAssertTrue(search.waitForExistence(timeout: 5))
        search.tap()
        search.typeText("레오")

        let species = app.buttons["speciesPicker.result.레오파드 테일 게코"]
        XCTAssertTrue(species.waitForExistence(timeout: 3))
        species.tap()

        XCTAssertTrue(app.buttons["creatureEdit.species"].label.contains("레오파드 테일 게코"))
    }

    func testCreatureEditDatePickerCanBeOpenedAndDismissed() {
        let app = launchCreatureEditPreview()
        app.buttons["creatureEdit.hatchDate"].tap()

        let done = app.buttons["creatureEdit.date.done"]
        XCTAssertTrue(done.waitForExistence(timeout: 5))
        done.tap()

        XCTAssertTrue(app.staticTexts["creatureEdit.title"].waitForExistence(timeout: 3))
    }

    private func launchCreatureEditPreview() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-creature-edit")
        app.launch()
        XCTAssertTrue(app.staticTexts["creatureEdit.title"].waitForExistence(timeout: 5))
        return app
    }

    func testWidgetLockPreviewShowsSampleCopyAndDoesNotRecordFeeding() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-widget-lock-screen")
        app.launch()

        let islandTitle = app.staticTexts["widgetLockPreview.islandTitle"]
        let date = app.staticTexts["widgetLockPreview.date"]
        XCTAssertEqual(islandTitle.label, "욱이 오늘 급여")
        // 아일랜드 글자는 카메라 영역(위 48pt) 아래에 놓인다.
        XCTAssertGreaterThanOrEqual(islandTitle.frame.minY, 48)
        XCTAssertLessThan(islandTitle.frame.maxY, date.frame.minY)
        XCTAssertEqual(date.label, "10월 20일 화요일")
        let time = app.staticTexts["widgetLockPreview.time"]
        XCTAssertEqual(time.label, "9:41")
        let lockTitle = app.staticTexts["widgetLockPreview.lock.title"]
        XCTAssertEqual(lockTitle.label, "욱이 · 오늘 급여")
        XCTAssertEqual(lockTitle.frame.minX, 100.3, accuracy: 3)

        let screenScale = app.frame.width / 390
        XCTAssertEqual(date.frame.minY, 80 * screenScale, accuracy: 4)
        XCTAssertEqual(time.frame.minY, 102 * screenScale, accuracy: 4)
        XCTAssertEqual(lockTitle.frame.minY, 220 * screenScale, accuracy: 4)
        XCTAssertEqual(app.staticTexts["widgetLockPreview.home.petName"].frame.minY, 524 * screenScale, accuracy: 5)
        XCTAssertGreaterThan(time.frame.minY, date.frame.maxY)
        XCTAssertGreaterThan(lockTitle.frame.minY, time.frame.maxY)

        XCTAssertEqual(app.staticTexts["widgetLockPreview.lock.detail"].label, "레오 2일 지남 · 하루 D-2")
        XCTAssertEqual(app.staticTexts["widgetLockPreview.home.petName"].label, "욱이")
        XCTAssertEqual(app.staticTexts["widgetLockPreview.home.status"].label, "오늘 급여")
        XCTAssertEqual(app.staticTexts["widgetLockPreview.home.hint"].label, "홈 화면 위젯 · 여러 마리면 보일 개체를 골라요")

        app.buttons["widgetLockPreview.home.completeFeeding"].tap()
        let previewAlert = app.alerts["미리보기"]
        XCTAssertTrue(previewAlert.waitForExistence(timeout: 3))
        let notice = "디자인 미리보기입니다. 실제 급여 기록이나 시스템 위젯은 변경되지 않았습니다."
        XCTAssertEqual(previewAlert.staticTexts[notice].label, notice)
        previewAlert.buttons["확인"].tap()
        XCTAssertEqual(app.staticTexts["widgetLockPreview.home.status"].label, "오늘 급여")

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma 17 widget lock preview iPhone 17e"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }

    func testPhotoHealthCheckPreviewShowsFigmaSampleContentAndLayout() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-photo-health-check")
        app.launch()

        let title = app.staticTexts["photoHealth.title"]
        XCTAssertTrue(title.waitForExistence(timeout: 5))
        XCTAssertEqual(title.label, "사진 건강 체크")
        XCTAssertEqual(app.staticTexts["photoHealth.photoTitle"].label, "욱이 · 10월 20일 사진")
        XCTAssertEqual(app.staticTexts["photoHealth.summary"].label, "5개 항목 중 확인 필요 1개")
        XCTAssertEqual(app.staticTexts["photoHealth.disclaimer"].label, "이 결과는 참고용이에요. 이상이 의심되면 특수동물 병원에 문의하\n세요.")
        XCTAssertEqual(app.buttons["photoHealth.retake"].label, "다시 찍기")
        XCTAssertEqual(app.buttons["photoHealth.createVetRecord"].label, "진료 기록 남기기")

        XCTAssertEqual(app.staticTexts["photoHealth.row.0.title"].label, "남은 허물")
        XCTAssertEqual(app.staticTexts["photoHealth.row.0.detail"].label, "발가락에 허물이 남아 보여요")
        XCTAssertEqual(app.staticTexts["photoHealth.row.0.status"].label, "확인 필요")
        XCTAssertEqual(app.staticTexts["photoHealth.row.1.title"].label, "눈 상태")
        XCTAssertEqual(app.staticTexts["photoHealth.row.1.detail"].label, "또렷하고 감기지 않았어요")
        XCTAssertEqual(app.staticTexts["photoHealth.row.1.status"].label, "양호")
        XCTAssertEqual(app.staticTexts["photoHealth.row.2.title"].label, "꼬리 두께")
        XCTAssertEqual(app.staticTexts["photoHealth.row.2.detail"].label, "이전 사진과 비슷해요")
        XCTAssertEqual(app.staticTexts["photoHealth.row.2.status"].label, "양호")
        XCTAssertEqual(app.staticTexts["photoHealth.row.3.title"].label, "체형")
        XCTAssertEqual(app.staticTexts["photoHealth.row.3.detail"].label, "척추·골반이 드러나지 않아요")
        XCTAssertEqual(app.staticTexts["photoHealth.row.3.status"].label, "양호")
        XCTAssertEqual(app.staticTexts["photoHealth.row.4.title"].label, "피부")
        XCTAssertEqual(app.staticTexts["photoHealth.row.4.detail"].label, "사진이 흐려 판단하기 어려워요")
        XCTAssertEqual(app.staticTexts["photoHealth.row.4.status"].label, "판단 불가")

        // Figma 11-1: 머리글, 결과 카드, 버튼 사이 간격
        let backCenter = app.buttons["photoHealth.back"].frame.midY
        XCTAssertEqual(app.staticTexts["photoHealth.photoTitle"].frame.midY - backCenter, 68, accuracy: 1.5)
        XCTAssertEqual(
            app.staticTexts["photoHealth.row.1.title"].frame.minY - app.staticTexts["photoHealth.row.0.title"].frame.minY,
            64, accuracy: 1
        )
        XCTAssertEqual(
            app.buttons["photoHealth.retake"].frame.minY - app.staticTexts["photoHealth.disclaimer"].frame.maxY,
            30, accuracy: 4
        )

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma 11-1 photo health check iPhone 17e"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }
    func testPhotoHealthCheckRetakeShowsPreviewOnlyNotice() {
        let app = launchPhotoHealthCheckPreview()
        app.buttons["photoHealth.retake"].tap()
        let previewAlert = app.alerts["미리보기"]
        XCTAssertTrue(previewAlert.waitForExistence(timeout: 3))
        let notice = "이 화면은 예시예요. 다시 촬영하거나 진료 기록을 저장하는 기능은 아직 연결되지 않았어요."
        XCTAssertEqual(previewAlert.staticTexts[notice].label, notice)
    }
    func testPhotoHealthCheckVetRecordShowsPreviewOnlyNotice() {
        let app = launchPhotoHealthCheckPreview()
        app.buttons["photoHealth.createVetRecord"].tap()
        let previewAlert = app.alerts["미리보기"]
        XCTAssertTrue(previewAlert.waitForExistence(timeout: 3))
        let notice = "이 화면은 예시예요. 다시 촬영하거나 진료 기록을 저장하는 기능은 아직 연결되지 않았어요."
        XCTAssertEqual(previewAlert.staticTexts[notice].label, notice)
    }
    func testPhotoHealthCheckBackReturnsToPreviewDisclosure() {
        let app = launchPhotoHealthCheckPreview()
        app.buttons["photoHealth.back"].tap()
        XCTAssertTrue(app.staticTexts["11-1 · 사진 건강 체크"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.buttons["다시 열기"].exists)
    }

    func testPhotoThemePreviewShowsFigmaContentAndStaticArtwork() {
        let app = launchPhotoThemePreview()

        XCTAssertEqual(app.staticTexts["photoTheme.title"].label, "내 사육장 사진으로")
        XCTAssertEqual(app.staticTexts["photoTheme.sourcePhoto.label"].label, "원본 사진")
        XCTAssertEqual(app.staticTexts["photoTheme.extracted.heading"].label, "읽어낸 요소")
        XCTAssertEqual(app.staticTexts["photoTheme.habitat.heading"].label, "2D 배경 미리보기")
        XCTAssertEqual(app.staticTexts["photoTheme.row.floor.title"].label, "바닥재")
        XCTAssertEqual(app.staticTexts["photoTheme.row.floor.detail"].label, "샌드 매트")
        XCTAssertEqual(app.staticTexts["photoTheme.row.wall.title"].label, "벽 색")
        XCTAssertEqual(app.staticTexts["photoTheme.row.wall.detail"].label, "짙은 회갈색")
        XCTAssertEqual(app.staticTexts["photoTheme.row.decoration.title"].label, "주요 장식")
        XCTAssertEqual(app.staticTexts["photoTheme.row.decoration.detail"].label, "바위 2 · 은신처 1 · 식물 1")
        XCTAssertTrue(app.otherElements["photoTheme.habitat"].exists)
        XCTAssertTrue(app.buttons["photoTheme.retake"].exists)
        XCTAssertTrue(app.buttons["photoTheme.usualHabitat"].exists)
        let backTop = app.buttons["photoTheme.back"].frame.minY
        let extractedHeadingTop = app.staticTexts["photoTheme.extracted.heading"].frame.minY
        // iPhone 16 and 17e have different top safe areas; preserve the design spacing
        // between the navigation control and first section instead of pinning to screen Y.
        XCTAssertTrue((58...70).contains(backTop))
        XCTAssertEqual(extractedHeadingTop - backTop, 252, accuracy: 10)
        XCTAssertEqual(app.otherElements["photoTheme.extracted"].frame.height, 197, accuracy: 2)
        XCTAssertEqual(app.otherElements["photoTheme.habitat"].frame.minY, 590, accuracy: 10)
        XCTAssertEqual(app.buttons["photoTheme.retake"].frame.minY, 762, accuracy: 10)

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma 12-1 photo theme iPhone 17e"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }

    func testAccessDeniedErrorShowsFigmaCopy() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-error-access-denied")
        app.launch()

        let title = app.staticTexts["serviceError.title"]
        XCTAssertTrue(title.waitForExistence(timeout: 5))
        XCTAssertEqual(title.label, "접근 권한이 없어요")
        XCTAssertEqual(app.staticTexts["serviceError.message"].label, "이 화면을 볼 수 있는 권한이 없어요.\n계정을 확인한 뒤 다시 시도해 주세요.")
        XCTAssertEqual(app.buttons["serviceError.action"].label, "홈으로 가기")

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma E-1 access denied"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }

    func testAccessDeniedErrorActionOpensHome() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-error-access-denied")
        app.launch()

        let action = app.buttons["serviceError.action"]
        XCTAssertTrue(action.waitForExistence(timeout: 5))
        action.tap()
        XCTAssertTrue(app.buttons["home.bottomNavigation.habitat"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts["serviceError.title"].exists)
    }

    func testAccessDeniedErrorCardMatchesFigmaLayout() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-error-access-denied")
        app.launch()

        let action = app.buttons["serviceError.action"]
        XCTAssertTrue(action.waitForExistence(timeout: 5))
        let window = app.windows.firstMatch.frame
        let title = app.staticTexts["serviceError.title"].frame
        let message = app.staticTexts["serviceError.message"].frame
        XCTAssertEqual(action.frame.width, 280, accuracy: 2)
        XCTAssertEqual(action.frame.height, 50, accuracy: 1)
        XCTAssertEqual(action.frame.midX, window.midX, accuracy: 1)
        XCTAssertEqual(title.midX, window.midX, accuracy: 1)
        XCTAssertLessThan(title.maxY, message.minY)
        XCTAssertLessThan(message.maxY, action.frame.minY)
    }

    func testPhotoThemeActionsShowNotConnectedGuidanceOnly() {
        let app = launchPhotoThemePreview()

        app.buttons["photoTheme.retake"].tap()
        let retakeNotice = app.alerts["미리보기"]
        XCTAssertTrue(retakeNotice.waitForExistence(timeout: 3))
        XCTAssertTrue(retakeNotice.staticTexts["이 화면은 예시예요. 사진을 다시 선택하는 기능은 아직 연결되지 않았어요."].exists)
        retakeNotice.buttons["확인"].tap()

        app.buttons["photoTheme.usualHabitat"].tap()
        let habitatNotice = app.alerts["미리보기"]
        XCTAssertTrue(habitatNotice.waitForExistence(timeout: 3))
        XCTAssertTrue(habitatNotice.staticTexts["이 화면은 예시예요. 평소 사육장으로 바꾸는 기능은 아직 연결되지 않았어요."].exists)
    }

    func testPhotoThemeBackReturnsToPreviewDisclosure() {
        let app = launchPhotoThemePreview()
        app.buttons["photoTheme.back"].tap()

        XCTAssertTrue(app.staticTexts["photoTheme.preview.disclosure"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.buttons["photoTheme.preview.reopen"].exists)
    }

    private func launchPhotoThemePreview() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-photo-theme")
        app.launch()

        let disclosure = app.alerts["디자인 미리보기"]
        XCTAssertTrue(disclosure.waitForExistence(timeout: 5))
        XCTAssertTrue(disclosure.staticTexts["화면의 사육장 사진과 읽어낸 정보는 예시예요. 실제 사진 선택·업로드·분석이나 사육장 설정 변경은 실행되지 않아요."].exists)
        disclosure.buttons["미리보기 열기"].tap()
        XCTAssertTrue(app.staticTexts["photoTheme.title"].waitForExistence(timeout: 3))
        return app
    }

    private func launchPhotoHealthCheckPreview() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-photo-health-check")
        app.launch()
        XCTAssertTrue(app.staticTexts["photoHealth.title"].waitForExistence(timeout: 5))
        return app
    }

    func testBatchCleaningConfirmationPreviewSupportsLocalSelectionsOnly() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-batch-cleaning-confirmation")
        app.launch()

        let title = app.staticTexts["batchCleaning.title"]
        XCTAssertTrue(title.waitForExistence(timeout: 5))
        XCTAssertEqual(title.label, "3마리 청소 기록")
        XCTAssertEqual(app.buttons["batchCleaning.back"].frame.minY, 62, accuracy: 8)
        // Keep the Figma top-position check while allowing the small device/runtime inset variance seen on iPhone 16.
        XCTAssertEqual(app.buttons["batchCleaning.mode.partial"].frame.minY, 120, accuracy: 12)
        XCTAssertEqual(app.buttons["batchCleaning.save"].frame.minY, 760, accuracy: 12)
        XCTAssertEqual(app.buttons["batchCleaning.mode.partial"].value as? String, "선택됨")
        XCTAssertEqual(app.buttons["batchCleaning.mode.full"].value as? String, "선택 안 됨")
        XCTAssertEqual(
            app.staticTexts["batchCleaning.sampleCopy"].label,
            "저장 후 5초 동안 되돌릴 수 있어요 · 하나라도 실패하면 전부 저장하지 않아요"
        )
        // Figma 10-4: 행 높이 65 + 구분선 1, 상태 버튼 높이 35, 버튼 사이 6.
        let normal = app.buttons["batchCleaning.condition.0.normal"].frame
        XCTAssertEqual(app.buttons["batchCleaning.condition.1.normal"].frame.minY - normal.minY, 66, accuracy: 1)
        XCTAssertEqual(app.buttons["batchCleaning.condition.0.soft"].frame.midX - normal.midX, 54, accuracy: 4)
        XCTAssertTrue(app.buttons["batchCleaning.save"].exists)

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma 10-4 batch cleaning confirmation iPhone 17e"
        screenshot.lifetime = .keepAlways
        add(screenshot)

        let leoSoft = app.buttons["batchCleaning.condition.0.soft"]
        let leoNormal = app.buttons["batchCleaning.condition.0.normal"]
        let wookieNormal = app.buttons["batchCleaning.condition.1.normal"]
        XCTAssertEqual(leoNormal.value as? String, "선택됨")
        XCTAssertEqual(wookieNormal.value as? String, "선택됨")
        leoSoft.tap()
        XCTAssertEqual(leoSoft.value as? String, "선택됨")
        XCTAssertEqual(leoNormal.value as? String, "선택 안 됨")
        XCTAssertEqual(wookieNormal.value as? String, "선택됨")

        app.buttons["batchCleaning.mode.full"].tap()
        let fullModeSelected = NSPredicate(format: "value == %@", "선택됨")
        let partialModeDeselected = NSPredicate(format: "value == %@", "선택 안 됨")
        expectation(for: fullModeSelected, evaluatedWith: app.buttons["batchCleaning.mode.full"])
        expectation(for: partialModeDeselected, evaluatedWith: app.buttons["batchCleaning.mode.partial"])
        waitForExpectations(timeout: 3)

        app.buttons["batchCleaning.save"].tap()
        let saveNotice = app.alerts["저장 미리보기"]
        XCTAssertTrue(saveNotice.waitForExistence(timeout: 3))
        XCTAssertTrue(saveNotice.staticTexts["저장 기능은 아직 연결되지 않았어요. 이 화면의 예시 데이터는 저장되지 않아요."].exists)
        saveNotice.buttons["확인"].tap()

        app.buttons["batchCleaning.back"].tap()
        XCTAssertTrue(app.buttons["batchCleaning.preview.reopen"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.staticTexts["batchCleaning.preview.disclosure"].exists)
    }

    func testBatchFeedingConfirmationPreviewUsesSampleStateAndExplainsSaveIsNotConnected() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-batch-feeding-confirmation")
        app.launch()

        XCTAssertTrue(app.staticTexts["batchFeeding.title"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["batchFeeding.title"].label, "3마리 급여 완료")
        XCTAssertTrue(app.staticTexts["batchFeeding.hint"].exists)
        XCTAssertEqual(app.staticTexts["batchFeeding.sampleCopy"].label, "하나라도 저장에 실패하면 전부 저장하지 않아요")
        let toast = app.descendants(matching: .any)["batchFeeding.staticToastPreview"]
        XCTAssertTrue(toast.label.contains("실제 기록은 저장되지 않았어요"))
        // Figma 10-3: 토스트 높이 44, 저장 버튼까지 12, 행 높이 107.
        XCTAssertEqual(toast.frame.height, 44, accuracy: 1)
        XCTAssertEqual(app.buttons["batchFeeding.save"].frame.minY - toast.frame.maxY, 12, accuracy: 1)
        XCTAssertEqual(
            app.staticTexts["batchFeeding.name.1"].frame.midY - app.staticTexts["batchFeeding.name.0"].frame.midY,
            107, accuracy: 1
        )
        XCTAssertEqual(app.buttons["batchFeeding.back"].frame.minY, 62, accuracy: 8)
        XCTAssertEqual(app.staticTexts["batchFeeding.hint"].frame.minY, 120, accuracy: 8)

        let leoSwitch = app.switches["batchFeeding.didNotEat.0"]
        let haruSwitch = app.switches["batchFeeding.didNotEat.2"]
        XCTAssertEqual(leoSwitch.value as? String, "0")
        XCTAssertEqual(haruSwitch.value as? String, "1")
        XCTAssertEqual(app.buttons["batchFeeding.save"].frame.minY, 760, accuracy: 12)

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma 10-3 batch feeding confirmation iPhone 17e"
        screenshot.lifetime = .keepAlways
        add(screenshot)

        leoSwitch.tap()
        XCTAssertEqual(leoSwitch.value as? String, "1")
        leoSwitch.tap()
        XCTAssertEqual(leoSwitch.value as? String, "0")

        let leoFood = app.buttons["batchFeeding.food.0"]
        XCTAssertEqual(leoFood.label, "귀뚜라미")
        leoFood.tap()
        app.collectionViews.buttons["밀웜"].tap()
        XCTAssertEqual(leoFood.label, "밀웜")

        app.buttons["batchFeeding.save"].tap()
        let saveNotice = app.alerts["저장 미리보기"]
        XCTAssertTrue(saveNotice.waitForExistence(timeout: 3))
        XCTAssertTrue(saveNotice.staticTexts["저장 기능은 아직 연결되지 않았어요. 이 화면의 예시 데이터는 저장되지 않아요."].exists)
        saveNotice.buttons["확인"].tap()

        app.buttons["batchFeeding.back"].tap()
        XCTAssertTrue(app.buttons["batchFeeding.preview.reopen"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.staticTexts["batchFeeding.preview.disclosure"].exists)
    }

    func testBatchRecordSelectionPreviewTogglesRowsAndResetsAfterCancel() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-batch-record-selection")
        app.launch()

        XCTAssertTrue(app.staticTexts["batchRecord.date"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["batchRecord.title"].label, "오늘 할 일")
        XCTAssertEqual(app.staticTexts["batchRecord.selectedCount"].label, "3마리 선택")

        let overdueRow = app.buttons.matching(
            NSPredicate(format: "label BEGINSWITH %@", "레오, 크레스티드 게코")
        ).firstMatch
        XCTAssertTrue(overdueRow.exists)
        // Figma 10-2: 행 높이 64, 아래 막대 높이 49이며 화면 아래에서 24 위.
        XCTAssertEqual(overdueRow.frame.height, 64, accuracy: 1)
        let bar = app.otherElements["batchRecord.batchBar"].frame
        XCTAssertEqual(bar.height, 49, accuracy: 1)
        XCTAssertEqual(app.frame.maxY - bar.maxY, 24, accuracy: 2)
        overdueRow.tap()
        XCTAssertEqual(app.staticTexts["batchRecord.selectedCount"].label, "2마리 선택")

        let scheduleRow = app.buttons.matching(
            NSPredicate(format: "label BEGINSWITH %@", "칼슘 더스팅, 욱이")
        ).firstMatch
        XCTAssertTrue(scheduleRow.exists)
        scheduleRow.tap()
        XCTAssertEqual(app.staticTexts["batchRecord.selectedCount"].label, "3마리 선택")

        app.buttons["batchRecord.cleaningAction"].tap()
        let cleaningNotice = app.alerts["예시 미리보기"]
        XCTAssertTrue(cleaningNotice.waitForExistence(timeout: 2))
        XCTAssertTrue(cleaningNotice.staticTexts["청소 동작은 예시 화면에서 실제 기록을 만들지 않아요."].exists)
        cleaningNotice.buttons["확인"].tap()

        app.buttons["batchRecord.feedingAction"].tap()
        let feedingNotice = app.alerts["예시 미리보기"]
        XCTAssertTrue(feedingNotice.waitForExistence(timeout: 2))
        XCTAssertTrue(feedingNotice.staticTexts["급여 완료 동작은 예시 화면에서 실제 기록을 만들지 않아요."].exists)
        feedingNotice.buttons["확인"].tap()

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma 10-2 batch record selection"
        screenshot.lifetime = .keepAlways
        add(screenshot)

        app.buttons["batchRecord.cancel"].tap()
        XCTAssertTrue(app.buttons["batchRecord.preview.reopen"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.staticTexts["batchRecord.preview.disclosure"].exists)

        app.buttons["batchRecord.preview.reopen"].tap()
        XCTAssertTrue(app.staticTexts["batchRecord.date"].waitForExistence(timeout: 3))
        XCTAssertEqual(app.staticTexts["batchRecord.selectedCount"].label, "3마리 선택")
        let resetOverdueRow = app.buttons.matching(
            NSPredicate(format: "label BEGINSWITH %@", "레오, 크레스티드 게코")
        ).firstMatch
        resetOverdueRow.tap()
        XCTAssertEqual(app.staticTexts["batchRecord.selectedCount"].label, "2마리 선택")
    }

    func testTodayTasksAllDonePreviewShowsSampleRowsAndReturnsToLauncher() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-today-tasks-all-done")
        app.launch()

        let disclosure = app.alerts["예시 미리보기"]
        XCTAssertTrue(disclosure.waitForExistence(timeout: 5))
        XCTAssertTrue(disclosure.staticTexts["날짜와 개체 이름, 완료 상태는 Figma 예시예요. 실제 개체 상태나 기록은 바뀌지 않아요."].exists)
        disclosure.buttons["계속 보기"].tap()

        XCTAssertTrue(app.staticTexts["todayTasks.date"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.staticTexts["오늘 할 일"].exists)
        XCTAssertTrue(app.buttons["todayTasks.multiSelect"].exists)
        XCTAssertTrue(app.staticTexts["todayTasks.allDone"].exists)
        XCTAssertTrue(app.staticTexts["todayTasks.dormantNotice"].exists)
        XCTAssertEqual(app.staticTexts["todayTasks.sectionCount.완료"].label, "4")
        // Figma 10-1: 행 높이 64 + 구분선 1, 안내 문구까지 14.
        XCTAssertEqual(
            app.staticTexts["todayTasks.row.leo.name"].frame.midY - app.staticTexts["todayTasks.row.wook.name"].frame.midY,
            65, accuracy: 1
        )
        XCTAssertEqual(
            app.staticTexts["todayTasks.dormantNotice"].frame.midY - app.staticTexts["todayTasks.allDone"].frame.midY,
            32, accuracy: 1
        )

        let expectedRows = [
            ("wook", "욱이", "급여 · 귀뚜라미 5마리"),
            ("leo", "레오", "급여 · 귀뚜라미 4마리"),
            ("haru", "하루", "칼슘 더스팅"),
            ("chito", "치토", "UVB 램프 점검")
        ]
        for (id, name, detail) in expectedRows {
            XCTAssertTrue(app.staticTexts["todayTasks.row.\(id).name"].exists, "Missing sample name: \(name)")
            XCTAssertTrue(app.staticTexts["todayTasks.row.\(id).detail"].exists, "Missing sample detail: \(detail)")
        }

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma 10-1 all tasks done"
        screenshot.lifetime = .keepAlways
        add(screenshot)

        app.buttons["todayTasks.multiSelect"].tap()
        let actionNotice = app.alerts["미리보기"]
        XCTAssertTrue(actionNotice.waitForExistence(timeout: 2))
        XCTAssertTrue(actionNotice.staticTexts["여러 개 선택은 화면 미리보기용 버튼이며 아직 연결되지 않았어요."].exists)
        actionNotice.buttons["확인"].tap()

        app.buttons["todayTasks.tab.records"].tap()
        XCTAssertTrue(app.alerts["미리보기"].waitForExistence(timeout: 2))
        app.alerts.buttons["확인"].tap()

        let edgeStart = app.coordinate(withNormalizedOffset: CGVector(dx: 0.01, dy: 0.5))
        let edgeEnd = app.coordinate(withNormalizedOffset: CGVector(dx: 0.4, dy: 0.5))
        edgeStart.press(forDuration: 0.05, thenDragTo: edgeEnd)

        XCTAssertTrue(app.buttons["todayTasks.preview.reopen"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.staticTexts["todayTasks.preview.disclosure"].exists)
        app.buttons["todayTasks.preview.reopen"].tap()
        XCTAssertTrue(app.staticTexts["todayTasks.date"].waitForExistence(timeout: 3))
    }

    func testTodayTasksPreviewShowsFigmaSectionsAndTogglesSchedulesLocally() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-today-tasks")
        app.launch()

        XCTAssertTrue(app.staticTexts["todayTasks.date"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["todayTasks.title"].label, "오늘 할 일")
        XCTAssertTrue(app.staticTexts["todayTasks.section.지난 급여"].exists)
        XCTAssertTrue(app.staticTexts["todayTasks.section.오늘 급여"].exists)
        XCTAssertTrue(app.staticTexts["todayTasks.section.오늘 일정"].exists)
        XCTAssertTrue(app.buttons["todayTasks.healthWarning"].exists)
        XCTAssertTrue(app.buttons["todayTasks.completed"].exists)
        XCTAssertEqual(app.staticTexts["todayTasks.row.leo.status"].label, "2일 지남")
        XCTAssertEqual(app.staticTexts["todayTasks.row.wook.status"].label, "오늘 급여")
        XCTAssertEqual(app.staticTexts["todayTasks.row.chito.status"].label, "확인 필요")

        let calcium = app.buttons["todayTasks.schedule.calcium"]
        XCTAssertTrue(calcium.exists)
        // Figma 10: 머리글 높이 33, 행 높이 64, 탭 바는 화면 아래에서 24pt 위.
        XCTAssertEqual(
            app.staticTexts["todayTasks.section.지난 급여"].frame.minY - app.staticTexts["todayTasks.date"].frame.minY,
            53, accuracy: 4
        )
        XCTAssertEqual(calcium.frame.height, 64, accuracy: 1)
        let tab = app.buttons["todayTasks.tab.habitat"].frame
        XCTAssertEqual(app.frame.maxY - tab.midY, 51, accuracy: 2)
        XCTAssertEqual(calcium.value as? String, "미완료")
        calcium.tap()
        XCTAssertEqual(calcium.value as? String, "완료")
        calcium.tap()
        XCTAssertEqual(calcium.value as? String, "미완료")

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma 10 today tasks iPhone 17e"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }

    func testTodayTasksPreviewNavigatesToBatchHealthAndCompletedScreens() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-today-tasks")
        app.launch()

        app.buttons["todayTasks.multiSelect"].tap()
        XCTAssertTrue(app.buttons["batchRecord.cancel"].waitForExistence(timeout: 4))
        app.buttons["batchRecord.cancel"].tap()
        XCTAssertTrue(app.buttons["todayTasks.multiSelect"].waitForExistence(timeout: 4))

        app.buttons["todayTasks.healthWarning"].tap()
        let warningNotice = app.alerts["미리보기"]
        XCTAssertTrue(warningNotice.waitForExistence(timeout: 4))
        XCTAssertTrue(warningNotice.staticTexts["건강 경고는 샘플 화면 안내예요. 이 미리보기에서는 경고 데이터를 확인하거나 건강 상태를 판정하지 않아요."].exists)
        warningNotice.buttons["확인"].tap()
        XCTAssertTrue(app.buttons["todayTasks.healthWarning"].exists)

        let completedSection = app.buttons["todayTasks.completed"]
        app.scrollViews.firstMatch.swipeUp()
        XCTAssertTrue(completedSection.waitForExistence(timeout: 4))
        XCTAssertTrue(completedSection.isHittable)
        completedSection.tap()
        XCTAssertTrue(app.staticTexts["todayTasks.allDone"].waitForExistence(timeout: 4))

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma 10 to 10-1 completion route"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }

    func testTodayTasksTabsOpenExistingPublishedScreens() {
        let mainTabsApp = XCUIApplication()
        mainTabsApp.launchArguments.append("--preview-today-tasks")
        mainTabsApp.launch()

        mainTabsApp.buttons["todayTasks.tab.habitat"].tap()
        XCTAssertTrue(mainTabsApp.staticTexts["home.header.title"].waitForExistence(timeout: 4))
        mainTabsApp.buttons["home.bottomNavigation.records"].tap()
        XCTAssertTrue(mainTabsApp.staticTexts["careDial.headline"].waitForExistence(timeout: 4))
        mainTabsApp.buttons["feeding.bottomNavigation.pets"].tap()
        XCTAssertTrue(mainTabsApp.staticTexts["creatureList.empty.title"].waitForExistence(timeout: 4))
        mainTabsApp.terminate()

        let profileApp = XCUIApplication()
        profileApp.launchArguments.append("--preview-today-tasks")
        profileApp.launch()
        profileApp.buttons["todayTasks.tab.profile"].tap()
        XCTAssertTrue(profileApp.staticTexts["account.title"].waitForExistence(timeout: 4))
    }

    func testTodayTasksCompletedScreenReturnsToTaskList() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-today-tasks")
        app.launch()

        let completedSection = app.buttons["todayTasks.completed"]
        app.scrollViews.firstMatch.swipeUp()
        XCTAssertTrue(completedSection.waitForExistence(timeout: 4))
        completedSection.tap()
        XCTAssertTrue(app.staticTexts["todayTasks.allDone"].waitForExistence(timeout: 4))

        let edgeStart = app.coordinate(withNormalizedOffset: CGVector(dx: 0.01, dy: 0.5))
        let edgeEnd = app.coordinate(withNormalizedOffset: CGVector(dx: 0.4, dy: 0.5))
        edgeStart.press(forDuration: 0.05, thenDragTo: edgeEnd)
        XCTAssertTrue(app.staticTexts["todayTasks.title"].waitForExistence(timeout: 4))
        XCTAssertTrue(app.buttons["todayTasks.completed"].exists)
    }

    func testVeterinarianPDFReportPreviewShowsSampleReportAndActionsStayPreviewOnly() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-vet-pdf-report")
        app.launch()

        XCTAssertTrue(app.staticTexts["vetPDF.title"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["욱이 건강 리포트"].exists)
        XCTAssertTrue(app.staticTexts["레오파드 게코 · 수컷 · 2024.07.12 해칭"].exists)
        XCTAssertTrue(app.staticTexts["2026.07–10"].exists)
        XCTAssertTrue(app.otherElements["vetPDF.weightChart"].exists)
        XCTAssertTrue(app.staticTexts["체중, 48.1g → 53.4g (+5.3g)"].exists)
        XCTAssertTrue(app.staticTexts["급여, 22회 · 안 먹음 2회"].exists)
        XCTAssertTrue(app.staticTexts["탈피, 4회 · 평균 21일 · 부분 탈피 1회"].exists)
        XCTAssertTrue(app.staticTexts["진료, 없음"].exists)
        XCTAssertTrue(app.staticTexts["꼬리친구에서 생성 · 참고용 자료예요"].exists)

        XCTAssertEqual(app.otherElements["vetPDF.weightChart"].frame.width, 298, accuracy: 1)
        assertFigmaBottomButton(app.buttons["vetPDF.save"], in: app)

        app.buttons["vetPDF.share"].tap()
        XCTAssertTrue(app.alerts["미리보기"].waitForExistence(timeout: 2))
        app.alerts.buttons["확인"].tap()

        app.buttons["vetPDF.save"].tap()
        XCTAssertTrue(app.alerts.staticTexts["디자인 미리보기로 실제 PDF 파일을 저장하지 않습니다."].waitForExistence(timeout: 2))
        app.alerts.buttons["확인"].tap()

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma 09-17 iPhone 17e"
        screenshot.lifetime = .keepAlways
        add(screenshot)

        app.buttons["vetPDF.back"].tap()
        let reopenButton = app.buttons["vetPDF.preview.reopen"]
        XCTAssertTrue(reopenButton.waitForExistence(timeout: 2))
        reopenButton.tap()
        XCTAssertTrue(app.staticTexts["vetPDF.title"].waitForExistence(timeout: 2))
    }

    func testCSVExportPreviewShowsFigmaContentAndSampleValues() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-csv-export")
        app.launch()

        XCTAssertTrue(app.staticTexts["csvExport.title"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["선택한 기간의 모든 기록"].exists)
        XCTAssertTrue(app.buttons["csvExport.period.최근 1개월"].exists)
        XCTAssertTrue(app.buttons["csvExport.period.3개월"].isSelected)
        XCTAssertTrue(app.buttons["csvExport.period.올해"].exists)
        XCTAssertTrue(app.buttons["csvExport.period.직접 선택"].exists)
        XCTAssertEqual(app.staticTexts["csvExport.startDate.value"].label, "2026.07.21")
        XCTAssertEqual(app.staticTexts["csvExport.endDate.value"].label, "2026.10.20")
        XCTAssertEqual(app.switches["csvExport.category.feedingSheddingWeight"].value as? String, "1")
        XCTAssertEqual(app.switches["csvExport.category.cleaningWasteMemo"].value as? String, "1")
        XCTAssertEqual(app.switches["csvExport.category.temperatureHumidity"].value as? String, "0")
        XCTAssertTrue(app.staticTexts["csvExport.sampleRecordCount"].label.contains("214개 · 7마리"))
        // 보이는 높이는 35pt, 누르는 영역은 위아래 4pt씩 넓다.
        XCTAssertEqual(app.buttons["csvExport.period.3개월"].frame.height, 43, accuracy: 1)
        assertFigmaBottomButton(app.buttons["csvExport.export"], in: app, inset: 25)

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma 09-16 iPhone 17e"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }

    func testNotFoundErrorShowsFigmaCopy() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-error-not-found")
        app.launch()

        let title = app.staticTexts["serviceError.title"]
        XCTAssertTrue(title.waitForExistence(timeout: 5))
        XCTAssertEqual(title.label, "화면을 찾을 수 없어요")
        XCTAssertEqual(app.staticTexts["serviceError.message"].label, "주소가 바뀌었거나 삭제된 화면이에요.\n홈에서 다시 찾아 주세요.")
        XCTAssertEqual(app.buttons["serviceError.action"].label, "홈으로 가기")

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma E-2 not found"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }

    func testNotFoundErrorActionOpensHome() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-error-not-found")
        app.launch()

        let action = app.buttons["serviceError.action"]
        XCTAssertTrue(action.waitForExistence(timeout: 5))
        action.tap()
        XCTAssertTrue(app.buttons["home.bottomNavigation.habitat"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts["serviceError.title"].exists)
    }

    func testNotFoundErrorCardMatchesFigmaLayout() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-error-not-found")
        app.launch()

        let action = app.buttons["serviceError.action"]
        XCTAssertTrue(action.waitForExistence(timeout: 5))
        let window = app.windows.firstMatch.frame
        let title = app.staticTexts["serviceError.title"].frame
        let message = app.staticTexts["serviceError.message"].frame
        XCTAssertEqual(action.frame.width, 280, accuracy: 2)
        XCTAssertEqual(action.frame.height, 50, accuracy: 1)
        XCTAssertEqual(action.frame.midX, window.midX, accuracy: 1)
        XCTAssertEqual(title.midX, window.midX, accuracy: 1)
        XCTAssertLessThan(title.maxY, message.minY)
        XCTAssertLessThan(message.maxY, action.frame.minY)
    }

    func testCSVExportPreviewSelectionsRemainLocalAndKeepSampleCount() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-csv-export")
        app.launch()

        let oneMonth = app.buttons["csvExport.period.최근 1개월"]
        XCTAssertTrue(oneMonth.waitForExistence(timeout: 5))
        oneMonth.tap()
        XCTAssertTrue(oneMonth.isSelected)

        let feeding = app.switches["csvExport.category.feedingSheddingWeight"]
        XCTAssertEqual(feeding.value as? String, "1")
        feeding.tap()
        XCTAssertEqual(feeding.value as? String, "0")
        XCTAssertTrue(app.staticTexts["csvExport.sampleRecordCount"].label.contains("214개 · 7마리"))

        app.buttons["csvExport.period.직접 선택"].tap()
        app.buttons["csvExport.startDate"].tap()
        XCTAssertTrue(app.navigationBars["시작 날짜"].waitForExistence(timeout: 3))
        app.buttons["완료"].tap()
        XCTAssertTrue(app.buttons["csvExport.period.직접 선택"].isSelected)
    }

    func testCSVExportActionShowsPreviewNoticeAndDoesNotExport() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-csv-export")
        app.launch()

        let exportButton = app.buttons["csvExport.export"]
        XCTAssertTrue(exportButton.waitForExistence(timeout: 5))
        exportButton.tap()

        let notice = app.alerts["미리보기"]
        XCTAssertTrue(notice.waitForExistence(timeout: 2))
        XCTAssertTrue(notice.staticTexts["디자인 미리보기로 실제 CSV 파일을 생성하지 않습니다."].exists)
        notice.buttons["확인"].tap()
        XCTAssertTrue(app.staticTexts["csvExport.sampleRecordCount"].exists)
    }

    func testCSVExportSheetCanBeClosedWithoutChangingUnderlyingScreen() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-csv-export")
        app.launch()

        let closeButton = app.buttons["csvExport.close"]
        XCTAssertTrue(closeButton.waitForExistence(timeout: 5))
        closeButton.tap()

        XCTAssertTrue(app.staticTexts["dataPhotos.title"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.staticTexts["csvExport.title"].waitForNonExistence(timeout: 3))
    }

    func testDataPhotosPreviewShowsFigmaContentAndSampleValues() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-data-photos")
        app.launch()

        XCTAssertTrue(app.staticTexts["dataPhotos.title"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["원본 사진"].exists)
        XCTAssertTrue(app.staticTexts["원본 사진 보관"].exists)
        XCTAssertTrue(app.staticTexts["실사풍 캐릭터 전환 때 다시 올리지 않아도 돼요"].exists)
        XCTAssertTrue(app.buttons["dataPhotos.deleteAll"].exists)
        XCTAssertTrue(app.staticTexts["현재 7장 · 약 2.1MB"].exists)
        XCTAssertTrue(app.staticTexts["dataPhotos.confirmation.title"].exists)
        XCTAssertTrue(app.staticTexts["캐릭터와 썸네일은 그대로 남아요"].exists)
        XCTAssertTrue(app.buttons["dataPhotos.delete.cancel"].exists)
        XCTAssertTrue(app.buttons["dataPhotos.delete.confirm"].exists)
        XCTAssertTrue(app.staticTexts["기록 내보내기 · 이후"].exists)
        XCTAssertTrue(app.buttons["dataPhotos.export.csv"].exists)
        XCTAssertTrue(app.buttons["dataPhotos.export.pdf"].exists)
        // Figma에서 머리글 중심은 화면 위에서 80pt 아래에 있다.
        XCTAssertEqual(app.staticTexts["dataPhotos.title"].frame.midY, 80, accuracy: 7)
        XCTAssertEqual(app.staticTexts["dataPhotos.title"].frame.midX, app.frame.midX, accuracy: 1)

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma 09-15 iPhone 17e"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }

    func testDataPhotosDeletePreviewNeverDeletesSamplePhotos() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-data-photos")
        app.launch()

        let cancel = app.buttons["dataPhotos.delete.cancel"]
        XCTAssertTrue(cancel.waitForExistence(timeout: 5))
        let confirmationTitle = app.staticTexts["dataPhotos.confirmation.title"]
        cancel.tap()
        let dismissalExpectation = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "exists == false"),
            object: confirmationTitle
        )
        XCTAssertEqual(XCTWaiter.wait(for: [dismissalExpectation], timeout: 2), .completed)

        app.buttons["dataPhotos.deleteAll"].tap()
        let confirm = app.buttons["dataPhotos.delete.confirm"]
        XCTAssertTrue(confirm.waitForExistence(timeout: 2))
        confirm.tap()

        let notice = app.alerts["미리보기"]
        XCTAssertTrue(notice.waitForExistence(timeout: 2))
        XCTAssertTrue(notice.staticTexts["미리보기에서는 원본 사진을 실제로 삭제하지 않아요."].exists)
        notice.buttons["확인"].tap()

        XCTAssertTrue(app.staticTexts["현재 7장 · 약 2.1MB"].exists)
    }

    func testDataPhotosRetentionToggleChangesOnlyPreviewState() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-data-photos")
        app.launch()

        let retentionToggle = app.switches["dataPhotos.keepOriginalPhotos"]
        XCTAssertTrue(retentionToggle.waitForExistence(timeout: 5))
        XCTAssertEqual(retentionToggle.value as? String, "1")
        retentionToggle.tap()
        XCTAssertEqual(retentionToggle.value as? String, "0")
    }

    func testDataPhotosExportActionsOnlyShowPreviewNotice() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-data-photos")
        app.launch()

        let csv = app.buttons["dataPhotos.export.csv"]
        XCTAssertTrue(csv.waitForExistence(timeout: 5))
        csv.tap()

        let notice = app.alerts["미리보기"]
        XCTAssertTrue(notice.waitForExistence(timeout: 2))
        XCTAssertTrue(notice.staticTexts["내보내기 기능은 아직 연결되지 않았어요."].exists)
        notice.buttons["확인"].tap()
    }

    func testHealthWarningSettingsPreviewShowsFigmaDefaultsAndTemperatureUnit() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-health-warning-settings")
        app.launch()

        XCTAssertTrue(app.staticTexts["healthWarning.title"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["건강 경고 기준"].exists)
        XCTAssertTrue(app.staticTexts["거식 경고"].exists)
        XCTAssertTrue(app.staticTexts["연속 안 먹음 횟수"].exists)
        XCTAssertTrue(app.staticTexts["체중 감소 경고"].exists)
        XCTAssertTrue(app.staticTexts["최근 30일 기준"].exists)
        XCTAssertTrue(app.staticTexts["묽은 변 경고"].exists)
        XCTAssertTrue(app.staticTexts["연속 횟수"].exists)
        XCTAssertTrue(app.staticTexts["단위"].exists)
        XCTAssertTrue(app.staticTexts["온도 단위"].exists)
        XCTAssertTrue(app.staticTexts["서버에는 °C로 저장돼요"].exists)
        XCTAssertEqual(app.staticTexts["healthWarning.anorexia.value"].label, "3번")
        XCTAssertEqual(app.staticTexts["healthWarning.weightLoss.value"].label, "10%")
        XCTAssertEqual(app.staticTexts["healthWarning.looseStool.value"].label, "2번")
        // 보이는 버튼은 28pt, 누르는 영역은 44pt다.
        XCTAssertEqual(app.buttons["healthWarning.anorexia.increment"].frame.height, 44, accuracy: 1)
        XCTAssertEqual(app.buttons["healthWarning.temperatureUnit.celsius"].value as? String, "선택됨")
        XCTAssertEqual(app.buttons["healthWarning.temperatureUnit.fahrenheit"].value as? String, "선택 안 됨")

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma 09-14 iPhone 17e"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }

    func testHealthWarningSettingsControlsUpdateLocallyAndRespectLowerBound() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-health-warning-settings")
        app.launch()

        let anorexiaValue = app.staticTexts["healthWarning.anorexia.value"]
        let weightLossValue = app.staticTexts["healthWarning.weightLoss.value"]
        let looseStoolValue = app.staticTexts["healthWarning.looseStool.value"]
        let anorexiaDecrement = app.buttons["healthWarning.anorexia.decrement"]

        XCTAssertTrue(anorexiaValue.waitForExistence(timeout: 5))
        app.buttons["healthWarning.anorexia.increment"].tap()
        XCTAssertEqual(anorexiaValue.label, "4번")
        app.buttons["healthWarning.weightLoss.increment"].tap()
        XCTAssertEqual(weightLossValue.label, "11%")
        app.buttons["healthWarning.looseStool.increment"].tap()
        XCTAssertEqual(looseStoolValue.label, "3번")

        for _ in 0..<4 { anorexiaDecrement.tap() }
        XCTAssertEqual(anorexiaValue.label, "0번")
        XCTAssertFalse(anorexiaDecrement.isEnabled)

        let fahrenheit = app.buttons["healthWarning.temperatureUnit.fahrenheit"]
        XCTAssertTrue(fahrenheit.waitForExistence(timeout: 5))
        XCTAssertTrue(fahrenheit.isHittable)
        fahrenheit.tap()
        XCTAssertEqual(fahrenheit.value as? String, "선택됨")
        XCTAssertEqual(app.buttons["healthWarning.temperatureUnit.celsius"].value as? String, "선택 안 됨")
    }

    func testContactInquiryPreviewShowsTheFigmaFormAndDefaults() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-contact-inquiry")
        app.launch()

        XCTAssertTrue(app.staticTexts["inquiry.title"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["inquiry.type.label"].exists)
        XCTAssertTrue(app.buttons["inquiry.type.appError"].exists)
        XCTAssertTrue(app.buttons["inquiry.type.character"].exists)
        XCTAssertTrue(app.buttons["inquiry.type.account"].exists)
        XCTAssertTrue(app.buttons["inquiry.type.suggestion"].exists)
        XCTAssertTrue(app.textFields["inquiry.subject"].exists)
        XCTAssertTrue(app.textViews["inquiry.message"].exists)
        XCTAssertTrue(app.buttons["inquiry.attach"].exists)
        XCTAssertTrue(app.staticTexts["inquiry.replyEmailNote"].exists)
        assertFigmaBottomButton(app.buttons["inquiry.send"], in: app)
        XCTAssertEqual(app.buttons["inquiry.attach"].frame.height, 46, accuracy: 1)
        XCTAssertEqual(app.buttons["inquiry.type.appError"].value as? String, "선택됨")
    }

    func testContactInquiryCanChangeCategoryAndEditBothFields() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-contact-inquiry")
        app.launch()

        let characterType = app.buttons["inquiry.type.character"]
        XCTAssertTrue(characterType.waitForExistence(timeout: 5))
        characterType.tap()
        XCTAssertEqual(characterType.value as? String, "선택됨")

        let subject = app.textFields["inquiry.subject"]
        subject.tap()
        subject.typeText("앱이 느려요")

        let message = app.textViews["inquiry.message"]
        message.tap()
        message.typeText("사용 중 오류가 발생해요.")

        XCTAssertTrue(app.staticTexts["inquiry.message.characterCount"].exists)
        XCTAssertEqual(message.value as? String, "사용 중 오류가 발생해요.")
    }

    func testContactInquiryActionsDoNotAccessPhotosOrSendContent() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-contact-inquiry")
        app.launch()

        app.buttons["inquiry.attach"].tap()
        let attachmentAlert = app.alerts["첨부 기능 안내"]
        XCTAssertTrue(attachmentAlert.waitForExistence(timeout: 2))
        app.alerts.buttons["확인"].tap()

        let message = app.textViews["inquiry.message"]
        XCTAssertTrue(message.waitForExistence(timeout: 5))
        message.tap()
        message.typeText("화면에 남아 있어야 하는 문의 내용")

        app.buttons["inquiry.send"].tap()
        let sendAlert = app.alerts["문의 전송 안내"]
        XCTAssertTrue(sendAlert.waitForExistence(timeout: 2))
        app.alerts.buttons["확인"].tap()
    }

    func testNetworkErrorShowsFigmaCopy() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-error-network")
        app.launch()

        let title = app.staticTexts["serviceError.title"]
        XCTAssertTrue(title.waitForExistence(timeout: 5))
        XCTAssertEqual(title.label, "인터넷에 연결할 수 없어요")
        XCTAssertEqual(app.staticTexts["serviceError.message"].label, "연결 상태를 확인한 뒤\n다시 시도해 주세요.")
        XCTAssertEqual(app.buttons["serviceError.action"].label, "다시 시도")

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma E-3 network error"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }

    func testNetworkErrorRetryLeavesTheErrorScreen() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-error-network")
        app.launch()

        let action = app.buttons["serviceError.action"]
        XCTAssertTrue(action.waitForExistence(timeout: 5))
        action.tap()
        let reopen = app.buttons["serviceError.preview.reopen"]
        XCTAssertTrue(reopen.waitForExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts["serviceError.title"].exists)
        reopen.tap()
        XCTAssertTrue(app.staticTexts["serviceError.title"].waitForExistence(timeout: 5))
    }

    func testNetworkErrorCardMatchesFigmaLayout() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-error-network")
        app.launch()

        let action = app.buttons["serviceError.action"]
        XCTAssertTrue(action.waitForExistence(timeout: 5))
        let window = app.windows.firstMatch.frame
        let title = app.staticTexts["serviceError.title"].frame
        let message = app.staticTexts["serviceError.message"].frame
        XCTAssertEqual(action.frame.width, 280, accuracy: 2)
        XCTAssertEqual(action.frame.height, 50, accuracy: 1)
        XCTAssertEqual(action.frame.midX, window.midX, accuracy: 1)
        XCTAssertEqual(title.midX, window.midX, accuracy: 1)
        XCTAssertLessThan(title.maxY, message.minY)
        XCTAssertLessThan(message.maxY, action.frame.minY)
    }

    func testNoticeListPreviewShowsFigmaRowsAndUnreadStates() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-notice-list")
        app.launch()

        XCTAssertTrue(app.staticTexts["noticeList.title"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["noticeList.row.꼬리친구 1.0이 출시됐어요"].exists)
        XCTAssertTrue(app.buttons["noticeList.row.사진 캐릭터 생성 품질 개선"].exists)
        XCTAssertTrue(app.buttons["noticeList.row.개인정보 처리방침 개정 안내"].exists)
        XCTAssertTrue(app.buttons["noticeList.row.서버 점검 안내 (11/12 02:00–04:00)"].exists)
        XCTAssertTrue(app.buttons["noticeList.back"].exists)
        let firstRow = app.buttons["noticeList.row.꼬리친구 1.0이 출시됐어요"]
        XCTAssertEqual(firstRow.frame.height, 63, accuracy: 1)
        XCTAssertEqual(firstRow.frame.width, min(app.frame.width, 390) - 50, accuracy: 1)
    }

    func testNoticeListRowOpensFigmaNoticeDetailAndReturnsToList() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-notice-list")
        app.launch()

        let row = app.buttons["noticeList.row.꼬리친구 1.0이 출시됐어요"]
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        row.tap()

        XCTAssertTrue(app.staticTexts["noticeDetail.title"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["noticeDetail.title"].label, "꼬리친구 1.0이 출시됐어요")
        XCTAssertEqual(app.staticTexts["noticeDetail.date"].label, "2026.11.01")
        XCTAssertTrue(app.otherElements["noticeDetail.cover"].exists)
        XCTAssertTrue(app.staticTexts["noticeDetail.body.intro"].exists)
        XCTAssertTrue(app.staticTexts["noticeDetail.body.features"].exists)
        let cover = app.otherElements["noticeDetail.cover"].frame
        XCTAssertEqual(cover.height, 150, accuracy: 1)
        XCTAssertEqual(cover.width, min(app.frame.width, 390) - 90, accuracy: 1)
        XCTAssertEqual(
            app.staticTexts["noticeDetail.body.features"].frame.midY - app.staticTexts["noticeDetail.body.intro"].frame.midY,
            50, accuracy: 1
        )

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma 09-13 iPhone 17e"
        screenshot.lifetime = .keepAlways
        add(screenshot)

        app.buttons["noticeDetail.back"].tap()
        XCTAssertTrue(app.staticTexts["noticeList.title"].waitForExistence(timeout: 3))
    }

    func testWithdrawalFinalConfirmationPreviewShowsFigmaCopyAndActions() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-withdrawal-final-confirmation")
        app.launch()

        let confirm = app.buttons["withdrawalFinalConfirmation.confirm"]
        XCTAssertTrue(confirm.waitForExistence(timeout: 5))
        XCTAssertEqual(confirm.frame.maxY, app.frame.midY + 57, accuracy: 2)

        XCTAssertTrue(app.staticTexts["withdrawalFinalConfirmation.title"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["withdrawalFinalConfirmation.message"].exists)
        XCTAssertTrue(app.buttons["withdrawalFinalConfirmation.cancel"].exists)
        XCTAssertTrue(app.buttons["withdrawalFinalConfirmation.confirm"].exists)
    }

    func testWithdrawalFinalConfirmationCancelReturnsToWithdrawalScreen() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-withdrawal-final-confirmation")
        app.launch()

        let cancel = app.buttons["withdrawalFinalConfirmation.cancel"]
        XCTAssertTrue(cancel.waitForExistence(timeout: 5))
        cancel.tap()

        XCTAssertTrue(app.staticTexts["accountWithdrawal.title"].waitForExistence(timeout: 2))
        XCTAssertFalse(app.staticTexts["withdrawalFinalConfirmation.title"].exists)
    }

    func testWithdrawalFinalConfirmationPreviewDoesNotDeleteAccount() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-withdrawal-final-confirmation")
        app.launch()

        let confirm = app.buttons["withdrawalFinalConfirmation.confirm"]
        XCTAssertTrue(confirm.waitForExistence(timeout: 5))
        confirm.tap()

        let notice = app.alerts["미리보기"]
        XCTAssertTrue(notice.waitForExistence(timeout: 2))
        XCTAssertTrue(notice.staticTexts["미리보기에서는 실제 회원 탈퇴를 실행하지 않아요."].exists)
        notice.buttons["확인"].tap()
        XCTAssertTrue(app.buttons["withdrawalFinalConfirmation.confirm"].exists)
    }

    func testAccountWithdrawalPreviewShowsFigmaCopyAndControls() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-account-withdrawal")
        app.launch()

        XCTAssertTrue(app.staticTexts["accountWithdrawal.title"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["accountWithdrawal.subtitle"].exists)
        XCTAssertTrue(app.staticTexts["친구 7마리와 캐릭터가 모두 삭제돼요"].exists)
        XCTAssertTrue(app.buttons["accountWithdrawal.reason.stoppedKeepingReptiles"].exists)
        XCTAssertTrue(app.buttons["accountWithdrawal.acknowledgement"].exists)
        let submit = app.buttons["accountWithdrawal.submit"]
        XCTAssertEqual(submit.frame.height, 48, accuracy: 1)
        XCTAssertEqual(app.frame.maxY - submit.frame.maxY, 34, accuracy: 2)
    }

    func testAccountWithdrawalPreviewStartsWithFigmaDefaults() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-account-withdrawal")
        app.launch()

        XCTAssertTrue(app.staticTexts["accountWithdrawal.title"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.buttons["accountWithdrawal.reason.stoppedKeepingReptiles"].value as? String, "선택됨")
        XCTAssertEqual(app.buttons["accountWithdrawal.acknowledgement"].value as? String, "선택됨")
        XCTAssertTrue(app.buttons["accountWithdrawal.submit"].isEnabled)
    }

    func testAccountWithdrawalPreviewCanChangeOptionalReason() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-account-withdrawal")
        app.launch()

        XCTAssertTrue(app.staticTexts["accountWithdrawal.title"].waitForExistence(timeout: 5))
        let firstReason = app.buttons["accountWithdrawal.reason.stoppedKeepingReptiles"]
        let secondReason = app.buttons["accountWithdrawal.reason.missingFeatures"]
        secondReason.tap()

        XCTAssertEqual(secondReason.value as? String, "선택됨")
        XCTAssertEqual(firstReason.value as? String, "선택 안 됨")
    }

    func testAccountWithdrawalPreviewRequiresAcknowledgementToContinue() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-account-withdrawal")
        app.launch()

        XCTAssertTrue(app.staticTexts["accountWithdrawal.title"].waitForExistence(timeout: 5))
        let acknowledgement = app.buttons["accountWithdrawal.acknowledgement"]
        let submit = app.buttons["accountWithdrawal.submit"]

        acknowledgement.tap()
        XCTAssertFalse(submit.isEnabled)
        acknowledgement.tap()
        XCTAssertTrue(submit.isEnabled)
    }

    func testAccountWithdrawalPreviewCanCancelFinalConfirmationAndPreserveFormState() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-account-withdrawal")
        app.launch()

        let alternateReason = app.buttons["accountWithdrawal.reason.missingFeatures"]
        XCTAssertTrue(alternateReason.waitForExistence(timeout: 5))
        alternateReason.tap()
        XCTAssertEqual(alternateReason.value as? String, "선택됨")

        let submit = app.buttons["accountWithdrawal.submit"]
        XCTAssertTrue(submit.exists)
        submit.tap()

        XCTAssertTrue(app.staticTexts["withdrawalFinalConfirmation.title"].waitForExistence(timeout: 2))
        XCTAssertTrue(app.staticTexts["withdrawalFinalConfirmation.message"].exists)
        app.buttons["withdrawalFinalConfirmation.cancel"].tap()

        XCTAssertTrue(app.staticTexts["accountWithdrawal.title"].waitForExistence(timeout: 2))
        XCTAssertEqual(app.buttons["accountWithdrawal.reason.missingFeatures"].value as? String, "선택됨")
    }

    func testAccountWithdrawalPreviewDoesNotDeleteAccount() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-account-withdrawal")
        app.launch()

        let submit = app.buttons["accountWithdrawal.submit"]
        XCTAssertTrue(submit.waitForExistence(timeout: 5))
        submit.tap()

        let confirm = app.buttons["withdrawalFinalConfirmation.confirm"]
        XCTAssertTrue(confirm.waitForExistence(timeout: 2))
        confirm.tap()

        let previewNotice = app.alerts["미리보기"]
        XCTAssertTrue(previewNotice.waitForExistence(timeout: 3))
        XCTAssertTrue(previewNotice.staticTexts["미리보기에서는 실제 회원 탈퇴를 실행하지 않아요."].exists)
        previewNotice.buttons["확인"].tap()
        XCTAssertTrue(app.staticTexts["withdrawalFinalConfirmation.title"].exists)
        XCTAssertTrue(app.buttons["withdrawalFinalConfirmation.confirm"].exists)
        app.buttons["withdrawalFinalConfirmation.cancel"].tap()
        XCTAssertTrue(app.staticTexts["accountWithdrawal.title"].waitForExistence(timeout: 2))
    }

    func testAccountWithdrawalPreviewBackReturnsToAccountManagement() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-account-withdrawal")
        app.launch()

        XCTAssertTrue(app.staticTexts["accountWithdrawal.title"].waitForExistence(timeout: 5))
        app.buttons["accountWithdrawal.back"].tap()

        XCTAssertTrue(app.staticTexts["account.title"].waitForExistence(timeout: 2))
    }

    func testSessionExpiredErrorShowsFigmaCopy() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-error-session-expired")
        app.launch()

        let title = app.staticTexts["serviceError.title"]
        XCTAssertTrue(title.waitForExistence(timeout: 5))
        XCTAssertEqual(title.label, "로그인이 만료됐어요")
        XCTAssertEqual(app.staticTexts["serviceError.message"].label, "안전을 위해 로그인 시간이 끝났어요.\n다시 로그인해 주세요.")
        XCTAssertEqual(app.buttons["serviceError.action"].label, "다시 로그인")

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma E-4 session expired"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }

    func testSessionExpiredErrorActionOpensLogin() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-error-session-expired")
        app.launch()

        let action = app.buttons["serviceError.action"]
        XCTAssertTrue(action.waitForExistence(timeout: 5))
        action.tap()
        XCTAssertTrue(app.buttons["login.apple.button"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts["serviceError.title"].exists)
    }

    func testSessionExpiredErrorCardMatchesFigmaLayout() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-error-session-expired")
        app.launch()

        let action = app.buttons["serviceError.action"]
        XCTAssertTrue(action.waitForExistence(timeout: 5))
        let window = app.windows.firstMatch.frame
        let title = app.staticTexts["serviceError.title"].frame
        let message = app.staticTexts["serviceError.message"].frame
        XCTAssertEqual(action.frame.width, 280, accuracy: 2)
        XCTAssertEqual(action.frame.height, 50, accuracy: 1)
        XCTAssertEqual(action.frame.midX, window.midX, accuracy: 1)
        XCTAssertEqual(title.midX, window.midX, accuracy: 1)
        XCTAssertLessThan(title.maxY, message.minY)
        XCTAssertLessThan(message.maxY, action.frame.minY)
    }

    func testLogoutConfirmationPreviewCanCancelAndReturnToAccountManagement() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-logout-confirmation")
        app.launch()

        XCTAssertTrue(app.staticTexts["logoutConfirmation.title"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["logoutConfirmation.message"].exists)
        XCTAssertTrue(app.buttons["logoutConfirmation.cancel"].exists)
        XCTAssertTrue(app.buttons["logoutConfirmation.confirm"].exists)
        XCTAssertTrue(app.buttons["logoutConfirmation.cancel"].isHittable)

        app.buttons["logoutConfirmation.cancel"].tap()

        XCTAssertTrue(app.staticTexts["account.title"].waitForExistence(timeout: 2))
        let confirmationTitle = app.staticTexts["logoutConfirmation.title"]
        let confirmationDismissed = expectation(
            for: NSPredicate(format: "exists == false"),
            evaluatedWith: confirmationTitle
        )
        wait(for: [confirmationDismissed], timeout: 2)

        let logoutRow = app.buttons["account.logout"]
        XCTAssertTrue(logoutRow.waitForExistence(timeout: 2))
        XCTAssertTrue(logoutRow.isHittable)
        logoutRow.tap()

        XCTAssertTrue(app.staticTexts["logoutConfirmation.title"].waitForExistence(timeout: 2))
        XCTAssertTrue(app.buttons["logoutConfirmation.cancel"].exists)
        XCTAssertTrue(app.buttons["logoutConfirmation.confirm"].exists)
    }

    func testLogoutConfirmationPreviewDoesNotLogOut() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-logout-confirmation")
        app.launch()

        XCTAssertTrue(app.buttons["logoutConfirmation.confirm"].waitForExistence(timeout: 5))
        app.buttons["logoutConfirmation.confirm"].tap()

        XCTAssertTrue(app.alerts["로그아웃 미리보기"].waitForExistence(timeout: 2))
        app.alerts.buttons["확인"].tap()
        XCTAssertTrue(app.buttons["logoutConfirmation.confirm"].exists)
    }

    func testAccountManagementPreviewRoutesLogoutAndCancelReturnsToAccount() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-account-management")
        app.launch()

        XCTAssertTrue(app.staticTexts["계정 관리"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["로그인 정보"].exists)
        XCTAssertTrue(app.staticTexts["카카오"].exists)
        XCTAssertTrue(app.staticTexts["연결됨 · 2025년 9월 6일 가입"].exists)

        XCTAssertEqual(app.buttons["account.logout"].frame.height, 47, accuracy: 1)

        app.buttons["account.logout"].tap()
        XCTAssertTrue(app.staticTexts["logoutConfirmation.title"].waitForExistence(timeout: 2))
        XCTAssertTrue(app.buttons["logoutConfirmation.cancel"].exists)
        XCTAssertTrue(app.buttons["logoutConfirmation.confirm"].exists)
        // Figma에서 확인 창은 높이 148로 화면 가운데에 있고, 버튼은 창 아래에서 17pt 위에 있다.
        XCTAssertEqual(app.buttons["logoutConfirmation.confirm"].frame.maxY, app.frame.midY + 57, accuracy: 2)
        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma 09-3 to 09-4 logout confirmation iPhone 17e"
        screenshot.lifetime = .keepAlways
        add(screenshot)
        app.buttons["logoutConfirmation.cancel"].tap()

        XCTAssertTrue(app.staticTexts["account.title"].waitForExistence(timeout: 2))
        XCTAssertTrue(app.buttons["account.logout"].exists)
    }

    func testAccountManagementLogoutConfirmShowsSafePreviewNoticeWithoutLoggingOut() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-account-management")
        app.launch()

        app.buttons["account.logout"].tap()
        let confirm = app.buttons["logoutConfirmation.confirm"]
        XCTAssertTrue(confirm.waitForExistence(timeout: 3))
        confirm.tap()

        let notice = app.alerts["로그아웃 미리보기"]
        XCTAssertTrue(notice.waitForExistence(timeout: 2))
        XCTAssertTrue(notice.staticTexts["미리보기에서는 실제 로그아웃을 실행하지 않아요."].exists)
        notice.buttons["확인"].tap()

        XCTAssertTrue(confirm.waitForExistence(timeout: 2))
        app.buttons["logoutConfirmation.cancel"].tap()
        XCTAssertTrue(app.staticTexts["account.title"].waitForExistence(timeout: 2))
        XCTAssertTrue(app.buttons["account.logout"].exists)
    }

    func testAccountManagementPreviewRoutesWithdrawalAndBackReturnsToAccount() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-account-management")
        app.launch()

        app.buttons["account.withdrawal"].tap()
        XCTAssertTrue(app.staticTexts["accountWithdrawal.title"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.buttons["accountWithdrawal.submit"].exists)
        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma 09-3 to 09-5 withdrawal iPhone 17e"
        screenshot.lifetime = .keepAlways
        add(screenshot)

        app.buttons["accountWithdrawal.back"].tap()
        XCTAssertTrue(app.staticTexts["account.title"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.buttons["account.withdrawal"].exists)
    }

    func testHabitatThemePreviewShowsCurrentAndUnavailableThemes() {
        let app = launchHabitatThemePreview()

        XCTAssertTrue(app.staticTexts["사육장 테마"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["개체 상세 맨 위 사육장 배경이 바뀌어요"].exists)
        XCTAssertTrue(app.buttons["habitatTheme.desert"].exists)
        XCTAssertTrue(app.buttons["habitatTheme.rainforest"].exists)
        XCTAssertEqual(app.buttons["habitatTheme.desert"].label, "사막, 사용 중")
        XCTAssertEqual(app.buttons["habitatTheme.desert"].frame.height, 145, accuracy: 2)
        XCTAssertEqual(app.buttons["habitatTheme.rockyCanyon"].frame.height, 149, accuracy: 2)

        app.buttons["habitatTheme.rainforest"].tap()
        let toast = app.buttons["habitatTheme.toast"]
        XCTAssertTrue(toast.waitForExistence(timeout: 5))
        XCTAssertEqual(toast.label, "준비 중인 기능이에요 · 다음 업데이트에서 만나요")
        let expectedMinX = 61 + (app.frame.width - 390) / 2
        let expectedMinY = 694 + (app.frame.height - 844)
        XCTAssertEqual(toast.frame.minX, expectedMinX, accuracy: 2)
        XCTAssertEqual(toast.frame.minY, expectedMinY, accuracy: 3)
        XCTAssertEqual(toast.frame.width, 268, accuracy: 2)
        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma 09-2 coming-soon toast iPhone 17e"
        screenshot.lifetime = .keepAlways
        add(screenshot)

        toast.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        XCTAssertFalse(toast.waitForExistence(timeout: 0.3))
    }

    func testHabitatThemeCustomPhotoShowsFigmaComingSoonToast() {
        let app = launchHabitatThemePreview()

        let customPhoto = app.buttons["habitatTheme.customPhoto"]
        XCTAssertTrue(customPhoto.waitForExistence(timeout: 5))
        customPhoto.tap()

        let toast = app.buttons["habitatTheme.toast"]
        XCTAssertTrue(toast.waitForExistence(timeout: 5))
        XCTAssertEqual(toast.label, "준비 중인 기능이에요 · 다음 업데이트에서 만나요")
    }

    func testHabitatThemeComingSoonToastAutomaticallyDismisses() {
        let app = launchHabitatThemePreview(holdToast: false)

        app.buttons["habitatTheme.rainforest"].tap()
        let toast = app.buttons["habitatTheme.toast"]
        XCTAssertTrue(toast.waitForExistence(timeout: 5))
        let toastDismissed = expectation(for: NSPredicate(format: "exists == false"), evaluatedWith: toast)
        wait(for: [toastDismissed], timeout: 10)
    }

    func testHabitatThemeOtherUnavailableCardsKeepLegacyToast() {
        let app = launchHabitatThemePreview()

        app.buttons["habitatTheme.rockyCanyon"].tap()
        XCTAssertTrue(app.staticTexts["habitatTheme.toast"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["habitatTheme.toast"].label, "준비 중")
    }

    func testNotificationSettingsPreviewUpdatesTogglesAndOpensTimePickers() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-notification-settings")
        app.launch()

        let feeding = app.switches["notification.feeding"]
        let shedding = app.switches["notification.shedding"]
        let weight = app.switches["notification.weight"]
        let growthNews = app.switches["notification.growthNews"]
        let events = app.switches["notification.events"]

        XCTAssertTrue(app.staticTexts["알림 설정"].waitForExistence(timeout: 5))
        XCTAssertEqual(feeding.value as? String, "1")
        XCTAssertEqual(shedding.value as? String, "1")
        XCTAssertEqual(weight.value as? String, "0")
        XCTAssertEqual(growthNews.value as? String, "1")
        XCTAssertEqual(events.value as? String, "0")
        XCTAssertEqual(feeding.frame.width, 40, accuracy: 1)
        XCTAssertEqual(feeding.frame.height, 24, accuracy: 1)
        XCTAssertEqual(app.buttons["notification.feedingTime"].frame.height, 47, accuracy: 1)
        XCTAssertTrue(app.buttons["notification.feedingTime"].label.contains("오후 8:00"))
        XCTAssertEqual(app.buttons["notification.quietHours"].label, "방해 금지 시간, 22:00부터 08:00까지")

        weight.tap()
        let weightEnabled = expectation(
            for: NSPredicate(format: "value == %@", "1"),
            evaluatedWith: weight
        )
        wait(for: [weightEnabled], timeout: 3)
        XCTAssertEqual(weight.value as? String, "1")
        events.tap()
        let eventsEnabled = expectation(
            for: NSPredicate(format: "value == %@", "1"),
            evaluatedWith: events
        )
        wait(for: [eventsEnabled], timeout: 3)
        XCTAssertEqual(events.value as? String, "1")

        app.buttons["notification.feedingTime"].tap()
        XCTAssertTrue(app.staticTexts["notification.time.feeding.title"].waitForExistence(timeout: 3))
        XCTAssertEqual(app.staticTexts["notification.time.feeding.subtitle"].label, "급여 알림을 받을 시간")
        XCTAssertTrue(app.buttons["notification.time.feeding.period.value.pm"].exists)
        XCTAssertTrue(app.buttons["notification.time.feeding.hour.value.8"].exists)
        XCTAssertTrue(app.buttons["notification.time.feeding.minute.value.00"].exists)
        XCTAssertTrue(app.buttons["notification.time.feeding.minute.value.05"].exists)
        XCTAssertFalse(app.buttons["notification.time.feeding.minute.value.55"].exists)
        // 보이는 크기는 36pt, 누르는 영역은 44pt다.
        let close = app.buttons["notification.time.feeding.close"]
        XCTAssertEqual(close.frame.width, 44, accuracy: 1)
        XCTAssertEqual(close.frame.height, 44, accuracy: 1)
        close.tap()
        XCTAssertTrue(app.staticTexts["notification.time.feeding.title"].waitForNonExistence(timeout: 2))

        app.buttons["notification.quietHours"].tap()
        XCTAssertTrue(app.datePickers["notification.time.quietStartPicker"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.datePickers["notification.time.quietEndPicker"].exists)
        app.buttons["notification.time.done"].tap()
    }

    func testNotificationFeedingTimePickerCloseDiscardsDraftAndReturnsToSettings() {
        let app = launchNotificationSettingsPreview()
        let timeRow = app.buttons["notification.feedingTime"]
        let originalTimeLabel = timeRow.label

        timeRow.tap()
        let hourNine = app.buttons["notification.time.feeding.hour.value.9"]
        XCTAssertTrue(hourNine.waitForExistence(timeout: 3))
        hourNine.tap()
        XCTAssertEqual(hourNine.value as? String, "선택됨")
        app.buttons["notification.time.feeding.close"].tap()

        XCTAssertTrue(app.staticTexts["알림 설정"].waitForExistence(timeout: 3))
        XCTAssertFalse(app.staticTexts["notification.time.feeding.title"].exists)
        XCTAssertEqual(timeRow.label, originalTimeLabel)

        timeRow.tap()
        let originalHour = app.buttons["notification.time.feeding.hour.value.8"]
        XCTAssertTrue(originalHour.waitForExistence(timeout: 3))
        XCTAssertEqual(originalHour.value as? String, "선택됨")
    }

    func testNotificationFeedingTimePickerConfirmAppliesWheelChangesAndReturnsToSettings() {
        let app = launchNotificationSettingsPreview()
        app.buttons["notification.feedingTime"].tap()

        let periodAm = app.buttons["notification.time.feeding.period.value.am"]
        let periodPm = app.buttons["notification.time.feeding.period.value.pm"]
        let periodColumn = app.descendants(matching: .any)
            .matching(identifier: "notification.time.feeding.period")
            .firstMatch
        let hourNine = app.buttons["notification.time.feeding.hour.value.9"]
        let minuteFifteen = app.buttons["notification.time.feeding.minute.value.15"]
        XCTAssertTrue(periodAm.waitForExistence(timeout: 3))
        XCTAssertTrue(periodPm.exists)
        XCTAssertTrue(hourNine.exists)
        XCTAssertTrue(minuteFifteen.exists)
        let confirm = app.buttons["notification.time.feeding.confirm"]
        assertSheetReachesBottomEdge(saveButton: confirm, in: app)
        XCTAssertEqual(confirm.frame.height, 48, accuracy: 1)
        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma 09-12 feeding notification time overlay iPhone 17e"
        screenshot.lifetime = .keepAlways
        add(screenshot)

        periodColumn.swipeDown()
        XCTAssertEqual(periodAm.value as? String, "선택됨")
        XCTAssertEqual(confirm.value as? String, "오전, 8:00")
        periodPm.tap()
        XCTAssertEqual(periodPm.value as? String, "선택됨")
        XCTAssertEqual(confirm.value as? String, "오후, 8:00")
        periodAm.tap()
        XCTAssertEqual(periodAm.value as? String, "선택됨")
        XCTAssertEqual(confirm.value as? String, "오전, 8:00")
        hourNine.tap()
        minuteFifteen.tap()
        XCTAssertEqual(hourNine.value as? String, "선택됨")
        XCTAssertEqual(minuteFifteen.value as? String, "선택됨")
        XCTAssertEqual(confirm.value as? String, "오전, 9:15")

        confirm.tap()

        XCTAssertTrue(app.staticTexts["알림 설정"].waitForExistence(timeout: 3))
        XCTAssertFalse(app.staticTexts["notification.time.feeding.title"].exists)
        let updatedTime = app.buttons.matching(identifier: "notification.feedingTime")
            .matching(NSPredicate(format: "label CONTAINS %@", "9:15"))
            .firstMatch
        XCTAssertTrue(
            updatedTime.waitForExistence(timeout: 3),
            "Applied feeding time row label was: \(app.buttons["notification.feedingTime"].label)"
        )
    }

    func testNotificationPermissionOffPreviewShowsFigmaContentAndSampleRows() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-notification-permission-off")
        app.launch()

        XCTAssertTrue(app.staticTexts["notificationPermissionOff.title"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["notificationPermissionOff.banner.title"].label, "알림이 꺼져 있어요")
        XCTAssertEqual(
            app.staticTexts["notificationPermissionOff.banner.message"].label,
            "기기 설정에서 알림을 켜야 급여일과 탈피 예정일을 알려드릴 수 있어요"
        )
        XCTAssertTrue(app.buttons["notificationPermissionOff.openSettings"].exists)
        XCTAssertTrue(app.staticTexts["급여 알림"].exists)
        XCTAssertTrue(app.staticTexts["오후 8:00"].exists)
        XCTAssertTrue(app.staticTexts["방해 금지 시간"].exists)

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma 09-1a notification permission off iPhone 17e"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }

    func testNotificationPermissionOffPreviewDisablesEverySettingControl() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-notification-permission-off")
        app.launch()

        XCTAssertTrue(app.staticTexts["notificationPermissionOff.title"].waitForExistence(timeout: 5))
        let values: [(String, String)] = [
            ("notification.feeding", "1"),
            ("notification.shedding", "1"),
            ("notification.weight", "0"),
            ("notification.growthNews", "1"),
            ("notification.events", "0")
        ]
        for (identifier, expectedValue) in values {
            let toggle = app.switches[identifier]
            XCTAssertTrue(toggle.exists, "Missing disabled setting \(identifier)")
            XCTAssertFalse(toggle.isEnabled, "\(identifier) must be disabled when permission is off")
            XCTAssertEqual(toggle.value as? String, expectedValue)
        }

        XCTAssertFalse(app.buttons["notification.feedingTime"].exists)
        XCTAssertFalse(app.buttons["notification.quietHours"].isEnabled)
    }

    func testNotificationPermissionOffPreviewSwitchPathAndSettingsCTAStayLocal() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-notification-permission-flow")
        app.launch()

        let feeding = app.switches["notification.feeding"]
        XCTAssertTrue(feeding.waitForExistence(timeout: 5))
        XCTAssertEqual(feeding.value as? String, "1")
        feeding.tap()

        XCTAssertTrue(app.staticTexts["notificationPermissionOff.banner.title"].waitForExistence(timeout: 3))
        XCTAssertFalse(app.switches["notification.feeding"].isEnabled)
        app.buttons["notificationPermissionOff.openSettings"].tap()

        let normalTitle = app.staticTexts["notification.title"]
        XCTAssertTrue(normalTitle.waitForExistence(timeout: 3))
        XCTAssertFalse(app.staticTexts["notificationPermissionOff.banner.title"].exists)
        XCTAssertTrue(app.switches["notification.feeding"].isEnabled)
        XCTAssertEqual(app.switches["notification.feeding"].value as? String, "1")
    }

    func testNotificationPermissionOffPreviewBackReturnsToNormalSettings() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-notification-permission-off")
        app.launch()

        XCTAssertTrue(app.staticTexts["notificationPermissionOff.title"].waitForExistence(timeout: 5))
        app.buttons["notificationPermissionOff.back"].tap()

        XCTAssertTrue(app.staticTexts["notification.title"].waitForExistence(timeout: 3))
        XCTAssertFalse(app.staticTexts["notificationPermissionOff.banner.title"].exists)
        XCTAssertTrue(app.switches["notification.feeding"].isEnabled)
    }

    func testNotificationPermissionOffPreviewMatchesFigmaLayoutAndScrolls() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-notification-permission-off")
        app.launch()

        XCTAssertTrue(app.staticTexts["notificationPermissionOff.title"].waitForExistence(timeout: 5))
        let banner = app.descendants(matching: .any)["notificationPermissionOff.banner"]
        XCTAssertTrue(banner.waitForExistence(timeout: 3))
        XCTAssertEqual(banner.frame.minX, 24, accuracy: 6)
        XCTAssertEqual(banner.frame.width, 342, accuracy: 8)
        XCTAssertEqual(banner.frame.minY, 122, accuracy: 12)
        XCTAssertEqual(banner.frame.height, 145, accuracy: 2)

        let scroll = app.scrollViews["notificationPermissionOff.scroll"]
        XCTAssertTrue(scroll.exists)
        scroll.swipeUp()
        XCTAssertTrue(app.buttons["notification.quietHours"].exists)
        XCTAssertTrue(app.staticTexts["이 시간에는 알림을 보내지 않아요"].exists)
    }

    func testRecordListPreviewFiltersRecordsAndReturnsHome() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-record-list")
        app.launch()

        XCTAssertTrue(app.staticTexts["recordList.title"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["오늘 · 10월 20일"].exists)
        XCTAssertTrue(app.buttons["recordList.record.weight-1020"].exists)
        XCTAssertTrue(app.buttons["recordList.record.feeding-1020"].exists)

        XCTAssertEqual(app.buttons["recordList.record.weight-1020"].frame.height, 64, accuracy: 1)
        XCTAssertEqual(
            app.buttons["recordList.back"].frame.minX, app.buttons["recordList.filter.all"].frame.minX, accuracy: 7
        )

        app.buttons["recordList.filter.weight"].tap()
        XCTAssertTrue(app.buttons["recordList.record.weight-1020"].exists)
        XCTAssertFalse(app.buttons["recordList.record.feeding-1020"].exists)
        XCTAssertTrue(app.staticTexts["10월 13일"].exists)

        app.buttons["recordList.filter.memo"].tap()
        XCTAssertTrue(app.buttons["recordList.record.feeding-1017"].exists)
        XCTAssertTrue(app.buttons["recordList.record.shedding-1008"].exists)
        XCTAssertFalse(app.buttons["recordList.record.weight-1020"].exists)

        app.buttons["recordList.back"].tap()
        XCTAssertTrue(app.staticTexts["home.header.title"].waitForExistence(timeout: 5))
    }

    func testRecordListFriendSelectionOpensAndUpdatesTemporarySelection() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-record-list")
        app.launch()

        let petSelector = app.buttons["recordList.petSelector"]
        XCTAssertTrue(petSelector.waitForExistence(timeout: 5))
        petSelector.tap()

        XCTAssertTrue(app.staticTexts["friendSelection.title"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["friendSelection.subtitle"].exists)
        XCTAssertTrue(app.buttons["friendSelection.all"].exists)
        XCTAssertEqual(
            app.staticTexts["friendSelection.title"].frame.minX,
            app.staticTexts["friendSelection.subtitle"].frame.minX,
            accuracy: 1
        )
        XCTAssertEqual(app.buttons["friendSelection.friend.yukyi"].value as? String, "선택됨")
        // 시트는 가장자리까지 닿고, 열린 동안 뒤 화면은 누를 수 없다.
        XCTAssertFalse(petSelector.isHittable)
        XCTAssertEqual(app.scrollViews["friendSelection.scroll"].frame.midX, app.frame.midX, accuracy: 1)
        XCTAssertGreaterThan(app.scrollViews["friendSelection.scroll"].frame.maxY, app.frame.maxY - 40)

        let chito = app.buttons["friendSelection.friend.chito"]
        XCTAssertTrue(chito.isHittable)
        chito.tap()
        XCTAssertEqual(chito.value as? String, "선택됨")
        XCTAssertEqual(app.buttons["friendSelection.friend.yukyi"].value as? String, "선택 안 됨")
        XCTAssertEqual(petSelector.label, "친구 치토 선택")

        let friendScroll = app.scrollViews["friendSelection.scroll"]
        friendScroll.swipeUp()
        XCTAssertTrue(app.buttons["friendSelection.friend.haru"].isHittable)

        app.buttons["friendSelection.close"].tap()
        XCTAssertTrue(app.staticTexts["recordList.title"].waitForExistence(timeout: 5))
        XCTAssertEqual(petSelector.label, "친구 치토 선택")
        XCTAssertEqual(
            app.staticTexts["recordList.empty"].waitForExistence(timeout: 5) ? app.staticTexts["recordList.empty"].label : nil,
            "아직 기록이 없어요"
        )
        XCTAssertFalse(app.buttons["recordList.record.feeding-1017"].exists)

        petSelector.tap()
        XCTAssertTrue(app.staticTexts["friendSelection.title"].waitForExistence(timeout: 5))
        app.buttons["friendSelection.friend.yukyi"].tap()
        app.buttons["friendSelection.close"].tap()
        XCTAssertEqual(petSelector.label, "친구 욱이 선택")
        XCTAssertTrue(app.buttons["recordList.record.feeding-1017"].waitForExistence(timeout: 5))

        petSelector.tap()
        XCTAssertTrue(app.staticTexts["friendSelection.title"].waitForExistence(timeout: 5))
        let allFriends = app.buttons["friendSelection.all"]
        allFriends.tap()
        XCTAssertEqual(allFriends.value as? String, "선택됨")

        let selectionScroll = app.scrollViews["friendSelection.scroll"]
        for friendID in ["yukyi", "chito", "leo", "sera"] {
            XCTAssertEqual(app.buttons["friendSelection.friend.\(friendID)"].value as? String, "선택됨")
        }
        selectionScroll.swipeUp()
        for friendID in ["toto", "ruby", "haru"] {
            XCTAssertEqual(app.buttons["friendSelection.friend.\(friendID)"].value as? String, "선택됨")
        }

        app.buttons["friendSelection.close"].tap()
        XCTAssertEqual(petSelector.label, "친구 전체 친구 선택")
        XCTAssertTrue(app.buttons["recordList.record.feeding-1017"].waitForExistence(timeout: 5))

        petSelector.tap()
        XCTAssertTrue(app.staticTexts["friendSelection.title"].waitForExistence(timeout: 5))
        let allFriendsToClear = app.buttons["friendSelection.all"]
        XCTAssertEqual(allFriendsToClear.value as? String, "선택됨")
        allFriendsToClear.tap()
        XCTAssertEqual(allFriendsToClear.value as? String, "선택 안 됨")
        let noneSelectionScroll = app.scrollViews["friendSelection.scroll"]
        for friendID in ["yukyi", "chito", "leo", "sera"] {
            XCTAssertEqual(app.buttons["friendSelection.friend.\(friendID)"].value as? String, "선택 안 됨")
        }
        noneSelectionScroll.swipeUp()
        for friendID in ["toto", "ruby", "haru"] {
            XCTAssertEqual(app.buttons["friendSelection.friend.\(friendID)"].value as? String, "선택 안 됨")
        }
        app.buttons["friendSelection.close"].tap()
        XCTAssertEqual(petSelector.label, "선택된 친구 없음")
        XCTAssertEqual(app.staticTexts["recordList.empty"].waitForExistence(timeout: 5) ? app.staticTexts["recordList.empty"].label : nil, "아직 기록이 없어요")
        XCTAssertFalse(app.buttons["recordList.record.feeding-1017"].exists)

        petSelector.tap()
        XCTAssertTrue(app.staticTexts["friendSelection.title"].waitForExistence(timeout: 5))
        let reselectAllFriends = app.buttons["friendSelection.all"]
        XCTAssertEqual(reselectAllFriends.value as? String, "선택 안 됨")
        reselectAllFriends.tap()
        XCTAssertEqual(reselectAllFriends.value as? String, "선택됨")
        let reselectScroll = app.scrollViews["friendSelection.scroll"]
        for friendID in ["yukyi", "chito", "leo", "sera"] {
            XCTAssertEqual(app.buttons["friendSelection.friend.\(friendID)"].value as? String, "선택됨")
        }
        reselectScroll.swipeUp()
        for friendID in ["toto", "ruby", "haru"] {
            XCTAssertEqual(app.buttons["friendSelection.friend.\(friendID)"].value as? String, "선택됨")
        }
        app.buttons["friendSelection.close"].tap()
        XCTAssertEqual(petSelector.label, "친구 전체 친구 선택")
        XCTAssertTrue(app.buttons["recordList.record.feeding-1017"].waitForExistence(timeout: 5))
    }

    func testFeedingRecordEditLoadsSelectedRecordAndSavesChangesToList() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-record-list")
        app.launch()

        let feedingRecord = app.buttons["recordList.record.feeding-1017"]
        XCTAssertTrue(feedingRecord.waitForExistence(timeout: 5))
        feedingRecord.tap()

        XCTAssertTrue(app.staticTexts["feedingEdit.title"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.buttons["feedingEdit.date"].label, "날짜, 10월 17일 (토)")
        XCTAssertEqual(app.buttons["feedingEdit.food.귀뚜라미"].value as? String, "선택됨")
        XCTAssertEqual(app.staticTexts["feedingEdit.quantity.value"].label, "5")

        let memo = app.descendants(matching: .any)["feedingEdit.memo"]
        XCTAssertEqual(memo.value as? String, "잘 받아먹음")

        app.buttons["feedingEdit.date"].tap()
        XCTAssertTrue(app.buttons["feedingEdit.date.done"].waitForExistence(timeout: 3))
        app.buttons["feedingEdit.date.done"].tap()

        XCTAssertEqual(
            app.staticTexts["feedingEdit.helper"].frame.minX, app.buttons["feedingEdit.save"].frame.minX, accuracy: 1
        )

        app.buttons["feedingEdit.food.밀웜"].tap()
        app.buttons["feedingEdit.quantity.increase"].tap()
        app.buttons["feedingEdit.notEaten"].tap()
        XCTAssertEqual(app.buttons["feedingEdit.notEaten"].value as? String, "켬")

        app.buttons["feedingEdit.save"].tap()
        XCTAssertTrue(
            app.staticTexts["recordList.title"].waitForExistence(timeout: 5),
            "Saving should return to the record list. Current screen: \(app.debugDescription)"
        )
        XCTAssertTrue(
            feedingRecord.waitForExistence(timeout: 5),
            "The edited feeding row should remain visible. Current screen: \(app.debugDescription)"
        )
        let updatedLabel = feedingRecord.label
        XCTAssertTrue(updatedLabel.contains("밀웜"), updatedLabel)
        XCTAssertTrue(updatedLabel.contains("안 먹음"), updatedLabel)
        XCTAssertTrue(updatedLabel.contains("잘 받아먹음"), updatedLabel)

        feedingRecord.tap()
        XCTAssertEqual(app.staticTexts["feedingEdit.quantity.value"].label, "6")
        XCTAssertEqual(app.buttons["feedingEdit.notEaten"].value as? String, "켬")
    }

    func testCareWeeklyPreviewSupportsDaySelectionAndCalendarNavigation() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-care-dial")
        app.launch()

        let weekButton = app.buttons["careDial.period.주간"]
        XCTAssertTrue(weekButton.waitForExistence(timeout: 5))
        // Figma 07: 제목의 중심은 144pt, 기록 버튼은 670pt에 있다.
        XCTAssertEqual(app.staticTexts["careDial.headline"].frame.midY, 144, accuracy: 2)
        let feedingButton = app.buttons["careDial.feedingButton"].frame
        XCTAssertEqual(feedingButton.minY, 670, accuracy: 2)
        XCTAssertEqual(feedingButton.width, 342, accuracy: 1)
        XCTAssertEqual(feedingButton.height, 50, accuracy: 1)
        weekButton.tap()

        XCTAssertTrue(app.staticTexts["careWeekly.headline"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["careWeekly.dateRange"].exists)
        XCTAssertTrue(app.staticTexts["careWeekly.recordedDays"].exists)
        XCTAssertTrue(app.staticTexts["careWeekly.nextShedding"].exists)

        let selectedDay = app.buttons["careWeekly.day.20"]
        let anotherDay = app.buttons["careWeekly.day.17"]
        XCTAssertTrue(selectedDay.exists)
        XCTAssertTrue(anotherDay.exists)
        XCTAssertEqual(selectedDay.value as? String, "선택됨")
        // Figma 07-1: 날짜 칸은 폭 36, 첫 줄은 카드 안쪽 243pt에서 시작한다.
        XCTAssertEqual(anotherDay.frame.width, 36, accuracy: 1)
        XCTAssertEqual(anotherDay.frame.minY, 243, accuracy: 2)

        anotherDay.tap()
        XCTAssertEqual(anotherDay.value as? String, "선택됨")
        XCTAssertEqual(selectedDay.value as? String, "선택 안 됨")

        app.buttons["careWeekly.calendar"].tap()
        XCTAssertTrue(app.staticTexts["careCalendar.month"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["careCalendar.month"].label, "2026년 10월")
        app.buttons["careCalendar.back"].tap()
        XCTAssertTrue(app.staticTexts["careWeekly.headline"].waitForExistence(timeout: 5))

        app.buttons["careWeekly.period.today"].tap()
        XCTAssertTrue(app.staticTexts["careDial.headline"].waitForExistence(timeout: 5))
    }

    func testFeedingDialPreviewShowsFixedSampleAndPrototypeDestinations() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-feeding-dial")
        app.launch()

        XCTAssertTrue(app.staticTexts["feedingDial.title"].waitForExistence(timeout: 5))
        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma 07-3 feeding dial iPhone 17e"
        screenshot.lifetime = .keepAlways
        add(screenshot)

        XCTAssertEqual(app.staticTexts["feedingDial.quantity"].label, "5")
        XCTAssertEqual(app.staticTexts["feedingDial.date"].label, "욱이 · 10월 20일 화요일")
        XCTAssertEqual(app.staticTexts["feedingDial.food.귀뚜라미"].value as? String, "선택됨")
        XCTAssertTrue(app.staticTexts["feedingDial.food.밀웜"].exists)
        XCTAssertTrue(app.staticTexts["feedingDial.food.듀비아"].exists)
        XCTAssertTrue(app.staticTexts["feedingDial.food.슈퍼웜"].exists)
        XCTAssertEqual(app.buttons["feedingDial.notEaten"].value as? String, "끔")
        XCTAssertTrue(app.staticTexts["feedingDial.calcium.title"].exists)
        XCTAssertTrue(app.staticTexts["feedingDial.calcium.subtitle"].exists)

        tapCenter(app.buttons["feedingDial.notEaten"])
        XCTAssertEqual(app.buttons["feedingDial.notEaten"].value as? String, "켬")
        XCTAssertEqual(app.staticTexts["feedingDial.quantity"].label, "0")
        tapCenter(app.buttons["feedingDial.notEaten"])
        XCTAssertEqual(app.buttons["feedingDial.notEaten"].value as? String, "끔")

        tapCenter(app.buttons["feedingDial.back"])
        XCTAssertTrue(app.staticTexts["careDial.headline"].waitForExistence(timeout: 3))
        tapCenter(app.buttons["careDial.feedingButton"])
        XCTAssertTrue(app.staticTexts["feedingDial.title"].waitForExistence(timeout: 3))
        XCTAssertEqual(app.staticTexts["feedingDial.quantity"].label, "5")
    }

    func testCareCalendarPreviewSelectsDaysAndNavigatesMonths() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-care-calendar")
        app.launch()

        let month = app.staticTexts["careCalendar.month"]
        XCTAssertTrue(month.waitForExistence(timeout: 5))
        XCTAssertEqual(month.label, "2026년 10월")
        XCTAssertEqual(app.staticTexts["careCalendar.selectedDate"].label, "10월 20일 화요일")
        XCTAssertEqual(app.staticTexts["careCalendar.record.weight.detail"].label, "53.4g · +1.4g")
        XCTAssertEqual(app.staticTexts["careCalendar.record.feeding.detail"].label, "귀뚜라미 5마리 · 칼슘")

        let selectedDay = app.buttons["careCalendar.day.20"]
        let anotherDay = app.buttons["careCalendar.day.21"]
        XCTAssertEqual(selectedDay.value as? String, "선택됨")
        // Figma 07-2: 선택한 날은 높이 40, 오늘 이후의 날은 더 작다.
        XCTAssertEqual(selectedDay.frame.height, 40, accuracy: 1)
        XCTAssertEqual(anotherDay.frame.height, 33, accuracy: 1)
        let backMinY = app.buttons["careCalendar.back"].frame.minY
        XCTAssertEqual(app.staticTexts["careCalendar.selectedDate"].frame.minY - backMinY, 373, accuracy: 3)
        anotherDay.tap()
        XCTAssertEqual(anotherDay.value as? String, "선택됨")
        XCTAssertEqual(selectedDay.value as? String, "선택 안 됨")
        XCTAssertEqual(app.staticTexts["careCalendar.selectedDate"].label, "10월 21일 수요일")
        XCTAssertTrue(app.staticTexts["careCalendar.emptyRecords"].exists)

        app.buttons["careCalendar.month.previous"].tap()
        XCTAssertEqual(month.label, "2026년 9월")
        XCTAssertEqual(app.staticTexts["careCalendar.selectedDate"].label, "9월 21일 월요일")
        app.buttons["careCalendar.month.next"].tap()
        XCTAssertEqual(month.label, "2026년 10월")

        app.buttons["careCalendar.day.20"].tap()
        app.buttons["careCalendar.today"].tap()

        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "ko_KR")
        let today = calendar.startOfDay(for: Date())
        let dateFormatter = DateFormatter()
        dateFormatter.locale = Locale(identifier: "ko_KR")
        dateFormatter.calendar = calendar
        dateFormatter.dateFormat = "M월 d일 EEEE"
        XCTAssertEqual(app.staticTexts["careCalendar.selectedDate"].label, dateFormatter.string(from: today))
    }

    func testLaunchShowsLoginScreen() {
        let app = XCUIApplication()
        app.launch()

        let brand = app.staticTexts["login.brand"]
        XCTAssertTrue(brand.waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["login.apple.button"].exists)

        let homeHeader = app.descendants(matching: .any)
            .matching(identifier: "home.header")
            .firstMatch
        XCTAssertFalse(homeHeader.exists)
    }

    func testLoginFailureShowsFigmaToast() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-login-failure")
        app.launch()

        let toast = app.staticTexts["login.failureToast"]
        XCTAssertTrue(toast.waitForExistence(timeout: 5))
        XCTAssertEqual(toast.label, "로그인하지 못했어요 · 다시 시도해 주세요")

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma E-5 login failure"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }

    func testLoginFailureKeepsProviderButtonUsable() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-login-failure")
        app.launch()

        let toast = app.staticTexts["login.failureToast"]
        XCTAssertTrue(toast.waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["login.apple.button"].isHittable)
    }

    func testLoginFailureToastSitsAtFigmaPosition() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-login-failure")
        app.launch()

        let toast = app.staticTexts["login.failureToast"]
        XCTAssertTrue(toast.waitForExistence(timeout: 5))
        let window = app.windows.firstMatch.frame
        XCTAssertEqual(toast.frame.midX, window.midX, accuracy: 1)
        XCTAssertLessThan(toast.frame.maxY, window.maxY)
        XCTAssertGreaterThan(toast.frame.minY, window.maxY - 90)
        XCTAssertEqual(toast.frame.height, 39, accuracy: 1)
    }

    // 로그인 화면은 위쪽 기준으로 배치되므로 화면 높이와 무관한 Figma y 좌표로 확인한다.
    func testLoginButtonsKeepFigmaPositionFromTop() {
        for (argument, top) in [("--preview-login-failure", 622.0), ("--login", 613.0)] {
            let app = XCUIApplication()
            app.launchArguments.append(argument)
            app.launch()

            let apple = app.buttons["login.apple.button"]
            XCTAssertTrue(apple.waitForExistence(timeout: 5))
            XCTAssertEqual(apple.frame.minY - app.windows.firstMatch.frame.minY, top, accuracy: 4)
        }
    }

    func testLoginWithoutFailureHidesToast() {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.buttons["login.apple.button"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts["login.failureToast"].exists)
    }

    func testLoginConsentPreviewUsesFigmaDefaultsAndRequiredGating() {
        let app = XCUIApplication()
        app.launch()
        app.buttons["login.apple.button"].tap()

        XCTAssertTrue(app.staticTexts["consent.title"].waitForExistence(timeout: 5))
        let personalConsent = app.buttons["consent.required.personalInformation"]
        let imageConsent = app.buttons["consent.required.imageAnalysis"]
        let photoConsent = app.buttons["consent.optional.originalPhotoStorage"]
        let notificationConsent = app.buttons["consent.optional.notifications"]
        let continueButton = app.buttons["consent.continue"]

        XCTAssertTrue(personalConsent.isSelected)
        XCTAssertTrue(imageConsent.isSelected)
        XCTAssertFalse(photoConsent.isSelected)
        XCTAssertFalse(notificationConsent.isSelected)
        XCTAssertTrue(continueButton.isEnabled)

        // Figma 01-1: 제목이 화면 위에서 362, 항목 간격 20, 버튼 높이 48이며 아래 여백은 34다.
        let title = app.staticTexts["consent.title"].frame
        XCTAssertEqual(app.frame.maxY - title.minY, 482, accuracy: 6)
        XCTAssertEqual(imageConsent.frame.minY - personalConsent.frame.maxY, 20, accuracy: 1)
        XCTAssertEqual(notificationConsent.frame.minY - photoConsent.frame.maxY, 20, accuracy: 1)
        XCTAssertEqual(continueButton.frame.height, 48, accuracy: 1)
        XCTAssertEqual(app.frame.maxY - continueButton.frame.maxY, 34, accuracy: 2)
        XCTAssertFalse(app.buttons["login.apple.button"].exists)

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma 01-1 consent preview — iPhone 17e"
        screenshot.lifetime = .keepAlways
        add(screenshot)

        personalConsent.tap()
        XCTAssertFalse(continueButton.isEnabled)
        personalConsent.tap()
        XCTAssertTrue(continueButton.isEnabled)

        app.buttons["consent.selectAll"].tap()
        XCTAssertTrue(photoConsent.isSelected)
        XCTAssertTrue(notificationConsent.isSelected)
        app.buttons["consent.selectAll"].tap()
        XCTAssertFalse(personalConsent.isSelected)
        XCTAssertFalse(continueButton.isEnabled)
    }

    func testLoginConsentContinueOpensExistingHomePreview() {
        let app = XCUIApplication()
        app.launch()
        app.buttons["login.kakao.button"].tap()

        let continueButton = app.buttons["consent.continue"]
        XCTAssertTrue(continueButton.waitForExistence(timeout: 5))
        continueButton.tap()

        let homeHeader = app.descendants(matching: .any)
            .matching(identifier: "home.header")
            .firstMatch
        XCTAssertTrue(homeHeader.waitForExistence(timeout: 5))
    }

    func testHomePreviewScrollsAndKeepsBottomNavigationVisible() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-home")
        app.launch()

        let scrollView = app.scrollViews["home.scroll"]
        XCTAssertTrue(scrollView.waitForExistence(timeout: 5))

        let recentRecords = app.descendants(matching: .any)
            .matching(identifier: "home.records.card")
            .firstMatch
        let bottomNavigation = app.descendants(matching: .any)
            .matching(identifier: "home.bottomNavigation")
            .firstMatch
        let window = app.windows.firstMatch

        XCTAssertTrue(window.waitForExistence(timeout: 5))
        XCTAssertTrue(bottomNavigation.waitForExistence(timeout: 5))
        let initialNavigationFrame = bottomNavigation.frame
        XCTAssertTrue(
            window.frame.contains(initialNavigationFrame),
            "Bottom navigation must be visible inside the window: \(initialNavigationFrame) vs \(window.frame)"
        )
        XCTAssertTrue(recentRecords.waitForExistence(timeout: 5))

        for _ in 0..<8 where !recentRecords.isHittable {
            scrollView.swipeUp()
        }

        XCTAssertTrue(recentRecords.isHittable)
        XCTAssertTrue(bottomNavigation.exists)
        let finalNavigationFrame = bottomNavigation.frame
        XCTAssertTrue(
            window.frame.contains(finalNavigationFrame),
            "Bottom navigation must stay visible after scrolling: \(finalNavigationFrame) vs \(window.frame)"
        )
        XCTAssertEqual(finalNavigationFrame.minY, initialNavigationFrame.minY, accuracy: 1)
        XCTAssertEqual(finalNavigationFrame.maxY, initialNavigationFrame.maxY, accuracy: 1)
    }

    func testHomePreviewShowsFigmaSampleAndSpacing() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-home")
        app.launch()

        func frame(_ identifier: String) -> CGRect {
            app.descendants(matching: .any).matching(identifier: identifier).firstMatch.frame
        }

        XCTAssertTrue(app.staticTexts["home.header.title"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["home.header.title"].label, "욱이의 하루")
        XCTAssertEqual(app.staticTexts["home.bubble"].label, "배고파요")

        let hero = frame("home.hero")
        XCTAssertEqual(hero.height, 214, accuracy: 1)
        XCTAssertEqual(frame("home.feeding.notice").minY - hero.minY, 238, accuracy: 1)
        XCTAssertEqual(frame("home.weight").minY - hero.minY, 321, accuracy: 1)
        XCTAssertEqual(frame("home.weight").height, 140, accuracy: 1)
        XCTAssertEqual(frame("home.molting").height, 140, accuracy: 1)
        XCTAssertEqual(frame("home.records.card").minY - hero.minY, 515, accuracy: 1)
        XCTAssertEqual(frame("home.records.card").height, 139, accuracy: 1)

        let window = app.windows.firstMatch.frame
        XCTAssertEqual(window.maxY - frame("home.bottomNavigation").maxY, 24, accuracy: 1)
    }

    func testFirstVisitHomePreviewShowsFigmaContentAndOpensRegistration() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-home-first-visit")
        app.launch()

        XCTAssertEqual(app.staticTexts["home.firstVisit.date"].label, "10월 20일 화요일")
        XCTAssertEqual(app.staticTexts["home.firstVisit.greeting"].label, "반가워요, 민준님")
        XCTAssertTrue(app.staticTexts["home.firstVisit.emptyTitle"].exists)
        XCTAssertTrue(app.staticTexts["home.firstVisit.emptySubtitle"].exists)
        XCTAssertTrue(app.staticTexts["home.firstVisit.feature.record.title"].exists)
        XCTAssertTrue(app.buttons["home.bottomNavigation.habitat"].exists)

        app.buttons["home.firstVisit.register"].tap()
        XCTAssertTrue(app.scrollViews["registration.scroll"].waitForExistence(timeout: 5))
    }

    func testFirstVisitHomePreviewRecordsTabOpensCareDial() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-home-first-visit")
        app.launch()

        let recordsTab = app.buttons["home.bottomNavigation.records"]
        XCTAssertTrue(recordsTab.waitForExistence(timeout: 5))
        recordsTab.tap()

        XCTAssertTrue(app.staticTexts["careDial.headline"].waitForExistence(timeout: 5))
    }

    func testBaseHomePreviewRemainsSeparateFromFirstVisitHome() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-home")
        app.launch()

        XCTAssertTrue(app.scrollViews["home.scroll"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["home.header.title"].exists)
        XCTAssertFalse(app.staticTexts["home.firstVisit.greeting"].exists)
    }

    func testFirstVisitHomeLayoutMatchesFigma390PointFrame() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-home-first-visit")
        app.launch()

        let emptyCard = app.descendants(matching: .any)
            .matching(identifier: "home.firstVisit.empty")
            .firstMatch
        let featuresCard = app.descendants(matching: .any)
            .matching(identifier: "home.firstVisit.features")
            .firstMatch
        let bottomNavigation = app.descendants(matching: .any)
            .matching(identifier: "home.bottomNavigation")
            .firstMatch

        XCTAssertTrue(emptyCard.waitForExistence(timeout: 5))
        XCTAssertTrue(featuresCard.exists)
        XCTAssertTrue(bottomNavigation.exists)
        XCTAssertEqual(emptyCard.frame.minX, 24, accuracy: 3)
        XCTAssertEqual(emptyCard.frame.width, 342, accuracy: 3)
        XCTAssertEqual(emptyCard.frame.height, 266, accuracy: 1)
        XCTAssertEqual(featuresCard.frame.height, 174, accuracy: 1)
        XCTAssertEqual(featuresCard.frame.minY - emptyCard.frame.minY, 284, accuracy: 1)
        XCTAssertEqual(emptyCard.frame.minY, 130, accuracy: 12)
        XCTAssertEqual(featuresCard.frame.minY, 414, accuracy: 12)
        XCTAssertEqual(bottomNavigation.frame.minY, 766, accuracy: 12)
        XCTAssertLessThan(emptyCard.frame.maxY, featuresCard.frame.minY)
        XCTAssertLessThan(featuresCard.frame.maxY, bottomNavigation.frame.minY)

        XCTAssertEqual(app.staticTexts["home.firstVisit.feature.record.title"].label, "기록하면 캐릭터가 반응해요")
        XCTAssertEqual(app.staticTexts["home.firstVisit.feature.bell.title"].label, "돌봄 주기를 알려드려요")
        XCTAssertEqual(app.staticTexts["home.firstVisit.feature.weight.title"].label, "성장을 한눈에")
    }

    func testFirstVisitHomePetsTabOpensCreatureListAndReturnsHome() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-home-first-visit")
        app.launch()

        app.buttons["home.bottomNavigation.pets"].tap()
        XCTAssertTrue(app.staticTexts["creatureList.title"].waitForExistence(timeout: 5))

        app.buttons["creatureList.bottomNavigation.habitat"].tap()
        XCTAssertTrue(app.staticTexts["home.firstVisit.greeting"].waitForExistence(timeout: 5))
    }

    func testFirstVisitHomeRemainsScrollableAtAccessibilityTextSize() {
        let app = XCUIApplication()
        app.launchArguments = [
            "--preview-home-first-visit",
            "-UIPreferredContentSizeCategoryName",
            "UICTContentSizeCategoryAccessibilityXXXL"
        ]
        app.launch()

        let scrollView = app.scrollViews["home.firstVisit.scroll"]
        let registerButton = app.buttons["home.firstVisit.register"]
        let bottomNavigation = app.buttons["home.bottomNavigation.habitat"]
        XCTAssertTrue(scrollView.waitForExistence(timeout: 5))
        XCTAssertTrue(bottomNavigation.exists)

        for _ in 0..<12 where !registerButton.isHittable {
            scrollView.swipeUp()
        }

        XCTAssertTrue(registerButton.isHittable)
        XCTAssertTrue(bottomNavigation.exists)
    }

    func testCreatureListEmptyPreviewShowsFigmaCopyAndRegistrationFlow() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-creature-list-empty")
        app.launch()

        XCTAssertTrue(app.staticTexts["creatureList.title"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["creatureList.sortCount"].label, "등록순 · 7마리")
        XCTAssertTrue(app.staticTexts["creatureList.empty.title"].exists)
        XCTAssertTrue(app.staticTexts["creatureList.empty.subtitle"].exists)
        assertCreatureListLayout(idPrefix: "creatureList", buttonIdentifier: "creatureList.empty.register", in: app)

        let listMode = app.buttons["creatureList.mode.list"]
        XCTAssertTrue(listMode.exists)
        XCTAssertEqual(listMode.value as? String, "선택됨")

        let wheelMode = app.buttons["creatureList.mode.wheel"]
        XCTAssertTrue(wheelMode.exists)
        XCTAssertTrue(wheelMode.isEnabled)
        wheelMode.tap()
        XCTAssertEqual(wheelMode.value as? String, "선택됨")
        XCTAssertEqual(listMode.value as? String, "선택 안 됨")
        listMode.tap()
        XCTAssertEqual(listMode.value as? String, "선택됨")

        let selectedTab = app.descendants(matching: .any)
            .matching(identifier: "creatureList.bottomNavigation.pets")
            .firstMatch
        XCTAssertTrue(selectedTab.exists)
        XCTAssertTrue(selectedTab.isSelected)

        app.buttons["creatureList.empty.register"].tap()
        XCTAssertTrue(app.staticTexts["새 친구 등록"].waitForExistence(timeout: 5))
        app.buttons["registration.header"].tap()

        app.buttons["creatureList.registration.plus"].tap()
        XCTAssertTrue(app.staticTexts["새 친구 등록"].waitForExistence(timeout: 5))
    }

    func testCreatureListErrorPreviewShowsFigmaLayoutAndRegistration() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-creature-list-error")
        app.launch()

        XCTAssertTrue(app.staticTexts["creatureListError.title"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["creatureListError.message.title"].label, "목록을 불러오지 못했어요")
        XCTAssertEqual(app.staticTexts["creatureListError.message.subtitle"].label, "잠시 후 다시 시도해 주세요")
        assertCreatureListLayout(idPrefix: "creatureListError", buttonIdentifier: "creatureListError.retry", in: app)

        let toast = app.staticTexts["creatureListError.connectionToast"]
        XCTAssertEqual(toast.label, "인터넷 연결을 확인해 주세요")
        XCTAssertEqual(app.frame.maxY - toast.frame.maxY, 104, accuracy: 1)

        app.buttons["creatureListError.registration.plus"].tap()
        XCTAssertTrue(app.staticTexts["새 친구 등록"].waitForExistence(timeout: 5))
    }

    /// 머리글에서 버튼까지의 거리와 버튼 크기를 Figma 값으로 확인한다.
    private func assertCreatureListLayout(idPrefix: String, buttonIdentifier: String, in app: XCUIApplication) {
        let title = app.staticTexts["\(idPrefix).title"].frame
        let button = app.buttons[buttonIdentifier].frame
        XCTAssertEqual(title.minX, app.frame.midX - 171, accuracy: 1)
        XCTAssertEqual(button.width, 200, accuracy: 1)
        XCTAssertEqual(button.height, 48, accuracy: 1)
        // Figma: 머리글 중심 y 80, 버튼 중심 y 414.
        XCTAssertEqual(button.midY - app.buttons["\(idPrefix).registration.plus"].frame.midY, 334, accuracy: 3)
    }

    func testCreatureListLoadingPreviewShowsSixSkeletonCards() {
        let app = XCUIApplication()
        app.launchArguments = [
            "--preview-creature-list-loading",
            "--preview-creature-list-loading-static"
        ]
        app.launch()

        XCTAssertTrue(app.staticTexts["creatureListLoading.title"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["creatureListLoading.sortCount"].label, "등록순 · 7마리")
        XCTAssertTrue(app.descendants(matching: .any)["creatureListLoading.skeletonList"].exists)

        for index in 0..<6 {
            let card = app.descendants(matching: .any)["creatureListLoading.skeleton.\(index)"]
            XCTAssertTrue(card.exists)
            XCTAssertEqual(card.frame.width, 342, accuracy: 1)
            XCTAssertEqual(card.frame.height, 78, accuracy: 1)
        }

        let wheelMode = app.buttons["creatureListLoading.mode.wheel"]
        XCTAssertTrue(wheelMode.waitForExistence(timeout: 3))
        wheelMode.tap()
        XCTAssertEqual(wheelMode.value as? String, "선택됨")
    }

    func testCreatureListLoadingPreviewTransitionsToSevenMockCards() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-creature-list-loading")
        app.launch()

        let firstName = app.staticTexts["creatureListLoading.card.1.name"]
        XCTAssertTrue(firstName.waitForExistence(timeout: 6))
        XCTAssertEqual(firstName.label, "욱이")
        XCTAssertEqual(app.staticTexts["creatureListLoading.card.1.species"].label, "레오파드 게코 · 탠저린")
        XCTAssertEqual(app.staticTexts["creatureListLoading.card.1.weight"].label, "53.4g")
        XCTAssertTrue(app.staticTexts["creatureListLoading.status.todayFeeding"].exists)

        XCTAssertEqual(app.staticTexts["creatureListLoading.card.2.name"].label, "치토")
        XCTAssertTrue(app.staticTexts["creatureListLoading.status.weightDrop"].exists)
        XCTAssertEqual(app.staticTexts["creatureListLoading.card.3.name"].label, "레오")
        XCTAssertEqual(app.staticTexts["creatureListLoading.card.4.name"].label, "세라")
        XCTAssertEqual(app.staticTexts["creatureListLoading.card.5.name"].label, "토토")
        XCTAssertEqual(app.staticTexts["creatureListLoading.card.6.name"].label, "루비")
        XCTAssertEqual(app.staticTexts["creatureListLoading.card.7.name"].label, "하루")
        XCTAssertTrue(app.staticTexts["creatureListLoading.card.7.weightLabel"].exists)
    }


    /// 느린 CI 시뮬레이터는 보이는 버튼의 터치 위치를 가끔 계산하지 못한다. 버튼 중앙을 직접 누르고 결과 화면으로 검증한다.
    private func tapCenter(_ element: XCUIElement) {
        element.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
    }

    func testCareDialSavedShowsFigmaSample() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-care-dial-feeding-saved")
        app.launch()

        let headline = app.staticTexts["careDialSaved.headline"]
        XCTAssertTrue(headline.waitForExistence(timeout: 5))
        XCTAssertEqual(headline.label, "욱이가 배불러요")
        XCTAssertEqual(app.staticTexts["careDialSaved.nextFeeding"].label, "다음 급여는 10월 24일")
        XCTAssertEqual(app.staticTexts["careDialSaved.toast"].label, "급여 기록을 저장했어요")

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma 07-5 care dial saved"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }

    func testFeedingDialSaveOpensCareDialSaved() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-feeding-dial")
        app.launch()

        let save = app.buttons["feedingDial.save"]
        XCTAssertTrue(save.waitForExistence(timeout: 5))
        tapCenter(save)
        XCTAssertTrue(app.staticTexts["careDialSaved.headline"].waitForExistence(timeout: 5))
    }

    func testCareDialSavedOpensRecordsAndCalendar() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-care-dial-feeding-saved")
        app.launch()

        let headline = app.staticTexts["careDialSaved.headline"]
        XCTAssertTrue(headline.waitForExistence(timeout: 5))
        tapCenter(app.buttons["careDialSaved.records"])
        XCTAssertTrue(app.buttons["recordList.back"].waitForExistence(timeout: 5))
        tapCenter(app.buttons["recordList.back"])
        XCTAssertTrue(headline.waitForExistence(timeout: 5))

        tapCenter(app.buttons["careDialSaved.calendar"])
        XCTAssertTrue(app.staticTexts["careCalendar.month"].waitForExistence(timeout: 5))
    }

    func testCareDialSavedTabsOpenCareDialAndProfile() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-care-dial-feeding-saved")
        app.launch()

        let headline = app.staticTexts["careDialSaved.headline"]
        XCTAssertTrue(headline.waitForExistence(timeout: 5))
        for tab in ["habitat", "records", "pets", "profile"] {
            let button = app.buttons["feeding.bottomNavigation.\(tab)"]
            XCTAssertGreaterThanOrEqual(button.frame.height, 44, "\(tab) tap area")
            XCTAssertEqual(button.isSelected, tab == "records", "\(tab) selection")
        }
        tapCenter(app.buttons["feeding.bottomNavigation.records"])
        XCTAssertTrue(app.staticTexts["careDial.headline"].waitForExistence(timeout: 5))
        tapCenter(app.buttons["feeding.bottomNavigation.profile"])
        XCTAssertTrue(app.staticTexts["myProfile.title"].waitForExistence(timeout: 5))
    }

    func testCreatureListLoadedPreviewMatchesFigmaSamplesAndStaticLayout() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-creature-list-loaded")
        app.launch()

        let list = app.scrollViews["creatureListLoaded.loadedList"]
        XCTAssertTrue(list.waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["creatureListLoaded.title"].label, "내 아이들")
        XCTAssertEqual(app.staticTexts["creatureListLoaded.sortCount"].label, "등록순 · 7마리")

        let expectedNames = ["욱이", "치토", "레오", "세라", "토토", "루비", "하루"]
        for (index, name) in expectedNames.enumerated() {
            XCTAssertEqual(app.staticTexts["creatureListLoaded.card.\(index + 1).name"].label, name)
            XCTAssertTrue(app.buttons["creatureListLoaded.card.\(index + 1)"].exists)
        }

        XCTAssertTrue(app.staticTexts["creatureListLoaded.status.todayFeeding"].exists)
        XCTAssertTrue(app.staticTexts["creatureListLoaded.status.weightDrop"].exists)
        XCTAssertTrue(app.staticTexts["creatureListLoaded.status.hibernating"].exists)
        XCTAssertTrue(app.staticTexts["creatureListLoaded.status.noRecord"].exists)
        XCTAssertTrue(app.staticTexts["creatureListLoaded.status.dueInTwoDays"].exists)
        XCTAssertTrue(app.buttons["creatureList.bottomNavigation.pets"].isSelected)

        let screenshot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        screenshot.name = "06-0 loaded creature list on iPhone 17e"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }

    func testCreatureListLoadedPreviewViewModeShowsPrototypeNotice() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-creature-list-loaded")
        app.launch()

        let wheel = app.buttons["creatureListLoaded.mode.wheel"]
        let list = app.buttons["creatureListLoaded.mode.list"]
        XCTAssertTrue(wheel.waitForExistence(timeout: 5))
        XCTAssertEqual(list.value as? String, "선택됨")

        wheel.tap()
        XCTAssertTrue(app.alerts["보기 전환"].waitForExistence(timeout: 3))
        XCTAssertEqual(list.value as? String, "선택됨")
        app.alerts["보기 전환"].buttons["확인"].tap()

        list.tap()
        XCTAssertTrue(app.alerts["보기 전환"].waitForExistence(timeout: 3))
    }

    func testCreatureListLoadedPreviewPlusOpensRegistration() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-creature-list-loaded")
        app.launch()

        app.buttons["creatureListLoaded.registration.plus"].tap()
        XCTAssertTrue(app.staticTexts["새 친구 등록"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.scrollViews["registration.scroll"].exists)
    }

    func testCreatureListLoadedPreviewCardsRouteToExistingDetailPreviews() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-creature-list-loaded")
        app.launch()

        app.buttons["creatureListLoaded.card.1"].tap()
        XCTAssertTrue(app.alerts["욱이 개체 상세"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.alerts["욱이 개체 상세"].staticTexts["개체 상세 화면은 준비 중이에요."].exists)
        app.alerts["욱이 개체 상세"].buttons["확인"].tap()

        app.buttons["creatureListLoaded.card.2"].tap()
        XCTAssertTrue(app.staticTexts["creatureDetailRecordDelete.healthWarning.title"].waitForExistence(timeout: 5))
        app.buttons["creatureDetailRecordDelete.back"].tap()

        for (id, name) in [(3, "레오"), (4, "세라"), (5, "토토"), (7, "하루")] {
            app.buttons["creatureListLoaded.card.\(id)"].tap()
            XCTAssertTrue(app.alerts["\(name) 개체 상세"].waitForExistence(timeout: 3))
            app.alerts["\(name) 개체 상세"].buttons["확인"].tap()
        }

        app.buttons["creatureListLoaded.card.6"].tap()
        XCTAssertTrue(app.scrollViews["creatureDetailRecordEmpty.scroll"].waitForExistence(timeout: 5))
        app.buttons["creatureDetailRecordEmpty.back"].tap()
    }

    func testCreatureListLoadedPreviewBottomNavigationUsesExistingTabs() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-creature-list-loaded")
        app.launch()

        app.buttons["creatureList.bottomNavigation.habitat"].tap()
        XCTAssertTrue(app.staticTexts["home.header.title"].waitForExistence(timeout: 5))

        app.buttons["home.bottomNavigation.records"].tap()
        XCTAssertTrue(app.staticTexts["careDial.headline"].waitForExistence(timeout: 5))

        app.buttons["feeding.bottomNavigation.pets"].tap()
        XCTAssertTrue(app.scrollViews["creatureListLoaded.loadedList"].waitForExistence(timeout: 5))

        app.buttons["creatureList.bottomNavigation.profile"].tap()
        XCTAssertTrue(app.alerts["준비 중"].waitForExistence(timeout: 3))
    }

    func testCreatureWheelViewToggleOpensLoadedListAndWheelReturnsToPreview() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-creature-wheel")
        app.launch()

        let listMode = app.buttons["creatureWheel.viewMode.list"]
        XCTAssertTrue(listMode.waitForExistence(timeout: 5))
        listMode.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        XCTAssertTrue(app.scrollViews["creatureListLoaded.loadedList"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["creatureListLoaded.card.1.name"].label, "욱이")

        let wheelMode = app.buttons["creatureListLoaded.mode.wheel"]
        XCTAssertTrue(wheelMode.waitForExistence(timeout: 5))
        wheelMode.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        XCTAssertTrue(app.buttons["creatureWheel.selectedCard"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["creatureWheel.selectedCard.name"].label, "욱이")
    }

    func testCreatureWheelPreviewMatchesFigmaNodesAndSelectedCard() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-creature-wheel")
        app.launch()

        XCTAssertEqual(app.staticTexts["creatureWheel.title"].label, "내 아이들")
        XCTAssertEqual(app.staticTexts["creatureWheel.subtitle"].label, "함께하는 친구 7마리")
        XCTAssertEqual(app.staticTexts["creatureWheel.selectedCard.name"].label, "욱이")
        XCTAssertEqual(app.staticTexts["creatureWheel.selectedCard.summary"].label, "급여 오늘 · 탈피 12일 전 · 52g")

        for id in 1...7 {
            XCTAssertTrue(app.buttons["creatureWheel.item.\(id)"].exists)
        }
        XCTAssertTrue(app.buttons["creatureWheel.selectedCard"].exists)
        XCTAssertTrue(app.buttons["creatureWheel.viewMode.list"].exists)
        XCTAssertTrue(app.buttons["creatureWheel.registration.plus"].exists)
        XCTAssertTrue(app.buttons["creatureWheel.bottomNavigation.pets"].isSelected)

        let screenshot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        screenshot.name = "06 wheel view on iPhone 17e"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }

    func testCreatureWheelSelectionRotatesNodesAndUpdatesSelectedCard() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-creature-wheel")
        app.launch()

        let ruby = app.buttons["creatureWheel.item.6"]
        XCTAssertTrue(ruby.waitForExistence(timeout: 5))
        XCTAssertEqual(ruby.value as? String, "선택 안 됨")
        ruby.tap()

        XCTAssertEqual(app.staticTexts["creatureWheel.selectedCard.name"].label, "루비")
        XCTAssertEqual(app.staticTexts["creatureWheel.selectedCard.summary"].label, "기록 없음")
        XCTAssertEqual(app.buttons["creatureWheel.item.6"].value as? String, "선택됨")

        app.buttons["creatureWheel.selectedCard"].tap()
        XCTAssertTrue(app.alerts["개체 상세"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.alerts["개체 상세"].staticTexts["선택한 개체 상세 화면은 준비 중이에요."].exists)
    }

    func testCreatureWheelWookiNodeAndSelectedCardOpenMergedDetailPreview() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-creature-wheel")
        app.launch()

        app.buttons["creatureWheel.item.1"].tap()
        XCTAssertTrue(app.scrollViews["creatureDetailSample.scroll"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["creatureDetailSample.name"].label, "욱이")

        app.buttons["creatureDetailSample.back"].tap()
        XCTAssertTrue(app.buttons["creatureWheel.selectedCard"].waitForExistence(timeout: 5))

        app.buttons["creatureWheel.selectedCard"].tap()
        XCTAssertTrue(app.scrollViews["creatureDetailSample.scroll"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["creatureDetailSample.name"].label, "욱이")
    }

    func testCreatureWheelPlusOpensRegistrationPreview() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-creature-wheel")
        app.launch()

        let registrationButton = app.buttons["creatureWheel.registration.plus"]
        XCTAssertTrue(registrationButton.waitForExistence(timeout: 5))
        registrationButton.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        XCTAssertTrue(app.staticTexts["새 친구 등록"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.scrollViews["registration.scroll"].exists)
    }

    func testCreatureWheelBottomNavigationRoutesAvailableTabsAndShowsUnavailableNotices() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-creature-wheel")
        app.launch()

        app.buttons["creatureWheel.bottomNavigation.habitat"].tap()
        XCTAssertTrue(app.staticTexts["home.header.title"].waitForExistence(timeout: 5))

        app.buttons["home.bottomNavigation.records"].tap()
        XCTAssertTrue(app.staticTexts["careDial.headline"].waitForExistence(timeout: 5))

        app.buttons["feeding.bottomNavigation.pets"].tap()
        XCTAssertTrue(app.buttons["creatureWheel.selectedCard"].waitForExistence(timeout: 5))
        app.buttons["creatureWheel.bottomNavigation.pets"].tap()
        XCTAssertTrue(app.scrollViews["creatureListLoaded.loadedList"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["creatureListLoaded.card.1.name"].label, "욱이")

        app.buttons["creatureList.bottomNavigation.profile"].tap()
        XCTAssertTrue(app.alerts["준비 중"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.alerts["준비 중"].staticTexts["마이 화면은 준비 중이에요."].exists)
    }

    func testMyProfilePreviewMatchesSampleIdentityStatsAndSections() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-my-profile")
        app.launch()

        XCTAssertEqual(app.staticTexts["myProfile.title"].label, "마이")
        XCTAssertEqual(app.staticTexts["myProfile.name"].label, "민준")
        XCTAssertEqual(app.staticTexts["myProfile.loginLabel"].label, "카카오 계정으로 로그인 중")
        XCTAssertEqual(app.staticTexts["myProfile.stats.friends.value"].label, "7")
        XCTAssertEqual(app.staticTexts["myProfile.stats.records.value"].label, "128")
        XCTAssertEqual(app.staticTexts["myProfile.stats.days.value"].label, "410")
        XCTAssertTrue(app.buttons["myProfile.notifications.settings"].exists)
        XCTAssertTrue(app.buttons["myProfile.settings.theme"].exists)
        XCTAssertTrue(app.buttons["myProfile.settings.notices"].exists)
        XCTAssertTrue(app.buttons["myProfile.settings.terms"].exists)
        XCTAssertTrue(app.staticTexts["myProfile.version.value"].exists)
        XCTAssertTrue(app.buttons["myProfile.bottomNavigation.profile"].isSelected)
        XCTAssertEqual(app.otherElements["myProfile.profileCard"].frame.height, 90, accuracy: 1)
        XCTAssertEqual(
            app.staticTexts["myProfile.stats.friends.value"].frame.midY - app.staticTexts["myProfile.title"].frame.midY,
            165.5, accuracy: 1
        )
        XCTAssertEqual(app.buttons["myProfile.settings.terms"].frame.height, 47, accuracy: 1)

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "09 my profile on iPhone 17e"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }

    func testFeedingDialNotEatenShowsFigmaState() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-feeding-dial-not-eaten")
        app.launch()

        let quantity = app.staticTexts["feedingDial.quantity"]
        XCTAssertTrue(quantity.waitForExistence(timeout: 5))
        XCTAssertEqual(quantity.label, "0")
        XCTAssertEqual(app.buttons["feedingDial.notEaten"].value as? String, "켬")
        XCTAssertEqual(app.staticTexts["feedingDial.notEaten.subtitle"].label, "안 먹음으로 저장하면 개수는 0이 돼요")

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma 07-3a feeding dial not eaten"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }

    func testFeedingDialNotEatenToggleRestoresQuantity() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-feeding-dial-not-eaten")
        app.launch()

        let quantity = app.staticTexts["feedingDial.quantity"]
        XCTAssertTrue(quantity.waitForExistence(timeout: 5))
        tapCenter(app.buttons["feedingDial.notEaten"])
        XCTAssertEqual(quantity.label, "5")
        XCTAssertEqual(app.staticTexts["feedingDial.notEaten.subtitle"].label, "체크하면 다음 급여일 계산에서 빠져요")
    }

    func testFeedingDialNotEatenSaveOpensCareDialSaved() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-feeding-dial-not-eaten")
        app.launch()

        let quantity = app.staticTexts["feedingDial.quantity"]
        XCTAssertTrue(quantity.waitForExistence(timeout: 5))
        tapCenter(app.buttons["feedingDial.save"])
        XCTAssertTrue(app.staticTexts["careDialSaved.headline"].waitForExistence(timeout: 5))
    }

    func testMyProfileScrollReachesLegalAndVersionRows() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-my-profile")
        app.launch()

        let scroll = app.scrollViews["myProfile.scroll"]
        XCTAssertTrue(scroll.waitForExistence(timeout: 5))
        for _ in 0..<3 where !app.staticTexts["myProfile.version.value"].isHittable {
            scroll.swipeUp()
        }

        XCTAssertTrue(app.buttons["myProfile.settings.privacy"].isHittable)
        XCTAssertTrue(app.buttons["myProfile.settings.account"].isHittable)
        XCTAssertTrue(app.staticTexts["myProfile.version.value"].isHittable)
    }

    func testMyProfileEditOpensExistingProfilePreviewAndReturns() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-my-profile")
        app.launch()

        app.buttons["myProfile.profileEdit"].tap()
        XCTAssertTrue(app.staticTexts["profileEdit.title"].waitForExistence(timeout: 5))
        app.buttons["profileEdit.back"].tap()
        XCTAssertTrue(app.staticTexts["myProfile.title"].waitForExistence(timeout: 5))
    }

    func testMyProfileUnavailableSettingsRowsShowLocalNotices() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-my-profile")
        app.launch()

        app.buttons["myProfile.settings.warning"].tap()
        XCTAssertTrue(app.alerts["준비 중"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.alerts["준비 중"].staticTexts["경고 기준과 온도 단위 화면은 준비 중이에요."].exists)
        app.alerts["준비 중"].buttons["확인"].tap()

        app.buttons["myProfile.settings.dataPhotos"].tap()
        XCTAssertTrue(app.alerts["준비 중"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.alerts["준비 중"].staticTexts["데이터와 사진 설정 화면은 준비 중이에요."].exists)
        app.alerts["준비 중"].buttons["확인"].tap()

        app.buttons["myProfile.settings.scheduleInventory"].tap()
        XCTAssertTrue(app.alerts["준비 중"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.alerts["준비 중"].staticTexts["일정과 재고 화면은 준비 중이에요."].exists)
    }

    func testMyProfileBottomNavigationRoutesExistingTabs() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-my-profile")
        app.launch()

        app.buttons["myProfile.bottomNavigation.habitat"].tap()
        XCTAssertTrue(app.scrollViews["home.scroll"].waitForExistence(timeout: 5))

        app.buttons["home.bottomNavigation.records"].tap()
        XCTAssertTrue(app.staticTexts["careDial.headline"].waitForExistence(timeout: 5))

        app.buttons["feeding.bottomNavigation.pets"].tap()
        XCTAssertTrue(app.scrollViews["creatureListLoaded.loadedList"].waitForExistence(timeout: 5))

        app.buttons["creatureList.bottomNavigation.profile"].tap()
        XCTAssertTrue(app.staticTexts["myProfile.title"].waitForExistence(timeout: 5))
    }


    func testRegistrationPreviewSupportsEditingAndSelections() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-registration")
        app.launch()

        let scrollView = app.scrollViews["registration.scroll"]
        XCTAssertTrue(scrollView.waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["registration.photo.add"].exists)
        XCTAssertEqual(
            app.staticTexts["registration.save.guidance"].label,
            "저장하면 사진으로 캐릭터를 만들 수 있어요"
        )
        // Figma 03: 이름 칸 중심에서 종 칸 중심까지 100pt, 저장 버튼은 화면 아래에서 34pt 위.
        XCTAssertEqual(
            app.buttons["registration.species"].frame.midY - app.textFields["registration.name"].frame.midY,
            100, accuracy: 1
        )
        XCTAssertEqual(app.buttons["registration.save"].frame.maxY, app.frame.maxY - 34, accuracy: 1)

        let name = app.textFields["registration.name"]
        XCTAssertTrue(name.waitForExistence(timeout: 5))
        name.tap()
        let clearName = app.buttons["registration.name.clear"]
        XCTAssertTrue(clearName.waitForExistence(timeout: 3))
        clearName.tap()
        name.tap()
        name.typeText("Sample")
        XCTAssertEqual(name.value as? String, "Sample")
        XCTAssertEqual(app.staticTexts["registration.name.count"].label, "6/30")

        let nameKeyboardDone = app.buttons["registration.keyboard.done"]
        XCTAssertTrue(nameKeyboardDone.waitForExistence(timeout: 3))
        nameKeyboardDone.tap()

        let species = app.buttons["registration.species"]
        species.tap()
        XCTAssertTrue(app.staticTexts["종 선택"].waitForExistence(timeout: 3))
        app.buttons["speciesPicker.select"].tap()
        XCTAssertEqual(species.value as? String, "레오파드 게코")

        let keyboardDone = app.buttons["registration.keyboard.done"]

        let femaleOption = app.buttons["registration.sex.female"]
        if !femaleOption.isHittable {
            scrollView.swipeUp()
        }
        XCTAssertTrue(femaleOption.waitForExistence(timeout: 3))
        femaleOption.tap()
        XCTAssertEqual(femaleOption.value as? String, "선택됨")

        let hatchDate = app.buttons["registration.hatchDate"]
        if !hatchDate.isHittable {
            scrollView.swipeUp()
        }
        hatchDate.tap()
        let datePickerDone = app.buttons["registration.hatchDate.confirm"]
        XCTAssertTrue(datePickerDone.waitForExistence(timeout: 3))
        datePickerDone.tap()

        let feedingInterval = app.textFields["registration.feedingInterval"]
        if !feedingInterval.isHittable {
            scrollView.swipeUp()
        }
        feedingInterval.tap()
        XCTAssertTrue(keyboardDone.waitForExistence(timeout: 3))
        feedingInterval.typeText(XCUIKeyboardKey.delete.rawValue + "6")
        XCTAssertEqual(feedingInterval.value as? String, "6")

        if keyboardDone.waitForExistence(timeout: 2) {
            keyboardDone.tap()
        }

        let memo = app.textViews["registration.memo"]
        let save = app.buttons["registration.save"]
        for _ in 0..<4 {
            if memo.frame.maxY <= save.frame.minY {
                break
            }
            scrollView.swipeUp()
        }
        XCTAssertTrue(memo.waitForExistence(timeout: 3))
        XCTAssertLessThanOrEqual(memo.frame.maxY, save.frame.minY + 2)
        XCTAssertTrue(memo.isHittable)
        XCTAssertEqual(memo.value as? String, "온순함, 손을 좋아함")

        let memoCount = app.staticTexts["registration.memo.count"]
        XCTAssertEqual(memoCount.label, "13/300")

        let memoScreenshot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        memoScreenshot.name = "Registration memo initial content"
        memoScreenshot.lifetime = .keepAlways
        add(memoScreenshot)

        memo.tap()
        let memoKeyboard = app.keyboards.firstMatch
        if !memoKeyboard.waitForExistence(timeout: 3) {
            memo.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        }
        XCTAssertTrue(memoKeyboard.waitForExistence(timeout: 5))
        XCTAssertTrue(keyboardDone.waitForExistence(timeout: 3))
        memo.typeText("!")
        let updatedMemo = memo.value as? String ?? ""
        XCTAssertTrue(updatedMemo.contains("!"))
        XCTAssertEqual(memoCount.label, "\(updatedMemo.count)/300")

        if keyboardDone.waitForExistence(timeout: 2) {
            keyboardDone.tap()
        }

        XCTAssertTrue(save.waitForExistence(timeout: 3))
        save.tap()
        XCTAssertTrue(app.staticTexts["registration.complete.title"].waitForExistence(timeout: 3))
        XCTAssertEqual(app.staticTexts["registration.complete.summary.species.value"].label, "레오파드 게코")
        XCTAssertEqual(app.staticTexts["registration.complete.summary.sex.value"].label, "암컷")
        XCTAssertEqual(app.staticTexts["registration.complete.summary.hatchDate.value"].label, "2024.07.12")
        XCTAssertEqual(app.staticTexts["registration.complete.summary.feedingInterval.value"].label, "6일")
    }

    func testRegistrationInputErrorShowsFigmaSampleAndDisablesSave() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-registration-input-error")
        app.launch()

        let save = app.buttons["registration.save"]
        let feedingInterval = app.textFields["registration.feedingInterval"]
        XCTAssertTrue(save.waitForExistence(timeout: 5))
        XCTAssertFalse(save.isEnabled)
        XCTAssertEqual(feedingInterval.value as? String, "75")
        XCTAssertEqual(app.staticTexts["registration.morph.count"].label, "9/40")
        XCTAssertEqual(
            app.staticTexts["registration.feedingInterval.error"].label,
            "1~60일 사이로 입력해 주세요"
        )
        // Figma 03-0은 항목 사이가 20pt다.
        XCTAssertEqual(
            app.buttons["registration.species"].frame.midY - app.textFields["registration.name"].frame.midY,
            106, accuracy: 1
        )
    }

    func testRegistrationInputErrorKeepsSaveDisabledWhileFeedingIntervalIsInvalid() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-registration-input-error")
        app.launch()

        let save = app.buttons["registration.save"]
        let name = app.textFields["registration.name"]
        XCTAssertTrue(save.waitForExistence(timeout: 5))
        XCTAssertTrue(name.waitForExistence(timeout: 3))
        name.tap()
        name.typeText("욱이")
        XCTAssertFalse(save.isEnabled)
        XCTAssertEqual(app.textFields["registration.feedingInterval"].value as? String, "75")
        XCTAssertTrue(app.staticTexts["registration.feedingInterval.error"].exists)
    }

    func testRegistrationInputErrorValidFeedingIntervalEnablesSaveAndOpensCompletion() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-registration-input-error")
        app.launch()

        let save = app.buttons["registration.save"]
        let name = app.textFields["registration.name"]
        let feedingInterval = app.textFields["registration.feedingInterval"]
        XCTAssertTrue(save.waitForExistence(timeout: 5))
        XCTAssertTrue(name.waitForExistence(timeout: 3))
        name.tap()
        name.typeText("욱이")

        let scrollView = app.scrollViews["registration.scroll"]
        for _ in 0..<3 where !feedingInterval.isHittable {
            scrollView.swipeUp()
        }
        feedingInterval.tap()
        feedingInterval.typeText(XCUIKeyboardKey.delete.rawValue + XCUIKeyboardKey.delete.rawValue + "60")
        XCTAssertEqual(feedingInterval.value as? String, "60")
        XCTAssertFalse(app.staticTexts["registration.feedingInterval.error"].exists)

        app.buttons["registration.keyboard.done"].tap()
        XCTAssertTrue(save.isEnabled)
        save.tap()
        XCTAssertTrue(app.staticTexts["registration.complete.title"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["registration.complete.summary.feedingInterval.value"].label, "60일")
    }

    func testRegistrationInputErrorAcceptsFeedingIntervalBoundsWhenNameIsFilled() {
        for days in ["1", "60"] {
            let app = XCUIApplication()
            app.launchArguments.append("--preview-registration-input-error")
            app.launch()

            let save = app.buttons["registration.save"]
            let name = app.textFields["registration.name"]
            let feedingInterval = app.textFields["registration.feedingInterval"]
            XCTAssertTrue(save.waitForExistence(timeout: 5))
            XCTAssertFalse(save.isEnabled)

            let scrollView = app.scrollViews["registration.scroll"]
            for _ in 0..<3 where !feedingInterval.isHittable {
                scrollView.swipeUp()
            }
            feedingInterval.tap()
            feedingInterval.typeText(XCUIKeyboardKey.delete.rawValue + XCUIKeyboardKey.delete.rawValue + days)
            XCTAssertEqual(feedingInterval.value as? String, days)
            XCTAssertFalse(app.staticTexts["registration.feedingInterval.error"].exists)
            XCTAssertFalse(save.isEnabled, "A valid interval alone must not enable Save without a name")

            app.buttons["registration.keyboard.done"].tap()
            for _ in 0..<3 where !name.isHittable {
                scrollView.swipeDown()
            }
            name.tap()
            name.typeText("욱이")
            XCTAssertTrue(save.isEnabled)
            XCTAssertLessThanOrEqual(
                save.frame.maxY,
                app.buttons["registration.keyboard.done"].frame.minY,
                "The keyboard toolbar must not cover Save"
            )
            save.tap()

            XCTAssertTrue(app.staticTexts["registration.complete.title"].waitForExistence(timeout: 5))
            XCTAssertEqual(
                app.staticTexts["registration.complete.summary.feedingInterval.value"].label,
                "\(days)일"
            )
        }
    }

    func testRegistrationCompletionCreateCharacterOpensPhotoAddPreview() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-registration")
        app.launch()

        let save = app.buttons["registration.save"]
        XCTAssertTrue(save.waitForExistence(timeout: 5))
        save.tap()

        XCTAssertTrue(app.staticTexts["registration.complete.title"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.buttons["registration.complete.createCharacter"].exists)
        app.buttons["registration.complete.createCharacter"].tap()
        XCTAssertTrue(app.staticTexts["사진 추가"].waitForExistence(timeout: 3))
    }

    func testRegistrationSaveShowsCurrentValuesInCompletionSummary() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-registration")
        app.launch()

        let save = app.buttons["registration.save"]
        XCTAssertTrue(save.waitForExistence(timeout: 5))
        save.tap()

        XCTAssertTrue(app.staticTexts["registration.complete.title"].waitForExistence(timeout: 3))
        XCTAssertEqual(app.staticTexts["registration.complete.summary.species.value"].label, "레오파드 게코")
        XCTAssertEqual(app.staticTexts["registration.complete.summary.sex.value"].label, "수컷")
        XCTAssertEqual(app.staticTexts["registration.complete.summary.hatchDate.value"].label, "2024.07.12")
        XCTAssertEqual(app.staticTexts["registration.complete.summary.feedingInterval.value"].label, "4일")

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma 03-6 registration complete iPhone 17e"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }

    func testRegistrationCompletionHomeReturnsToExistingHomePreview() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-home-first-visit")
        app.launch()

        let homeGreeting = app.staticTexts["home.firstVisit.greeting"]
        XCTAssertTrue(homeGreeting.waitForExistence(timeout: 5))
        app.buttons["home.firstVisit.register"].tap()

        let save = app.buttons["registration.save"]
        XCTAssertTrue(save.waitForExistence(timeout: 5))
        save.tap()
        XCTAssertTrue(app.staticTexts["registration.complete.title"].waitForExistence(timeout: 3))
        app.buttons["registration.complete.home"].tap()

        XCTAssertTrue(homeGreeting.waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["home.firstVisit.register"].exists)
    }

    func testPhotoPermissionDeniedShowsFigmaToast() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-photo-permission-denied")
        app.launch()

        let toast = app.staticTexts["photoAdd.permissionToast"]
        XCTAssertTrue(toast.waitForExistence(timeout: 5))
        XCTAssertEqual(toast.label, "사진 접근 권한이 꺼져 있어요 · 설정에서 허용해 주세요")

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma E-6 photo permission denied"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }

    func testPhotoPermissionDeniedCancelClosesSheet() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-photo-permission-denied")
        app.launch()

        let toast = app.staticTexts["photoAdd.permissionToast"]
        XCTAssertTrue(toast.waitForExistence(timeout: 5))
        app.buttons["photoAdd.cancel"].tap()
        XCTAssertTrue(toast.waitForNonExistence(timeout: 3))
    }

    func testPhotoAddWithoutPermissionProblemHidesToast() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-photo-add")
        app.launch()

        XCTAssertTrue(app.buttons["photoAdd.camera"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts["photoAdd.permissionToast"].exists)
    }

    func testHatchDateSheetStartsWithSampleAndConfirmsWheelSelection() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-registration")
        app.launch()

        let hatchDate = app.buttons["registration.hatchDate"]
        XCTAssertTrue(hatchDate.waitForExistence(timeout: 5))
        XCTAssertTrue((hatchDate.label).contains("2024.07.12"))
        hatchDate.tap()

        let confirm = app.buttons["registration.hatchDate.confirm"]
        let close = app.buttons["registration.hatchDate.close"]
        XCTAssertTrue(confirm.waitForExistence(timeout: 5))
        XCTAssertTrue(close.exists)
        assertSheetReachesBottomEdge(saveButton: confirm, in: app)

        let yearWheel = app.buttons["registration.hatchDate.year.option.2024"]
        XCTAssertTrue(yearWheel.waitForExistence(timeout: 3))
        XCTAssertEqual(app.buttons["registration.hatchDate.year.option.2024"].value as? String, "선택됨")
        XCTAssertEqual(app.buttons["registration.hatchDate.month.option.7"].value as? String, "선택됨")
        XCTAssertEqual(app.buttons["registration.hatchDate.day.option.12"].value as? String, "선택됨")

        let sheetScreenshot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        sheetScreenshot.name = "Hatch date selection sheet"
        sheetScreenshot.lifetime = .keepAlways
        add(sheetScreenshot)

        app.buttons["registration.hatchDate.year.option.2023"].tap()
        XCTAssertEqual(app.buttons["registration.hatchDate.year.option.2023"].value as? String, "선택됨")
        app.buttons["registration.hatchDate.month.option.8"].tap()
        app.buttons["registration.hatchDate.day.option.13"].tap()
        confirm.tap()
        let exactDateApplied = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "label CONTAINS %@", "2023.08.13"),
            object: hatchDate
        )
        XCTAssertEqual(XCTWaiter.wait(for: [exactDateApplied], timeout: 3), .completed)
    }

    func testHatchDateYearWheelDragChangesAndConfirmsSelection() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-registration")
        app.launch()

        let hatchDate = app.buttons["registration.hatchDate"]
        XCTAssertTrue(hatchDate.waitForExistence(timeout: 5))
        hatchDate.tap()

        let yearWheel = app.descendants(matching: .any)
            .matching(identifier: "registration.hatchDate.year")
            .firstMatch
        XCTAssertTrue(yearWheel.waitForExistence(timeout: 5))
        XCTAssertEqual(yearWheel.value as? String, "2024년")

        let dragStart = yearWheel.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.82))
        let dragEnd = yearWheel.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.18))
        dragStart.press(forDuration: 0.05, thenDragTo: dragEnd)

        let selectedYear = app.buttons.matching(
            NSPredicate(
                format: "identifier BEGINSWITH %@ AND value == %@",
                "registration.hatchDate.year.option.",
                "선택됨"
            )
        ).firstMatch
        XCTAssertTrue(selectedYear.waitForExistence(timeout: 3))
        let selectedYearLabel = selectedYear.label
        XCTAssertNotEqual(selectedYearLabel, "2024년")

        app.buttons["registration.hatchDate.confirm"].tap()
        let confirmedYear = selectedYearLabel.replacingOccurrences(of: "년", with: "")
        let draggedDateApplied = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "label CONTAINS %@", "\(confirmedYear).07.12"),
            object: hatchDate
        )
        XCTAssertEqual(XCTWaiter.wait(for: [draggedDateApplied], timeout: 3), .completed)
    }

    func testHatchDateMonthAndYearChangesClampDayToMonthEnd() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-registration")
        app.launch()

        let hatchDate = app.buttons["registration.hatchDate"]
        XCTAssertTrue(hatchDate.waitForExistence(timeout: 5))
        hatchDate.tap()

        selectHatchDateWheelValue(31, component: "day", suffix: "일", in: app)
        selectHatchDateWheelValue(2023, component: "year", suffix: "년", in: app)
        selectHatchDateWheelValue(2, component: "month", suffix: "월", in: app)

        let day28 = app.buttons["registration.hatchDate.day.option.28"]
        XCTAssertTrue(day28.waitForExistence(timeout: 3))
        XCTAssertEqual(day28.value as? String, "선택됨")
        app.buttons["registration.hatchDate.confirm"].tap()

        let clampedDateApplied = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "label CONTAINS %@", "2023.02.28"),
            object: hatchDate
        )
        XCTAssertEqual(XCTWaiter.wait(for: [clampedDateApplied], timeout: 3), .completed)
    }

    func testHatchDateLeapYearFebruaryIncludesDay29() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-registration")
        app.launch()

        let hatchDate = app.buttons["registration.hatchDate"]
        XCTAssertTrue(hatchDate.waitForExistence(timeout: 5))
        hatchDate.tap()

        selectHatchDateWheelValue(31, component: "day", suffix: "일", in: app)
        selectHatchDateWheelValue(2, component: "month", suffix: "월", in: app)

        let day29 = app.buttons["registration.hatchDate.day.option.29"]
        XCTAssertTrue(day29.waitForExistence(timeout: 3))
        XCTAssertEqual(day29.value as? String, "선택됨")
        app.buttons["registration.hatchDate.confirm"].tap()

        let leapDateApplied = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "label CONTAINS %@", "2024.02.29"),
            object: hatchDate
        )
        XCTAssertEqual(XCTWaiter.wait(for: [leapDateApplied], timeout: 3), .completed)
    }

    func testHatchDateCloseDiscardsMonthOnlyPrecisionDraft() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-registration")
        app.launch()

        let hatchDate = app.buttons["registration.hatchDate"]
        XCTAssertTrue(hatchDate.waitForExistence(timeout: 5))
        hatchDate.tap()

        let monthOnly = app.buttons["registration.hatchDate.monthOnly"]
        XCTAssertTrue(monthOnly.waitForExistence(timeout: 3))
        monthOnly.tap()
        XCTAssertEqual(monthOnly.value as? String, "선택됨")
        app.buttons["registration.hatchDate.close"].tap()
        XCTAssertTrue(hatchDate.label.contains("2024.07.12"))

        hatchDate.tap()
        let reopenedMonthOnly = app.buttons["registration.hatchDate.monthOnly"]
        XCTAssertTrue(reopenedMonthOnly.waitForExistence(timeout: 3))
        XCTAssertEqual(reopenedMonthOnly.value as? String, "선택 안 됨")
        app.buttons["registration.hatchDate.close"].tap()
        XCTAssertTrue(hatchDate.waitForExistence(timeout: 3))
        XCTAssertTrue(hatchDate.label.contains("2024.07.12"))
    }

    func testHatchDateMonthOnlyDisablesDayWheelButKeepsOtherControlsEnabled() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-registration")
        app.launch()

        let hatchDate = app.buttons["registration.hatchDate"]
        XCTAssertTrue(hatchDate.waitForExistence(timeout: 5))
        XCTAssertTrue(hatchDate.label.contains("2024.07.12"))
        hatchDate.tap()

        let monthOnly = app.buttons["registration.hatchDate.monthOnly"]
        let year = app.buttons["registration.hatchDate.year.option.2024"]
        let month = app.buttons["registration.hatchDate.month.option.7"]
        let day = app.buttons["registration.hatchDate.day.option.12"]
        let confirm = app.buttons["registration.hatchDate.confirm"]
        XCTAssertTrue(monthOnly.waitForExistence(timeout: 3))
        XCTAssertTrue(year.exists)
        XCTAssertTrue(month.exists)
        XCTAssertTrue(day.exists)
        XCTAssertTrue(confirm.exists)
        XCTAssertTrue(year.isEnabled)
        XCTAssertTrue(month.isEnabled)
        XCTAssertTrue(day.isEnabled)
        XCTAssertTrue(confirm.isEnabled)

        monthOnly.tap()

        XCTAssertFalse(day.isEnabled)
        XCTAssertTrue(year.isEnabled)
        XCTAssertTrue(month.isEnabled)
        XCTAssertTrue(confirm.isEnabled)
        XCTAssertEqual(day.value as? String, "선택됨")

        confirm.tap()
        XCTAssertTrue(hatchDate.waitForExistence(timeout: 3))
        XCTAssertTrue(hatchDate.label.contains("2024.07"))
        XCTAssertFalse(hatchDate.label.contains("2024.07.12"))
    }

    func testHatchDateTogglingMonthOnlyOffReenablesDaySelection() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-registration")
        app.launch()

        let hatchDate = app.buttons["registration.hatchDate"]
        XCTAssertTrue(hatchDate.waitForExistence(timeout: 5))
        hatchDate.tap()

        let monthOnly = app.buttons["registration.hatchDate.monthOnly"]
        let day13 = app.buttons["registration.hatchDate.day.option.13"]
        let confirm = app.buttons["registration.hatchDate.confirm"]
        XCTAssertTrue(monthOnly.waitForExistence(timeout: 3))
        XCTAssertTrue(day13.waitForExistence(timeout: 3))
        XCTAssertTrue(day13.isEnabled)

        monthOnly.tap()
        XCTAssertFalse(day13.isEnabled)
        XCTAssertEqual(monthOnly.value as? String, "선택됨")

        monthOnly.tap()
        XCTAssertTrue(day13.isEnabled)
        XCTAssertEqual(monthOnly.value as? String, "선택 안 됨")
        day13.tap()
        XCTAssertEqual(day13.value as? String, "선택됨")
        confirm.tap()

        let exactDateApplied = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "label CONTAINS %@", "2024.07.13"),
            object: hatchDate
        )
        XCTAssertEqual(XCTWaiter.wait(for: [exactDateApplied], timeout: 3), .completed)
    }

    func testHatchDateMonthOnlyConfirmDisplaysMonthAndExactSelectionRestoresDay() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-registration")
        app.launch()

        let hatchDate = app.buttons["registration.hatchDate"]
        XCTAssertTrue(hatchDate.waitForExistence(timeout: 5))
        hatchDate.tap()

        let monthOnly = app.buttons["registration.hatchDate.monthOnly"]
        XCTAssertTrue(monthOnly.waitForExistence(timeout: 5))
        XCTAssertEqual(monthOnly.value as? String, "선택 안 됨")
        app.buttons["registration.hatchDate.year.option.2023"].tap()
        app.buttons["registration.hatchDate.month.option.6"].tap()
        monthOnly.tap()
        XCTAssertEqual(monthOnly.value as? String, "선택됨")
        app.buttons["registration.hatchDate.confirm"].tap()

        let monthDateApplied = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "label CONTAINS %@", "2023.06"),
            object: hatchDate
        )
        XCTAssertEqual(XCTWaiter.wait(for: [monthDateApplied], timeout: 3), .completed)
        XCTAssertFalse(hatchDate.label.contains("2023.06.12"))

        hatchDate.tap()
        let exactDateToggle = app.buttons["registration.hatchDate.monthOnly"]
        XCTAssertTrue(exactDateToggle.waitForExistence(timeout: 3))
        XCTAssertEqual(exactDateToggle.value as? String, "선택됨")
        exactDateToggle.tap()
        app.buttons["registration.hatchDate.confirm"].tap()

        let exactDateRestored = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "label CONTAINS %@", "2023.06.12"),
            object: hatchDate
        )
        XCTAssertEqual(XCTWaiter.wait(for: [exactDateRestored], timeout: 3), .completed)
        XCTAssertTrue(hatchDate.label.contains("2023.06.12"))
    }

    func testHatchDateCloseDismissesWithoutApplyingWheelChanges() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-registration")
        app.launch()

        let hatchDate = app.buttons["registration.hatchDate"]
        XCTAssertTrue(hatchDate.waitForExistence(timeout: 5))
        hatchDate.tap()

        let yearOption = app.buttons["registration.hatchDate.year.option.2023"]
        XCTAssertTrue(yearOption.waitForExistence(timeout: 3))
        yearOption.tap()

        let close = app.buttons["registration.hatchDate.close"]
        XCTAssertTrue(close.waitForExistence(timeout: 3))
        close.tap()
        XCTAssertFalse(app.buttons["registration.hatchDate.confirm"].waitForExistence(timeout: 2))
        XCTAssertTrue(hatchDate.label.contains("2024.07.12"))
    }

    private func selectHatchDateWheelValue(
        _ target: Int,
        component: String,
        suffix: String,
        in app: XCUIApplication
    ) {
        let identifierPrefix = "registration.hatchDate.\(component).option."
        let selectedWheelValue = app.buttons.matching(
            NSPredicate(format: "identifier BEGINSWITH %@ AND value == %@", identifierPrefix, "선택됨")
        ).firstMatch

        XCTAssertTrue(selectedWheelValue.waitForExistence(timeout: 3))
        guard let currentValue = Int(selectedWheelValue.label.replacingOccurrences(of: suffix, with: "")) else {
            XCTFail("Could not read the selected \(component) wheel value")
            return
        }

        guard currentValue != target else { return }
        let direction = target > currentValue ? 1 : -1
        for nextValue in stride(from: currentValue + direction, through: target, by: direction) {
            let option = app.buttons["\(identifierPrefix)\(nextValue)"]
            XCTAssertTrue(option.waitForExistence(timeout: 3))
            option.tap()
        }
    }

    func testPhotoAddSheetCanOpenAndDismissWithoutLaunchingCameraOrAlbum() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-photo-add")
        app.launch()

        XCTAssertTrue(app.staticTexts["사진 추가"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.staticTexts["캐릭터는 이 사진을 바탕으로 만들어져요"].exists)
        XCTAssertTrue(app.buttons["photoAdd.camera"].exists)
        XCTAssertTrue(app.buttons["photoAdd.album"].exists)
        XCTAssertTrue(app.staticTexts["위에서 내려다본 전신이 보이게"].exists)
        XCTAssertTrue(app.staticTexts["밝은 곳에서 그림자 없이"].exists)
        XCTAssertTrue(app.staticTexts["배경은 단순할수록 좋아요"].exists)

        let shot = XCTAttachment(screenshot: app.screenshot())
        shot.name = "Figma 03-1 photo add sheet"
        shot.lifetime = .keepAlways
        add(shot)

        app.buttons["photoAdd.cancel"].tap()
        XCTAssertTrue(app.staticTexts["새 친구 등록"].waitForExistence(timeout: 3))
    }

    func testPhotoAddChoicesShowPreviewOnlyNotice() {
        for (choice, titleIdentifier, expectedTitle) in [
            ("photoAdd.camera", "사진을 읽는 중…", "사진을 읽는 중…"),
            ("photoAdd.album", "photoPreview.title", "사진을 찾지 못했어요")
        ] {
            let app = XCUIApplication()
            app.launchArguments.append("--preview-photo-add")
            app.launch()
            let option = app.buttons[choice]
            XCTAssertTrue(option.waitForExistence(timeout: 3))
            option.tap()
            let title = app.staticTexts[titleIdentifier]
            XCTAssertTrue(title.waitForExistence(timeout: 3))
            XCTAssertEqual(title.label, expectedTitle)
            if choice == "photoAdd.camera" {
                app.buttons["generation.cancel"].tap()
                XCTAssertTrue(app.staticTexts["사진 추가"].waitForExistence(timeout: 3))
                app.buttons["photoAdd.close"].tap()
                XCTAssertTrue(app.staticTexts["새 친구 등록"].waitForExistence(timeout: 3))
            } else {
                app.buttons["photoPreview.close"].tap()
                XCTAssertTrue(app.staticTexts["새 친구 등록"].waitForExistence(timeout: 3))
            }
        }
    }

    func testCharacterGenerationPreviewShowsSampleProgressAndCancelReturnsToPhotoAdd() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-character-generation")
        app.launch()

        XCTAssertTrue(app.staticTexts["사진을 읽는 중…"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.staticTexts["generation.progress"].exists)
        XCTAssertTrue(app.staticTexts["기기에서 주요 색 추출"].exists)
        XCTAssertTrue(app.staticTexts["AI 분석 (체형·무늬·색 4개)"].exists)
        XCTAssertTrue(app.staticTexts["캐릭터 생성"].exists)

        // Figma 03-2: 단계 행 높이 43 + 구분선 1, 취소 버튼 높이 50, 아래 여백 34.
        let firstStep = app.staticTexts["기기에서 주요 색 추출"].frame
        let secondStep = app.staticTexts["AI 분석 (체형·무늬·색 4개)"].frame
        XCTAssertEqual(secondStep.midY - firstStep.midY, 44, accuracy: 1)
        let cancel = app.buttons["generation.cancel"].frame
        XCTAssertEqual(cancel.height, 50, accuracy: 1)
        XCTAssertEqual(app.frame.maxY - cancel.maxY, 34, accuracy: 2)

        let shot = XCTAttachment(screenshot: app.screenshot())
        shot.name = "Figma 03-2 character generation"
        shot.lifetime = .keepAlways
        add(shot)

        app.buttons["generation.cancel"].tap()
        XCTAssertTrue(app.staticTexts["사진 추가"].waitForExistence(timeout: 3))
    }

    func testCharacterCreationFailureShowsServerMessage() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-character-creation-failed")
        app.launch()

        let title = app.staticTexts["characterNotFound.title"]
        XCTAssertTrue(title.waitForExistence(timeout: 5))
        XCTAssertEqual(title.label, "캐릭터를 만들지 못했어요")
        XCTAssertTrue(app.staticTexts["서버가 잠시 바빠요. 잠시 후 다시 시도해 주세요"].exists)

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma E-7 character creation failed"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }

    func testCharacterCreationFailureHidesNotFoundOnlyElements() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-character-creation-failed")
        app.launch()

        let title = app.staticTexts["characterNotFound.title"]
        XCTAssertTrue(title.waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["characterCreationFailed.retry"].exists)
        XCTAssertFalse(app.buttons["characterNotFound.directEdit"].exists)
        XCTAssertFalse(app.staticTexts["characterNotFound.unsupportedFileToast"].exists)
    }

    func testCharacterCreationFailureOpensPhotoSheet() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-character-creation-failed")
        app.launch()

        let title = app.staticTexts["characterNotFound.title"]
        XCTAssertTrue(title.waitForExistence(timeout: 5))
        app.buttons["characterNotFound.chooseAnotherPhoto"].tap()
        XCTAssertTrue(app.buttons["photoAdd.camera"].waitForExistence(timeout: 5))
    }

    func testCharacterGenerationCloseReturnsToRegistration() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-character-generation")
        app.launch()

        XCTAssertTrue(app.staticTexts["사진을 읽는 중…"].waitForExistence(timeout: 3))
        app.buttons["generation.close"].tap()
        XCTAssertTrue(app.staticTexts["새 친구 등록"].waitForExistence(timeout: 3))
    }

    func testAlbumPreviewCanChooseAnotherPhoto() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-photo-add")
        app.launch()
        app.buttons["photoAdd.album"].tap()
        XCTAssertTrue(app.staticTexts["photoPreview.title"].waitForExistence(timeout: 3))
        app.buttons["photoPreview.manualEdit"].tap()
        XCTAssertTrue(app.alerts["직접 고치기 미리보기"].waitForExistence(timeout: 3))
        app.alerts.buttons["확인"].tap()
        app.buttons["photoPreview.chooseAnother"].tap()
        XCTAssertTrue(app.staticTexts["사진 추가"].waitForExistence(timeout: 3))
    }

    func testFeedingRecordPreviewSupportsSelectionAndEditing() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-feeding-record")
        app.launch()

        let scrollView = app.scrollViews["feeding.scroll"]
        XCTAssertTrue(scrollView.waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["기록 추가"].exists)

        let cricket = app.buttons["feeding.food.cricket"]
        let mealworm = app.buttons["feeding.food.mealworm"]
        XCTAssertTrue(cricket.waitForExistence(timeout: 3))
        XCTAssertEqual(cricket.value as? String, "선택됨")
        let foodChips = [
            cricket,
            mealworm,
            app.buttons["feeding.food.dubia"],
            app.buttons["feeding.food.superworm"]
        ]
        for chip in foodChips {
            XCTAssertTrue(chip.waitForExistence(timeout: 3))
            XCTAssertGreaterThanOrEqual(chip.frame.width, 44, "\(chip.identifier) width")
            XCTAssertGreaterThanOrEqual(chip.frame.height, 44, "\(chip.identifier) height")
        }
        mealworm.tap()
        XCTAssertEqual(mealworm.value as? String, "선택됨")
        cricket.tap()

        let quantity = app.staticTexts["feeding.quantity.value"]
        XCTAssertEqual(quantity.label, "5")
        app.buttons["feeding.quantity.decrease"].tap()
        XCTAssertEqual(quantity.label, "4")
        app.buttons["feeding.quantity.increase"].tap()
        XCTAssertEqual(quantity.label, "5")

        let notEaten = app.buttons["feeding.notEaten"]
        XCTAssertEqual(notEaten.value as? String, "끔")
        notEaten.tap()
        XCTAssertEqual(notEaten.value as? String, "켬")
        notEaten.tap()

        let memo = app.textFields["feeding.memo"]
        if !memo.isHittable {
            scrollView.swipeUp()
        }
        XCTAssertTrue(memo.waitForExistence(timeout: 3))
        XCTAssertEqual(memo.value as? String, "잘 받아먹음")
        memo.tap()
        XCTAssertTrue(app.buttons["feeding.memo.done"].waitForExistence(timeout: 5))
        let keyboard = app.keyboards.firstMatch
        XCTAssertTrue(keyboard.waitForExistence(timeout: 5))
        let clearMemo = app.buttons["feeding.memo.clear"]
        XCTAssertTrue(clearMemo.waitForExistence(timeout: 3))
        let clearMemoIsHittable = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "hittable == true"),
            object: clearMemo
        )
        XCTAssertEqual(XCTWaiter.wait(for: [clearMemoIsHittable], timeout: 5), .completed)
        XCTAssertLessThan(clearMemo.frame.maxY, keyboard.frame.minY, "Memo clear control must sit above the keyboard")
        clearMemo.tap()
        memo.typeText("잘 먹었어요")
        XCTAssertEqual(memo.value as? String, "잘 먹었어요")

        let keyboardDone = app.buttons["feeding.memo.done"]
        if keyboardDone.waitForExistence(timeout: 2) {
            keyboardDone.tap()
        }

        let save = app.buttons["feeding.save"]
        if !save.isHittable {
            scrollView.swipeUp()
        }
        save.tap()
        XCTAssertTrue(app.alerts["저장 미리보기"].waitForExistence(timeout: 3))
    }

    func testFeedingRefusalPreviewDisablesInputsAndSavesSampleOnly() {
        let app = XCUIApplication()
        app.launchArguments.append(contentsOf: ["--preview-feeding-record", "--preview-feeding-refusal"])
        app.launch()

        let scrollView = app.scrollViews["feeding.scroll"]
        XCTAssertTrue(scrollView.waitForExistence(timeout: 5))
        XCTAssertEqual(app.buttons["feeding.type.feeding"].value as? String, "선택됨")

        let refusal = app.buttons["feeding.notEaten"]
        XCTAssertTrue(refusal.waitForExistence(timeout: 3))
        XCTAssertEqual(refusal.value as? String, "켬")
        XCTAssertEqual(app.staticTexts["feeding.refusal.helper"].label, "안 먹음으로 기록하면 수량은 0으로 저장돼요")

        let quantity = app.staticTexts["feeding.quantity.value"]
        let decrease = app.buttons["feeding.quantity.decrease"]
        let increase = app.buttons["feeding.quantity.increase"]
        let cricket = app.buttons["feeding.food.cricket"]
        let mealworm = app.buttons["feeding.food.mealworm"]
        XCTAssertEqual(quantity.label, "0")
        XCTAssertFalse(decrease.isEnabled)
        XCTAssertFalse(increase.isEnabled)
        XCTAssertFalse(cricket.isEnabled)
        XCTAssertFalse(mealworm.isEnabled)

        let refusalScreenshot = XCTAttachment(screenshot: app.screenshot())
        refusalScreenshot.name = "Figma 04-4 feeding refusal iPhone 17e"
        refusalScreenshot.lifetime = .keepAlways
        add(refusalScreenshot)

        refusal.tap()
        XCTAssertEqual(refusal.value as? String, "끔")
        XCTAssertEqual(quantity.label, "5")
        XCTAssertTrue(decrease.isEnabled)
        XCTAssertTrue(increase.isEnabled)
        XCTAssertTrue(cricket.isEnabled)
        mealworm.tap()
        XCTAssertEqual(mealworm.value as? String, "선택됨")
        decrease.tap()
        XCTAssertEqual(quantity.label, "4")

        refusal.tap()
        XCTAssertEqual(refusal.value as? String, "켬")
        XCTAssertEqual(quantity.label, "0")
        XCTAssertFalse(increase.isEnabled)

        let memo = app.textFields["feeding.memo"]
        if !memo.isHittable {
            scrollView.swipeUp()
        }
        XCTAssertEqual(memo.value as? String, "잘 받아먹음")

        let save = app.buttons["feeding.save"]
        XCTAssertTrue(save.isHittable)
        save.tap()
        XCTAssertTrue(app.otherElements["home.moltSavePreview.header"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["home.moltSavePreview.disclosure"].exists)
        XCTAssertTrue(app.otherElements["home.moltSavePreview.records"].exists)
    }

    func testCreatureDetailFeedingRefusalPreviewMatchesFigmaStateAndRestoresQuantity() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-creature-detail-feeding-refusal")
        app.launch()

        XCTAssertTrue(app.scrollViews["creatureDetail.scroll"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["레오파드 게코 · 탠저린 · 수컷 · 생후 2년 3개월"].exists)
        XCTAssertEqual(app.buttons["creatureDetail.food.귀뚜라미"].value as? String, "선택됨")
        XCTAssertEqual(app.staticTexts["creatureDetail.quantity.value"].label, "0")
        XCTAssertEqual(app.buttons["creatureDetail.notEaten"].value as? String, "켬")
        XCTAssertTrue(app.staticTexts["creatureDetail.refusal.helper"].exists)
        XCTAssertEqual(app.textFields["creatureDetail.memo"].value as? String, "메모 (선택)")
        for title in ["급여", "탈피", "체중", "청소", "환경"] {
            XCTAssertTrue(app.images["creatureDetail.category.icon.\(title)"].exists)
        }

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma 05-a2 feeding refusal iPhone 17e"
        screenshot.lifetime = .keepAlways
        add(screenshot)

        let chart = app.otherElements["creatureDetail.weightChart"]
        let scrollView = app.scrollViews["creatureDetail.scroll"]
        for _ in 0..<6 where !chart.isHittable {
            scrollView.swipeUp()
        }
        XCTAssertTrue(chart.waitForExistence(timeout: 3))
        XCTAssertTrue(app.staticTexts["체중 변화"].exists)

        let chartScreenshot = XCTAttachment(screenshot: app.screenshot())
        chartScreenshot.name = "Figma 05-a2 graph iPhone 17e"
        chartScreenshot.lifetime = .keepAlways
        add(chartScreenshot)

        let lastManagementRow = app.buttons["creatureDetail.management.3"]
        for _ in 0..<6 where !lastManagementRow.isHittable {
            scrollView.swipeUp()
        }
        XCTAssertTrue(lastManagementRow.waitForExistence(timeout: 3))
        XCTAssertTrue(app.staticTexts["creatureDetail.record.title.weight-1020"].exists)
        XCTAssertEqual(app.staticTexts["creatureDetail.record.detail.weight-1020"].label, "53.4g · +1.4g")
        XCTAssertTrue(app.staticTexts["creatureDetail.record.title.feeding-1016"].exists)
        XCTAssertEqual(app.staticTexts["creatureDetail.record.detail.feeding-1016"].label, "귀뚜라미 5마리")
        XCTAssertEqual(app.staticTexts["creatureDetail.record.title.weight-1013"].label, "체중")
        for index in 0..<4 {
            XCTAssertTrue(app.buttons["creatureDetail.management.\(index)"].isHittable)
            XCTAssertTrue(app.images["creatureDetail.management.icon.\(index)"].exists)
            XCTAssertEqual(app.staticTexts["creatureDetail.management.badge.\(index)"].label, "준비 중")
        }

        let lowerSectionsScreenshot = XCTAttachment(screenshot: app.screenshot())
        lowerSectionsScreenshot.name = "Figma 05-a2 recent and management iPhone 17e"
        lowerSectionsScreenshot.lifetime = .keepAlways
        add(lowerSectionsScreenshot)

        let notEaten = app.buttons["creatureDetail.notEaten"]
        for _ in 0..<6 where !notEaten.isHittable {
            scrollView.swipeDown()
        }
        notEaten.tap()
        XCTAssertEqual(app.staticTexts["creatureDetail.quantity.value"].label, "5")
        XCTAssertEqual(notEaten.value as? String, "끔")
    }

    func testCoolingModePreviewShowsSampleSheetAndKeepsStartPreviewOnly() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-cooling-mode")
        app.launch()

        XCTAssertTrue(app.staticTexts["coolingMode.title"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["coolingMode.subtitle"].label, "기간 동안 급여 알림과 거식 경고를 멈춰요")
        XCTAssertEqual(app.staticTexts["coolingMode.startDate.value"].label, "11월 15일")
        XCTAssertEqual(app.staticTexts["coolingMode.endDate.value"].label, "2월 20일")
        XCTAssertEqual(app.staticTexts["coolingMode.status"].label, "휴면 중 · Zzz")
        XCTAssertEqual(
            app.staticTexts["coolingMode.preview.description"].label,
            "캐릭터는 은신처에서 잠들고, 종료일에 깨어나요"
        )
        XCTAssertEqual(app.staticTexts["coolingMode.preview.disclaimer"].label, "중간에 끄면 바로 일반 상태로 돌아가요")
        // Figma 05-g: 제목은 화면 아래에서 351, 시작 버튼은 높이 48에 아래 여백 34.
        XCTAssertEqual(app.frame.maxY - app.staticTexts["coolingMode.title"].frame.minY, 350, accuracy: 4)
        let start = app.buttons["coolingMode.start"].frame
        XCTAssertEqual(start.height, 48, accuracy: 1)
        XCTAssertEqual(app.frame.maxY - start.maxY, 34, accuracy: 2)

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma 05-g cooling mode preview"
        screenshot.lifetime = .keepAlways
        add(screenshot)

        app.buttons["coolingMode.start"].tap()
        let previewAlert = app.alerts["미리보기"]
        XCTAssertTrue(previewAlert.waitForExistence(timeout: 3))
        XCTAssertTrue(
            previewAlert.staticTexts["화면 미리보기에서는 쿨링 모드를 시작하거나 실제 상태를 바꾸지 않아요."].exists
        )
    }

    func testCoolingModePreviewCloseReturnsToCreatureDetail() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-cooling-mode")
        app.launch()

        XCTAssertTrue(app.buttons["coolingMode.close"].waitForExistence(timeout: 5))
        app.buttons["coolingMode.close"].tap()

        XCTAssertTrue(app.staticTexts["creatureDetail.description"].waitForExistence(timeout: 3))
        XCTAssertEqual(
            app.staticTexts["creatureDetail.description"].label,
            "레오파드 게코 · 탠저린 · 수컷 · 생후 2년 3개월"
        )
        XCTAssertFalse(app.staticTexts["coolingMode.title"].exists)
    }

    func testMoltRecordPreviewSupportsLocalSelectionDateAndSaveRoute() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-feeding-record")
        app.launch()

        let molting = app.buttons["feeding.type.molting"]
        XCTAssertTrue(molting.waitForExistence(timeout: 5))
        molting.tap()
        XCTAssertEqual(molting.value as? String, "선택됨")
        XCTAssertEqual(app.buttons["feeding.molting.date"].frame.height, 49, accuracy: 1)

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma 04-1 molting record"
        screenshot.lifetime = .keepAlways
        add(screenshot)

        let complete = app.buttons["feeding.molting.status.complete"]
        let scrollView = app.scrollViews["feeding.scroll"]
        let completeStatusTop = complete.frame.minY
        scrollView.swipeUp()
        XCTAssertEqual(complete.frame.minY, completeStatusTop, accuracy: 1)
        let partial = app.buttons["feeding.molting.status.partial"]
        XCTAssertEqual(complete.value as? String, "선택됨")
        XCTAssertEqual(app.buttons["feeding.molting.status.blueStage"].value as? String, "선택 안 됨")
        partial.tap()
        XCTAssertEqual(partial.value as? String, "선택됨")

        let toe = app.buttons["feeding.molting.area.toe"]
        let tailTip = app.buttons["feeding.molting.area.tailTip"]
        let none = app.buttons["feeding.molting.area.none"]
        XCTAssertEqual(toe.value as? String, "선택됨")
        XCTAssertEqual(tailTip.value as? String, "선택됨")
        none.tap()
        XCTAssertEqual(none.value as? String, "선택됨")
        XCTAssertEqual(toe.value as? String, "선택 안 됨")
        XCTAssertEqual(tailTip.value as? String, "선택 안 됨")
        toe.tap()
        XCTAssertEqual(toe.value as? String, "선택됨")
        XCTAssertEqual(none.value as? String, "선택 안 됨")

        let date = app.buttons["feeding.molting.date"]
        XCTAssertTrue(date.label.contains("10월 20일 오전 9:12"))
        date.tap()
        let dateDone = app.buttons["feeding.molting.date.done"]
        XCTAssertTrue(dateDone.waitForExistence(timeout: 3))
        dateDone.tap()

        let memo = app.textFields["feeding.molting.memo"]
        if !memo.isHittable {
            app.scrollViews["feeding.scroll"].swipeUp()
        }
        XCTAssertEqual(memo.value as? String, "발가락 허물은 미온수로 불려서 제거")

        let save = app.buttons["feeding.save"]
        if !save.isHittable {
            app.scrollViews["feeding.scroll"].swipeUp()
        }
        save.tap()

        XCTAssertTrue(app.otherElements["home.moltSavePreview.header"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["home.moltSavePreview.disclosure"].exists)
        XCTAssertTrue(app.otherElements["home.moltSavePreview.records"].exists)
        let saved = XCTAttachment(screenshot: app.screenshot())
        saved.name = "Figma 04-3 after molting save"
        saved.lifetime = .keepAlways
        add(saved)
        app.buttons["home.moltSavePreview.undo"].tap()
        XCTAssertTrue(app.staticTexts["기록 추가"].waitForExistence(timeout: 3))
        XCTAssertEqual(partial.value as? String, "선택됨")
        XCTAssertEqual(toe.value as? String, "선택됨")
    }

    func testSheddingHistoryPreviewShowsSampleAndOpensMoltRecord() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-shedding-history")
        app.launch()

        XCTAssertTrue(app.staticTexts["sheddingHistory.title"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["sheddingHistory.summary.averageCycle"].label, "21일")
        XCTAssertEqual(app.staticTexts["sheddingHistory.summary.nextEstimate"].label, "10월 29일")
        XCTAssertEqual(app.staticTexts["sheddingHistory.summary.yearlyCount"].label, "9회")
        XCTAssertTrue(app.staticTexts["10월 8일"].exists)
        XCTAssertTrue(app.staticTexts["발가락 확인 완료"].exists)
        XCTAssertTrue(app.staticTexts["꼬리 끝 허물 제거"].exists)

        let recordButton = app.buttons["sheddingHistory.recordShedding"]
        XCTAssertTrue(recordButton.waitForExistence(timeout: 3))
        assertFigmaBottomButton(recordButton, in: app)
        recordButton.tap()

        let molting = app.buttons["feeding.type.molting"]
        XCTAssertTrue(molting.waitForExistence(timeout: 5))
        XCTAssertEqual(molting.value as? String, "선택됨")
    }

    func testFeedingCycleSettingsSelectionUpdatesNextFeedingSample() {
        let app = launchFeedingCycleSettingsPreview()
        XCTAssertTrue(app.staticTexts["cycleSettings.title"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["cycleSettings.nextFeeding"].label, "10월 24일 (토)")
        assertSheetReachesBottomEdge(saveButton: app.buttons["cycleSettings.save"], in: app)
        let fiveDays = app.buttons["cycleSettings.day.5"]
        XCTAssertTrue(fiveDays.waitForExistence(timeout: 3))
        fiveDays.tap()
        XCTAssertEqual(fiveDays.value as? String, "선택됨")
        XCTAssertEqual(app.staticTexts["cycleSettings.nextFeeding"].label, "10월 25일 (일)")
    }

    func testFeedingCycleSettingsReminderPickerUsesFullHitAreaAndDismisses() {
        let app = launchFeedingCycleSettingsPreview()
        let reminderTime = app.buttons["cycleSettings.reminderTime"]
        XCTAssertTrue(reminderTime.isHittable)
        XCTAssertGreaterThanOrEqual(reminderTime.frame.height, 48)
        reminderTime.tap()
        XCTAssertEqual(reminderTime.value as? String, "시간 선택 열림")
        let pickerScreenshot = XCTAttachment(screenshot: app.screenshot())
        pickerScreenshot.name = "Figma 05-5 local reminder picker iPhone 17e"
        pickerScreenshot.lifetime = .keepAlways
        add(pickerScreenshot)
        XCTAssertTrue(app.buttons["cycleSettings.timePicker.done"].waitForExistence(timeout: 3))
        app.buttons["cycleSettings.timePicker.done"].tap()
        XCTAssertEqual(reminderTime.value as? String, "시간 선택 닫힘")
        XCTAssertFalse(app.buttons["cycleSettings.timePicker.done"].exists)
    }

    func testFeedingCycleSettingsSaveAndCloseReturnToDetailPreview() {
        let app = launchFeedingCycleSettingsPreview()
        app.buttons["cycleSettings.save"].tap()
        XCTAssertFalse(app.staticTexts["cycleSettings.title"].exists)
        XCTAssertTrue(app.staticTexts["creatureDetailRecordEmpty.description"].waitForExistence(timeout: 3))

        app.terminate()
        app.launch()
        XCTAssertTrue(app.staticTexts["cycleSettings.title"].waitForExistence(timeout: 5))
        app.buttons["cycleSettings.close"].tap()
        XCTAssertFalse(app.staticTexts["cycleSettings.title"].exists)
        XCTAssertTrue(app.staticTexts["creatureDetailRecordEmpty.description"].waitForExistence(timeout: 3))
    }

    func testFeedingSaveFailureShowsFigmaToast() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-feeding-save-failure")
        app.launch()

        let toast = app.staticTexts["feeding.saveFailureToast"]
        XCTAssertTrue(toast.waitForExistence(timeout: 5))
        XCTAssertEqual(toast.label, "저장하지 못했어요 · 연결을 확인하고 다시 눌러 주세요")

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma E-8 feeding save failure"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }

    func testFeedingSaveFailureToastStaysAboveSave() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-feeding-save-failure")
        app.launch()

        let toast = app.staticTexts["feeding.saveFailureToast"]
        XCTAssertTrue(toast.waitForExistence(timeout: 5))
        let save = app.buttons["feeding.save"]
        XCTAssertTrue(save.isHittable)
        XCTAssertLessThanOrEqual(toast.frame.maxY, save.frame.minY)
    }

    func testFeedingRecordSheetMatchesFigmaSpacing() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-feeding-record")
        app.launch()

        let save = app.buttons["feeding.save"]
        XCTAssertTrue(save.waitForExistence(timeout: 5))
        XCTAssertEqual(save.frame.height, 48, accuracy: 1)
        let notEaten = app.buttons["feeding.notEaten"].frame
        XCTAssertEqual(notEaten.height, 59, accuracy: 1)
        XCTAssertEqual(notEaten.minY - app.staticTexts["기록 추가"].frame.minY, 260, accuracy: 3)
    }

    func testFeedingRecordWithoutFailureHidesToast() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-feeding-record")
        app.launch()

        XCTAssertTrue(app.buttons["feeding.save"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts["feeding.saveFailureToast"].exists)
    }

    func testFeedingSavedPreviewShowsSampleStateAndPrototypeDestinations() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-feeding-saved")
        app.launch()

        let title = app.staticTexts["home.moltSavePreview.toastTitle"]
        XCTAssertTrue(title.waitForExistence(timeout: 5))
        XCTAssertEqual(title.label, "급여 기록을 저장했어요")
        XCTAssertEqual(
            app.staticTexts["home.moltSavePreview.disclosure"].label,
            "실제 기록은 저장되지 않았어요"
        )
        XCTAssertTrue(app.otherElements["home.moltSavePreview.header"].exists)
        XCTAssertEqual(app.staticTexts["home.moltSavePreview.bubble"].label, "냠냠, 잘 먹었어요")

        let hero = app.descendants(matching: .any).matching(identifier: "home.moltSavePreview.hero").firstMatch.frame
        let weight = app.descendants(matching: .any).matching(identifier: "home.moltSavePreview.weight").firstMatch.frame
        XCTAssertEqual(hero.height, 232, accuracy: 1)
        XCTAssertEqual(weight.minY - hero.minY, 327, accuracy: 1)
        XCTAssertEqual(weight.height, 138.5, accuracy: 1)

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma 04-3 feeding saved preview iPhone 17e"
        screenshot.lifetime = .keepAlways
        add(screenshot)

        app.buttons["home.moltSavePreview.allRecords"].tap()
        XCTAssertTrue(app.staticTexts["recordList.title"].waitForExistence(timeout: 3))
        app.buttons["recordList.back"].tap()
        XCTAssertTrue(title.waitForExistence(timeout: 3))

        app.buttons["home.bottomNavigation.pets"].tap()
        XCTAssertTrue(app.staticTexts["creatureList.title"].waitForExistence(timeout: 3))

        app.terminate()
        app.launch()
        app.buttons["home.moltSavePreview.undo"].tap()
        XCTAssertTrue(app.scrollViews["home.scroll"].waitForExistence(timeout: 3))
    }

    func testFeedingRecordWeightTabShowsEntryPreview() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-feeding-record")
        app.launch()

        let feeding = app.buttons["feeding.type.feeding"]
        let weight = app.buttons["feeding.type.weight"]
        XCTAssertTrue(feeding.waitForExistence(timeout: 5))
        XCTAssertEqual(feeding.value as? String, "선택됨")

        weight.tap()
        XCTAssertEqual(weight.value as? String, "선택됨")
        XCTAssertTrue(app.otherElements["feeding.weight.display"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.buttons["feeding.weight.key.1"].exists)
        XCTAssertTrue(app.buttons["feeding.weight.date"].exists)
    }

    func testWeightRecordSupportsLocalKeypadDateAndPreviewSave() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-weight-record")
        app.launch()

        let weight = app.buttons["feeding.type.weight"]
        XCTAssertTrue(weight.waitForExistence(timeout: 5))
        XCTAssertEqual(weight.value as? String, "선택됨")

        let value = app.staticTexts["feeding.weight.value"]
        XCTAssertEqual(value.label, "53.4")
        let scrollView = app.scrollViews["feeding.scroll"]
        let valueTop = value.frame.minY
        scrollView.swipeUp()
        XCTAssertEqual(value.frame.minY, valueTop, accuracy: 1)

        app.buttons["feeding.weight.key.delete"].tap()
        app.buttons["feeding.weight.key.delete"].tap()
        XCTAssertEqual(value.label, "53")
        app.buttons["feeding.weight.key.decimal"].tap()
        app.buttons["feeding.weight.key.2"].tap()
        XCTAssertEqual(value.label, "53.2")
        XCTAssertTrue(app.staticTexts["feeding.weight.helper"].label.contains("+1.2g"))

        let date = app.buttons["feeding.weight.date"]
        XCTAssertTrue(date.label.contains("10월 20일 오전 9:12"))
        date.tap()
        XCTAssertTrue(app.datePickers["feeding.weight.datePicker"].waitForExistence(timeout: 3))
        app.buttons["feeding.weight.date.done"].tap()

        app.buttons["feeding.save"].tap()
        XCTAssertTrue(app.otherElements["home.moltSavePreview.header"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["home.moltSavePreview.disclosure"].exists)
        XCTAssertTrue(app.otherElements["home.moltSavePreview.records"].exists)
        app.buttons["home.moltSavePreview.undo"].tap()
        XCTAssertTrue(app.otherElements["feeding.weight.display"].waitForExistence(timeout: 3))
        XCTAssertEqual(value.label, "53.2")
    }

    func testFeedingRecordSheetCanBeDismissedByDraggingHandle() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-feeding-record")
        app.launch()

        let sheetTitle = app.staticTexts["기록 추가"]
        XCTAssertTrue(sheetTitle.waitForExistence(timeout: 5))

        let handle = app.descendants(matching: .any)
            .matching(identifier: "feeding.sheet.handle")
            .firstMatch
        XCTAssertTrue(handle.waitForExistence(timeout: 3))

        let start = handle.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        let end = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.7))
        start.press(forDuration: 0.1, thenDragTo: end)

        XCTAssertTrue(sheetTitle.waitForNonExistence(timeout: 3))
    }

    func testFeedingRecordSheetCanBeDismissedByCloseButton() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-feeding-record")
        app.launch()

        let sheetTitle = app.staticTexts["기록 추가"]
        XCTAssertTrue(sheetTitle.waitForExistence(timeout: 5))
        app.buttons["feeding.close"].tap()

        XCTAssertTrue(sheetTitle.waitForNonExistence(timeout: 3))
    }

    func testFeedingRecordMemoWrapsAcrossMultipleLines() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-feeding-record")
        app.launch()

        let scrollView = app.scrollViews["feeding.scroll"]
        XCTAssertTrue(scrollView.waitForExistence(timeout: 5))

        let memo = app.textFields["feeding.memo"]
        if !memo.isHittable {
            scrollView.swipeUp()
        }
        XCTAssertTrue(memo.waitForExistence(timeout: 3))
        let initialHeight = memo.frame.height
        let sheetHandle = app.descendants(matching: .any)
            .matching(identifier: "feeding.sheet.handle")
            .firstMatch
        let sheetTitle = app.staticTexts["기록 추가"]
        let closeButton = app.buttons["feeding.close"]
        let saveButton = app.buttons["feeding.save"]
        XCTAssertTrue(sheetHandle.exists)
        XCTAssertTrue(closeButton.exists)
        XCTAssertTrue(saveButton.exists)
        let initialHandleY = sheetHandle.frame.minY
        let initialTitleY = sheetTitle.frame.minY
        let initialCloseY = closeButton.frame.minY
        let initialSaveY = saveButton.frame.minY

        memo.tap()
        XCTAssertTrue(app.buttons["feeding.memo.done"].waitForExistence(timeout: 3))
        let keyboard = app.keyboards.firstMatch
        XCTAssertTrue(keyboard.waitForExistence(timeout: 5))
        XCTAssertEqual(sheetHandle.frame.minY, initialHandleY, accuracy: 1)
        XCTAssertEqual(sheetTitle.frame.minY, initialTitleY, accuracy: 1)
        XCTAssertEqual(closeButton.frame.minY, initialCloseY, accuracy: 1)
        XCTAssertEqual(saveButton.frame.minY, initialSaveY, accuracy: 1)

        let clearMemo = app.buttons["feeding.memo.clear"]
        XCTAssertTrue(clearMemo.waitForExistence(timeout: 3))
        let clearMemoIsHittable = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "hittable == true"),
            object: clearMemo
        )
        XCTAssertEqual(XCTWaiter.wait(for: [clearMemoIsHittable], timeout: 5), .completed)
        XCTAssertLessThan(clearMemo.frame.maxY, keyboard.frame.minY, "Memo clear control must sit above the keyboard")
        clearMemo.tap()
        XCTAssertEqual(memo.value as? String, memo.placeholderValue)

        let expectedMemo = String(repeating: "a", count: 120)
        memo.typeText(expectedMemo)

        let memoValueExpectation = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "value == %@", expectedMemo),
            object: memo
        )
        XCTAssertEqual(XCTWaiter.wait(for: [memoValueExpectation], timeout: 5), .completed)
        XCTAssertEqual(memo.value as? String, expectedMemo)
        XCTAssertGreaterThan(memo.frame.height, initialHeight + 20)
    }

    func testCreatureDetailFeedingPreviewShowsFigmaContentAndSupportsEditing() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-creature-detail-feeding")
        app.launch()

        let scrollView = app.scrollViews["creatureDetail.scroll"]
        XCTAssertTrue(scrollView.waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["욱이"].exists)
        XCTAssertTrue(app.staticTexts["creatureDetail.description"].exists)
        XCTAssertEqual(app.staticTexts["creatureDetail.description"].label, "레오파드 게코 · 탠저린 · 수컷 · 생후 1년 7개월")
        XCTAssertTrue(app.staticTexts["급여 기록"].exists)
        XCTAssertTrue(app.staticTexts["직전 기록으로 채웠어요"].exists)

        let feedingFormCard = app.descendants(matching: .any)
            .matching(identifier: "creatureDetail.feedingForm")
            .firstMatch
        XCTAssertTrue(feedingFormCard.waitForExistence(timeout: 3))
        XCTAssertEqual(feedingFormCard.frame.midX, app.frame.midX, accuracy: 1)
        XCTAssertEqual(feedingFormCard.frame.width, min(app.frame.width, 390) - 48, accuracy: 1)
        XCTAssertEqual(feedingFormCard.frame.height, 347, accuracy: 3)
        XCTAssertFalse(app.staticTexts["creatureDetail.refusal.helper"].exists)

        let feeding = app.buttons["creatureDetail.category.급여"]
        XCTAssertEqual(feeding.value as? String, "선택됨")

        let cricket = app.buttons["creatureDetail.food.귀뚜라미"]
        let mealworm = app.buttons["creatureDetail.food.밀웜"]
        XCTAssertTrue(cricket.waitForExistence(timeout: 3))
        XCTAssertEqual(cricket.value as? String, "선택됨")
        mealworm.tap()
        XCTAssertEqual(mealworm.value as? String, "선택됨")

        let quantity = app.staticTexts["creatureDetail.quantity.value"]
        XCTAssertEqual(quantity.label, "5")
        app.buttons["creatureDetail.quantity.decrease"].tap()
        XCTAssertEqual(quantity.label, "4")
        app.buttons["creatureDetail.quantity.increase"].tap()
        XCTAssertEqual(quantity.label, "5")

        let notEaten = app.buttons["creatureDetail.notEaten"]
        XCTAssertEqual(notEaten.value as? String, "끔")
        notEaten.tap()
        XCTAssertEqual(notEaten.value as? String, "켬")
        XCTAssertEqual(quantity.label, "0")
        XCTAssertFalse(app.buttons["creatureDetail.quantity.increase"].isEnabled)
        notEaten.tap()
        XCTAssertEqual(quantity.label, "5")

        let memo = app.textFields["creatureDetail.memo"]
        for _ in 0..<5 where !memo.isHittable {
            scrollView.swipeUp()
        }
        XCTAssertTrue(memo.waitForExistence(timeout: 3))
        let emptyMemo = XCTNSPredicateExpectation(predicate: NSPredicate(format: "value == %@", "메모 (선택)"), object: memo)
        XCTAssertEqual(XCTWaiter.wait(for: [emptyMemo], timeout: 10), .completed)
        memo.tap()
        XCTAssertTrue(app.keyboards.firstMatch.waitForExistence(timeout: 5))
        memo.typeText("memo")
        let clearMemo = app.buttons["creatureDetail.memo.clear"]
        XCTAssertTrue(clearMemo.waitForExistence(timeout: 5))
        clearMemo.tap()
        let memoClearedExpectation = XCTNSPredicateExpectation(
            predicate: NSPredicate(
                format: "value == %@ OR value == %@",
                "",
                "메모 (선택)"
            ),
            object: memo
        )
        XCTAssertEqual(XCTWaiter.wait(for: [memoClearedExpectation], timeout: 5), .completed)
        let memoValueAfterClear = memo.value as? String ?? ""
        XCTAssertTrue(memoValueAfterClear.isEmpty || memoValueAfterClear == "메모 (선택)")
        // 느린 기기에서는 지우기 직후의 탭이 무시될 수 있어, 커서가 들어갈 때까지 기다렸다가 입력한다.
        let hasFocus = NSPredicate(format: "hasKeyboardFocus == true")
        for _ in 0..<3 {
            let focus = XCTNSPredicateExpectation(predicate: hasFocus, object: memo)
            if XCTWaiter.wait(for: [focus], timeout: 3) == .completed { break }
            memo.tap()
        }
        memo.typeText("잘 먹었어요")
        XCTAssertEqual(memo.value as? String, "잘 먹었어요")
        app.buttons["creatureDetail.memo.done"].tap()

        let memoAttachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        memoAttachment.name = "05-a memo form on iPhone 17e"
        memoAttachment.lifetime = .keepAlways
        add(memoAttachment)

        let cancel = app.buttons["creatureDetail.cancel"]
        for _ in 0..<5 where !cancel.isHittable {
            scrollView.swipeUp()
        }
        XCTAssertTrue(cancel.isHittable)
        cancel.tap()
        XCTAssertEqual(quantity.label, "5")
        XCTAssertEqual(app.buttons["creatureDetail.food.귀뚜라미"].value as? String, "선택됨")
    }

    func testCreatureDetailMoltingCategoryShowsUnavailableAlert() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-creature-detail-feeding")
        app.launch()

        let molting = app.buttons["creatureDetail.category.탈피"]
        XCTAssertTrue(molting.waitForExistence(timeout: 5))
        molting.tap()

        let unavailableNotice = app.alerts["준비 중"]
        XCTAssertTrue(unavailableNotice.waitForExistence(timeout: 3))
        XCTAssertTrue(unavailableNotice.staticTexts["탈피 기록은 준비 중이에요."].exists)
    }

    func testCreatureDetailDateSaveAndLowerSections() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-creature-detail-feeding")
        app.launch()

        let scrollView = app.scrollViews["creatureDetail.scroll"]
        XCTAssertTrue(scrollView.waitForExistence(timeout: 5))

        let date = app.buttons["creatureDetail.date"]
        XCTAssertTrue(date.waitForExistence(timeout: 3))
        date.tap()
        XCTAssertTrue(app.staticTexts["날짜 선택"].waitForExistence(timeout: 3))
        let dateDone = app.buttons["creatureDetail.date.done"]
        XCTAssertTrue(dateDone.isHittable)
        dateDone.tap()

        let save = app.buttons["creatureDetail.save"]
        for _ in 0..<5 where !save.isHittable {
            scrollView.swipeUp()
        }
        XCTAssertTrue(save.isHittable)
        save.tap()
        let savePreview = app.alerts["저장 미리보기"]
        XCTAssertTrue(savePreview.waitForExistence(timeout: 3))
        savePreview.buttons["확인"].tap()

        let chart = app.otherElements["creatureDetail.weightChart"]
        for _ in 0..<6 where !chart.isHittable {
            scrollView.swipeUp()
        }
        XCTAssertTrue(chart.waitForExistence(timeout: 3))
        XCTAssertTrue(app.staticTexts["체중 변화"].exists)
        XCTAssertTrue(app.staticTexts["최근 기록"].exists)

        let firstRecord = app.buttons["creatureDetail.record.delete.weight-1020"]
        if !firstRecord.isHittable {
            scrollView.swipeUp()
        }
        XCTAssertTrue(firstRecord.waitForExistence(timeout: 3))
        firstRecord.tap()
        XCTAssertFalse(firstRecord.exists)

        let album = app.buttons["creatureDetail.management.0"]
        for _ in 0..<5 where !album.isHittable {
            scrollView.swipeUp()
        }
        XCTAssertTrue(album.waitForExistence(timeout: 3))

        let lowerContentAttachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        lowerContentAttachment.name = "05-a lower sections on iPhone 17e"
        lowerContentAttachment.lifetime = .keepAlways
        add(lowerContentAttachment)

        album.tap()
        XCTAssertTrue(app.alerts["준비 중"].waitForExistence(timeout: 3))
    }

    func testCleaningWasteRecordPreviewShowsFigmaControlsAndKeepsSaveDisconnected() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-cleaning-bowel-record")
        app.launch()

        XCTAssertTrue(app.staticTexts["cleaningWaste.title"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["cleaningWaste.subtitle"].label, "욱이 · 10월 20일")

        let partial = app.buttons["cleaningWaste.scope.partial"]
        let full = app.buttons["cleaningWaste.scope.full"]
        let normal = app.buttons["cleaningWaste.condition.normal"]
        let soft = app.buttons["cleaningWaste.condition.soft"]
        let none = app.buttons["cleaningWaste.condition.none"]
        XCTAssertEqual(partial.value as? String, "선택됨")
        XCTAssertEqual(full.value as? String, "선택 안 됨")
        XCTAssertEqual(normal.value as? String, "선택됨")
        XCTAssertEqual(soft.value as? String, "선택 안 됨")
        XCTAssertEqual(none.value as? String, "선택 안 됨")
        XCTAssertTrue(app.staticTexts["cleaningWaste.condition.helper"].exists)
        assertSheetReachesBottomEdge(saveButton: app.buttons["cleaningWaste.save"], in: app)

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma 05-e cleaning and bowel record iPhone 17e"
        screenshot.lifetime = .keepAlways
        add(screenshot)

        full.tap()
        soft.tap()
        XCTAssertEqual(full.value as? String, "선택됨")
        XCTAssertEqual(partial.value as? String, "선택 안 됨")
        XCTAssertEqual(soft.value as? String, "선택됨")
        XCTAssertEqual(normal.value as? String, "선택 안 됨")
        XCTAssertFalse(app.buttons["cleaningWaste.memo.done"].exists)

        let memo = app.textFields["cleaningWaste.memo"]
        XCTAssertTrue(memo.exists)
        XCTAssertEqual(app.staticTexts["cleaningWaste.memo.count"].label, "8/200")
        memo.tap()
        memo.typeText(String(repeating: "a", count: 210))
        let memoCount = app.staticTexts["cleaningWaste.memo.count"]
        let countReachedLimit = NSPredicate(format: "label == %@", "200/200")
        expectation(for: countReachedLimit, evaluatedWith: memoCount)
        waitForExpectations(timeout: 3)

        app.buttons["cleaningWaste.save"].tap()
        XCTAssertEqual((memo.value as? String ?? "").count, 200)
        let saveNotice = app.alerts["저장 미리보기"]
        XCTAssertTrue(saveNotice.waitForExistence(timeout: 3))
        XCTAssertTrue(saveNotice.staticTexts["저장 기능은 아직 연결되지 않았어요. 입력한 청소·배변 정보는 실제로 저장되지 않아요."].exists)
        saveNotice.buttons["확인"].tap()
    }

    func testCreatureDetailCleaningCategoryOpensTheRecordSheet() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-creature-detail-feeding")
        app.launch()

        let cleaningCategory = app.buttons["creatureDetail.category.청소"]
        XCTAssertTrue(cleaningCategory.waitForExistence(timeout: 5))
        cleaningCategory.tap()
        XCTAssertTrue(app.staticTexts["cleaningWaste.title"].waitForExistence(timeout: 3))
        app.buttons["cleaningWaste.close"].tap()
        XCTAssertFalse(app.staticTexts["cleaningWaste.title"].exists)
    }

    func testEnvironmentRecordSheetMatchesFigmaValuesAndDismissesWithoutSaving() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-environment-record")
        app.launch()

        let title = app.staticTexts["environmentRecord.title"]
        XCTAssertTrue(title.waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["environmentRecord.subtitle"].label, "레오파드 게코 적정 범위 기준")
        XCTAssertEqual(app.staticTexts["environmentRecord.hotZone.value"].label, "31.5")
        XCTAssertEqual(app.staticTexts["environmentRecord.coolZone.value"].label, "22.0")
        XCTAssertEqual(app.staticTexts["environmentRecord.humidity.value"].label, "38")
        XCTAssertEqual(app.staticTexts["environmentRecord.coolZone.status"].label, "적정 24–27°C")
        XCTAssertEqual(
            app.staticTexts["environmentRecord.guidance"].label,
            "쿨존이 낮아서 캐릭터가 웅크리고 있어요. 적당해지면 바스킹 바위로 올라가요."
        )
        assertSheetReachesBottomEdge(saveButton: app.buttons["environmentRecord.save"], in: app)

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma 05-f environment record iPhone 17e"
        screenshot.lifetime = .keepAlways
        add(screenshot)

        app.buttons["environmentRecord.close"].tap()
        let environmentCategory = app.buttons["creatureDetail.category.환경"]
        XCTAssertTrue(environmentCategory.waitForExistence(timeout: 3))
        XCTAssertFalse(title.exists)

        environmentCategory.tap()
        XCTAssertTrue(title.waitForExistence(timeout: 3))
        app.buttons["environmentRecord.save"].tap()
        XCTAssertTrue(environmentCategory.waitForExistence(timeout: 3))
        XCTAssertFalse(title.exists)
    }

    func testWeightDialShowsFigmaSample() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-weight-dial")
        app.launch()

        let dial = app.descendants(matching: .any)["weightDial.dial"]
        XCTAssertTrue(dial.waitForExistence(timeout: 5))
        XCTAssertEqual(dial.value as? String, "53.4g, 지난 측정보다 +1.4g")
        XCTAssertEqual(app.staticTexts["weightDial.previous"].label, "욱이 · 지난 측정 52.0g (10월 13일)")

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma 07-4 weight dial"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }

    func testWeightDialButtonsChangeByTenthGram() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-weight-dial")
        app.launch()

        let dial = app.descendants(matching: .any)["weightDial.dial"]
        XCTAssertTrue(dial.waitForExistence(timeout: 5))
        tapCenter(app.buttons["weightDial.increase"])
        XCTAssertEqual(dial.value as? String, "53.5g, 지난 측정보다 +1.5g")
        tapCenter(app.buttons["weightDial.decrease"])
        tapCenter(app.buttons["weightDial.decrease"])
        XCTAssertEqual(dial.value as? String, "53.3g, 지난 측정보다 +1.3g")
    }

    func testWeightDialDragSelectsWeight() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-weight-dial")
        app.launch()

        let dial = app.descendants(matching: .any)["weightDial.dial"]
        XCTAssertTrue(dial.waitForExistence(timeout: 5))
        // 다이얼 위쪽(0°)은 눈금의 한가운데인 52.5g이다.
        let knob = dial.coordinate(withNormalizedOffset: CGVector(dx: 0.76, dy: 0.31))
        let top = dial.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.17))
        knob.press(forDuration: 0.1, thenDragTo: top, withVelocity: .slow, thenHoldForDuration: 0.2)
        XCTAssertEqual(dial.value as? String, "52.5g, 지난 측정보다 +0.5g")
    }

    func testWeightDialSaveOpensCareDialSaved() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-weight-dial")
        app.launch()

        let dial = app.descendants(matching: .any)["weightDial.dial"]
        XCTAssertTrue(dial.waitForExistence(timeout: 5))
        tapCenter(app.buttons["weightDial.save"])
        XCTAssertTrue(app.staticTexts["careDialSaved.headline"].waitForExistence(timeout: 5))
    }

    func testWeightDialBackOpensCareDial() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-weight-dial")
        app.launch()

        let dial = app.descendants(matching: .any)["weightDial.dial"]
        XCTAssertTrue(dial.waitForExistence(timeout: 5))
        tapCenter(app.buttons["weightDial.back"])
        XCTAssertTrue(app.staticTexts["careDial.headline"].waitForExistence(timeout: 5))
    }

    func testCreatureDetailPreviewBackReturnsToHome() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-creature-detail-feeding")
        app.launch()

        let detailScroll = app.scrollViews["creatureDetail.scroll"]
        XCTAssertTrue(detailScroll.waitForExistence(timeout: 5))
        app.buttons["creatureDetail.back"].tap()

        XCTAssertTrue(app.staticTexts["home.header.title"].waitForExistence(timeout: 5))
        XCTAssertFalse(detailScroll.exists)
    }

    func testCreatureDetailRecordDeleteConfirmsBeforeRemoving() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-creature-detail-record-delete")
        app.launch()

        let scrollView = app.scrollViews["creatureDetailRecordDelete.scroll"]
        XCTAssertTrue(scrollView.waitForExistence(timeout: 5))
        let confirm = app.buttons["creatureDetailRecordDelete.record.confirmDelete.feeding-1016"]
        for _ in 0..<6 where !confirm.isHittable { scrollView.swipeUp() }
        confirm.tap()
        XCTAssertTrue(confirm.waitForNonExistence(timeout: 3))

        let weightDelete = app.buttons["creatureDetailRecordDelete.record.delete.weight-1020"]
        weightDelete.tap()
        let weightConfirm = app.buttons["creatureDetailRecordDelete.record.confirmDelete.weight-1020"]
        XCTAssertTrue(weightConfirm.waitForExistence(timeout: 3))
        weightConfirm.tap()
        XCTAssertTrue(weightConfirm.waitForNonExistence(timeout: 3))
        XCTAssertTrue(app.buttons["creatureDetailRecordDelete.record.delete.weight-1013"].exists)
    }

    func testCreatureDetailRecordEmptyPreviewShowsFigmaStateAndInteractions() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-creature-detail-record-empty")
        app.launch()

        let scrollView = app.scrollViews["creatureDetailRecordEmpty.scroll"]
        XCTAssertTrue(scrollView.waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["욱이"].exists)
        XCTAssertTrue(app.staticTexts["creatureDetailRecordEmpty.description"].exists)
        XCTAssertEqual(
            app.staticTexts["creatureDetailRecordEmpty.metric.feeding.value"].label,
            "기록 없음"
        )
        XCTAssertEqual(
            app.staticTexts["creatureDetailRecordEmpty.metric.molting.value"].label,
            "기록 없음"
        )
        XCTAssertEqual(
            app.staticTexts["creatureDetailRecordEmpty.metric.weight.value"].label,
            "기록 없음"
        )

        let feeding = app.buttons["creatureDetailRecordEmpty.category.급여"]
        XCTAssertEqual(feeding.value as? String, "선택 안 됨")
        feeding.tap()
        XCTAssertEqual(feeding.value as? String, "선택됨")

        let emptyRecordTitle = app.staticTexts["creatureDetailRecordEmpty.records.empty.title"]
        for _ in 0..<8 where !emptyRecordTitle.isHittable {
            scrollView.swipeUp()
        }
        XCTAssertTrue(emptyRecordTitle.waitForExistence(timeout: 3))
        XCTAssertEqual(emptyRecordTitle.label, "아직 기록이 없어요")
        XCTAssertTrue(app.staticTexts["creatureDetailRecordEmpty.records.empty.message"].exists)
        XCTAssertTrue(app.staticTexts["creatureDetailRecordEmpty.weightChart.empty"].exists)

        let showAll = app.buttons["creatureDetailRecordEmpty.records.all"]
        XCTAssertTrue(showAll.isHittable)
        showAll.tap()
        let noRecordsNotice = app.alerts["최근 기록"]
        XCTAssertTrue(noRecordsNotice.waitForExistence(timeout: 3))
        noRecordsNotice.buttons["확인"].tap()

        let album = app.buttons["creatureDetailRecordEmpty.management.0"]
        for _ in 0..<4 where !album.isHittable {
            scrollView.swipeUp()
        }
        XCTAssertTrue(album.waitForExistence(timeout: 3))

        let screenshot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        screenshot.name = "05-c empty record detail on iPhone 17e"
        screenshot.lifetime = .keepAlways
        add(screenshot)

        album.tap()
        XCTAssertTrue(app.alerts["준비 중"].waitForExistence(timeout: 3))
        app.alerts["준비 중"].buttons["확인"].tap()

        let back = app.buttons["creatureDetailRecordEmpty.back"]
        for _ in 0..<8 where !back.isHittable {
            scrollView.swipeDown()
        }
        back.tap()
        XCTAssertTrue(app.staticTexts["home.header.title"].waitForExistence(timeout: 5))
    }

    func testCreatureDetailSamplePreviewShowsFigmaMetricsChartAndRecentRecords() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-creature-detail-sample")
        app.launch()

        let scrollView = app.scrollViews["creatureDetailSample.scroll"]
        XCTAssertTrue(scrollView.waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["creatureDetailSample.name"].label, "욱이")
        XCTAssertEqual(
            app.staticTexts["creatureDetailSample.description"].label,
            "레오파드 게코 · 탠저린 · 수컷 · 생후 2년 3개월"
        )
        XCTAssertTrue(app.buttons["creatureDetailSample.summary.feeding"].label.contains("오늘"))
        XCTAssertTrue(app.buttons["creatureDetailSample.summary.molting"].label.contains("12일 전"))
        XCTAssertTrue(app.buttons["creatureDetailSample.summary.weight"].label.contains("53.4g"))
        XCTAssertTrue(app.staticTexts["체중 변화"].exists)

        let topScreenshot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        topScreenshot.name = "05 creature detail upper layout on iPhone 17e"
        topScreenshot.lifetime = .keepAlways
        add(topScreenshot)

        let firstRecord = app.buttons["creatureDetailSample.record.weight-1020"]
        for _ in 0..<8 where !firstRecord.isHittable {
            scrollView.swipeUp()
        }
        XCTAssertTrue(firstRecord.waitForExistence(timeout: 3))
        XCTAssertTrue(firstRecord.label.contains("53.4g"))
        XCTAssertTrue(app.buttons["creatureDetailSample.record.feeding-1016"].exists)
        XCTAssertTrue(app.buttons["creatureDetailSample.record.weight-1013"].exists)

        let management = app.buttons["creatureDetailSample.management.0"]
        for _ in 0..<8 where !management.isHittable {
            scrollView.swipeUp()
        }
        XCTAssertTrue(management.isHittable)

        let lowerScreenshot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        lowerScreenshot.name = "05 creature detail lower layout on iPhone 17e"
        lowerScreenshot.lifetime = .keepAlways
        add(lowerScreenshot)
    }

    func testCreatureDetailSamplePreviewRoutesToSheddingAndWeightScreens() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-creature-detail-sample")
        app.launch()

        let sheddingSummary = app.buttons["creatureDetailSample.summary.molting"]
        XCTAssertTrue(sheddingSummary.waitForExistence(timeout: 5))
        sheddingSummary.tap()
        XCTAssertTrue(app.staticTexts["sheddingHistory.title"].waitForExistence(timeout: 5))
        app.buttons["sheddingHistory.back"].tap()

        let weightSummary = app.buttons["creatureDetailSample.summary.weight"]
        XCTAssertTrue(weightSummary.waitForExistence(timeout: 5))
        weightSummary.tap()
        XCTAssertTrue(app.staticTexts["weightTrend.title"].waitForExistence(timeout: 5))
    }

    func testCreatureDetailSamplePreviewRoutesFeedingAndMoltingCategories() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-creature-detail-sample")
        app.launch()

        let feedingCategory = app.buttons["creatureDetailSample.category.급여"]
        XCTAssertTrue(feedingCategory.waitForExistence(timeout: 5))
        feedingCategory.tap()
        XCTAssertTrue(app.scrollViews["creatureDetail.scroll"].waitForExistence(timeout: 5))
        app.buttons["creatureDetail.back"].tap()

        let moltingCategory = app.buttons["creatureDetailSample.category.탈피"]
        XCTAssertTrue(moltingCategory.waitForExistence(timeout: 5))
        moltingCategory.tap()
        XCTAssertTrue(app.otherElements["feeding.sheet.handle"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["feeding.save"].exists)
    }

    func testCreatureDetailSamplePreviewUsesNoticeForUnmergedFeedingCycle() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-creature-detail-sample")
        app.launch()

        let nextFeeding = app.buttons["creatureDetailSample.summary.feeding"]
        XCTAssertTrue(nextFeeding.waitForExistence(timeout: 5))
        nextFeeding.tap()
        XCTAssertTrue(app.alerts["급여 주기 설정"].waitForExistence(timeout: 3))
        app.alerts["급여 주기 설정"].buttons["확인"].tap()

        let editButton = app.buttons["creatureDetailSample.edit"]
        XCTAssertTrue(editButton.waitForExistence(timeout: 3))
        editButton.tap()
        XCTAssertTrue(app.staticTexts["creatureEdit.title"].waitForExistence(timeout: 5))
    }

    func testCreatureDetailSamplePreviewRoutesRecordsAndShowsUnavailableNotice() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-creature-detail-sample")
        app.launch()

        let allRecords = app.buttons["creatureDetailSample.records.all"]
        for _ in 0..<8 where !allRecords.isHittable {
            app.scrollViews["creatureDetailSample.scroll"].swipeUp()
        }
        XCTAssertTrue(allRecords.waitForExistence(timeout: 3))
        allRecords.tap()
        XCTAssertTrue(app.staticTexts["recordList.title"].waitForExistence(timeout: 5))
        app.buttons["recordList.back"].tap()

        let cleaningCategory = app.buttons["creatureDetailSample.category.청소"]
        for _ in 0..<8 where !cleaningCategory.isHittable {
            app.scrollViews["creatureDetailSample.scroll"].swipeDown()
        }
        XCTAssertTrue(cleaningCategory.waitForExistence(timeout: 3))
        cleaningCategory.tap()
        XCTAssertTrue(app.alerts["준비 중"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.alerts["준비 중"].staticTexts["청소 기록은 준비 중이에요."].exists)
    }

    func testCreatureDetailHealthWarningPreviewShowsRecordBasedWarningAndActions() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-creature-detail-health-warning")
        app.launch()

        let scrollView = app.scrollViews["creatureDetailRecordDelete.scroll"]
        XCTAssertTrue(scrollView.waitForExistence(timeout: 5))

        let warningTitle = app.staticTexts["creatureDetailRecordDelete.healthWarning.title"]
        XCTAssertTrue(warningTitle.waitForExistence(timeout: 3))
        XCTAssertEqual(warningTitle.label, "거식 경고 · 3번 연속 안 먹었어요")
        XCTAssertEqual(
            app.staticTexts["creatureDetailRecordDelete.healthWarning.dates"].label,
            "10/12 · 10/16 · 10/20 안 먹음 기록"
        )
        let feedingMetric = app.staticTexts["creatureDetailRecordDelete.metric.다음 급여"]
        XCTAssertTrue(feedingMetric.label.contains("8일 지남"))
        let weightMetric = app.staticTexts["creatureDetailRecordDelete.metric.체중"]
        XCTAssertTrue(weightMetric.label.contains("52.1g"))

        let screenshot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        screenshot.name = "05-d health warning on iPhone 17e"
        screenshot.lifetime = .keepAlways
        add(screenshot)

        let dismissWarning = app.buttons["creatureDetailRecordDelete.healthWarning.dismiss"]
        let vetRecord = app.buttons["creatureDetailRecordDelete.healthWarning.vetRecord"]
        let guide = app.buttons["creatureDetailRecordDelete.healthWarning.guide"]
        for action in [dismissWarning, vetRecord, guide] {
            XCTAssertTrue(action.isHittable)
            XCTAssertGreaterThanOrEqual(action.frame.width, 44)
            XCTAssertGreaterThanOrEqual(action.frame.height, 44)
        }

        vetRecord.tap()
        let vetNotice = app.alerts["준비 중"]
        XCTAssertTrue(vetNotice.waitForExistence(timeout: 3))
        XCTAssertTrue(vetNotice.staticTexts["진료 기록은 준비 중이에요."].exists)
        vetNotice.buttons["확인"].tap()

        guide.tap()
        let guideNotice = app.alerts["준비 중"]
        XCTAssertTrue(guideNotice.waitForExistence(timeout: 3))
        XCTAssertTrue(guideNotice.staticTexts["사육 가이드는 준비 중이에요."].exists)
        guideNotice.buttons["확인"].tap()

        dismissWarning.tap()
        XCTAssertFalse(warningTitle.exists)
    }

    func testHealthCareTemperatureHumidityPreviewShowsSampleMetricsAndHistory() {
        let app = launchHealthCareTemperatureHumidityPreview()

        XCTAssertEqual(app.staticTexts["healthClimate.title"].label, "건강 관리")
        XCTAssertEqual(app.buttons["healthClimate.category.temperature"].value as? String, "선택됨")
        XCTAssertEqual(app.staticTexts["healthClimate.metric.hot"].label, "31.5°C")
        XCTAssertEqual(app.staticTexts["healthClimate.metric.cool"].label, "22.0°C")
        XCTAssertEqual(app.staticTexts["healthClimate.metric.humidity"].label, "38%")
        XCTAssertTrue(app.otherElements["healthClimate.chart"].exists)
        XCTAssertEqual(app.staticTexts["healthClimate.idealRange"].label, "초록 띠는 적정 범위(24–27°C)예요")
        XCTAssertTrue(app.otherElements["healthClimate.row.oct20"].label.contains("10월 20일"))
        XCTAssertTrue(app.otherElements["healthClimate.row.oct19"].label.contains("23.5°C"))
        XCTAssertTrue(app.otherElements["healthClimate.row.oct18"].label.contains("35%"))
        // Figma 11-4: 현재 환경 카드에서 기록 카드까지 354
        XCTAssertEqual(
            app.otherElements["healthClimate.history"].frame.minY - app.otherElements["healthClimate.current"].frame.minY,
            354, accuracy: 2
        )

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma 11-4 health care temperature humidity"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }

    func testHealthCareTemperatureHumidityActionsStayPreviewOnly() {
        let app = launchHealthCareTemperatureHumidityPreview()

        app.buttons["healthClimate.record"].tap()
        let recordNotice = app.alerts["예시 미리보기"]
        XCTAssertTrue(recordNotice.waitForExistence(timeout: 3))
        XCTAssertTrue(recordNotice.staticTexts["온습도와 기록은 Figma 예시예요. 실제 센서 측정, 저장, 다른 건강 관리 화면 연결은 아직 준비되지 않았어요."].exists)
        recordNotice.buttons["확인"].tap()

        app.buttons["healthClimate.category.warning"].tap()
        let categoryNotice = app.alerts["예시 미리보기"]
        XCTAssertTrue(categoryNotice.waitForExistence(timeout: 3))
        XCTAssertEqual(app.buttons["healthClimate.category.temperature"].value as? String, "선택됨")
        categoryNotice.buttons["확인"].tap()
    }

    private func launchHealthCareTemperatureHumidityPreview() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-health-care-temperature-humidity")
        app.launch()

        XCTAssertTrue(app.staticTexts["healthClimate.title"].waitForExistence(timeout: 3))
        return app
    }

    func testHealthManagementPreviewShowsWarningsAndStaticLeoAction() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-health-management")
        app.launch()

        XCTAssertTrue(app.staticTexts["healthOverview.title"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["healthOverview.warning.치토.title"].exists)
        XCTAssertTrue(app.staticTexts["healthOverview.warning.레오.title"].exists)
        XCTAssertTrue(app.staticTexts["healthOverview.past.title"].exists)
        // Figma 11: "준비 중" 배지는 탭 묶음의 위쪽에 놓이고 높이는 42다.
        let selectedTab = app.buttons["healthOverview.tab.경고"].frame
        XCTAssertLessThan(app.staticTexts["healthOverview.tab.vet.badge"].frame.midY, selectedTab.midY)
        XCTAssertEqual(
            app.staticTexts["healthOverview.past.title"].frame.minY - app.buttons["healthOverview.back"].frame.minY,
            335, accuracy: 4
        )
        XCTAssertFalse(app.buttons["healthOverview.leo.confirm"].exists)
        XCTAssertTrue(app.staticTexts["healthOverview.leo.confirm"].exists)

        app.buttons["healthOverview.tab.사진 체크"].tap()
        let notice = app.buttons["healthOverview.toast"]
        notice.tap()
        XCTAssertFalse(notice.exists)

        app.buttons["healthOverview.tab.온습도"].tap()
        XCTAssertTrue(notice.waitForExistence(timeout: 3))
        XCTAssertTrue(notice.waitForNonExistence(timeout: 5))

        app.buttons["healthOverview.chito.confirm"].tap()
        XCTAssertTrue(app.staticTexts["creatureDetailRecordDelete.healthWarning.title"].waitForExistence(timeout: 5))
    }

    func testHealthCareVisitListPreviewShowsSampleRecordsAndSelectedCategory() {
        let app = launchHealthCareVisitListPreview()

        XCTAssertEqual(app.staticTexts["healthCare.title"].label, "건강 관리")
        XCTAssertEqual(app.buttons["healthCare.category.vetVisit"].value as? String, "선택됨")
        XCTAssertEqual(app.staticTexts["healthCare.nextVisit.label"].label, "다음 방문")
        XCTAssertEqual(app.staticTexts["healthCare.nextVisit.title"].label, "11월 1일 (일) · 해든 특수동물병원")
        XCTAssertEqual(app.staticTexts["healthCare.nextVisit.detail"].label, "치토 · 하루 전에 알려드려요")
        XCTAssertEqual(app.staticTexts["healthCare.visit.parasite.title"].label, "10월 18일  치토 · 장내 기생충")
        XCTAssertEqual(app.staticTexts["healthCare.visit.parasite.detail"].label, "구충제 5일분 · 투약 일정 진행 중")
        XCTAssertEqual(app.staticTexts["healthCare.visit.checkup.title"].label, "7월 2일  욱이 · 정기 검진")
        XCTAssertEqual(app.staticTexts["healthCare.visit.checkup.detail"].label, "이상 없음")
        XCTAssertEqual(app.staticTexts["healthCare.visit.shed.title"].label, "4월 11일  레오 · 탈피 부전")
        XCTAssertEqual(app.staticTexts["healthCare.visit.shed.detail"].label, "발가락 허물 제거")
        // Figma 11-3: 방문 행 간격 66
        XCTAssertEqual(
            app.buttons["healthCare.visit.checkup"].frame.minY - app.buttons["healthCare.visit.parasite"].frame.minY,
            66, accuracy: 1
        )

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma 11-3 health care visit list"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }

    func testHealthPhotoCheckShowsFigmaSample() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-health-photo-check")
        app.launch()

        let camera = app.buttons["healthPhotoCheck.camera"]
        XCTAssertTrue(camera.waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["healthPhotoCheck.title"].label, "건강 관리")
        XCTAssertEqual(app.staticTexts["healthPhotoCheck.limit"].label, "AI 분석은 캐릭터 생성과 같은 하루 한도를 써요")

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma 11-0 health photo check"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }

    func testHealthPhotoCheckPhotoButtonsOpenResult() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-health-photo-check")
        app.launch()

        let camera = app.buttons["healthPhotoCheck.camera"]
        XCTAssertTrue(camera.waitForExistence(timeout: 5))
        for identifier in ["healthPhotoCheck.camera", "healthPhotoCheck.album"] {
            app.buttons[identifier].tap()
            XCTAssertTrue(app.buttons["photoHealth.back"].waitForExistence(timeout: 5))
            app.buttons["photoHealth.back"].tap()
            XCTAssertTrue(camera.waitForExistence(timeout: 5))
        }
    }

    func testHealthPhotoCheckClimateOpensTemperatureHumidity() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-health-photo-check")
        app.launch()

        let camera = app.buttons["healthPhotoCheck.camera"]
        XCTAssertTrue(camera.waitForExistence(timeout: 5))
        app.buttons["healthPhotoCheck.climate"].tap()
        XCTAssertTrue(app.buttons["healthClimate.back"].waitForExistence(timeout: 5))
        app.buttons["healthClimate.back"].tap()
        XCTAssertTrue(camera.waitForExistence(timeout: 5))
    }

    func testHealthPhotoCheckBackOpensHealthManagement() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-health-photo-check")
        app.launch()

        let camera = app.buttons["healthPhotoCheck.camera"]
        XCTAssertTrue(camera.waitForExistence(timeout: 5))
        app.buttons["healthPhotoCheck.back"].tap()
        XCTAssertTrue(app.staticTexts["healthOverview.title"].waitForExistence(timeout: 5))
    }

    func testHealthCareVisitListActionsShowPreviewOnlyNotices() {
        let app = launchHealthCareVisitListPreview()

        app.buttons["healthCare.add"].tap()
        let addNotice = app.alerts["미리보기"]
        XCTAssertTrue(addNotice.waitForExistence(timeout: 3))
        XCTAssertTrue(addNotice.staticTexts["이 화면은 예시예요. 진료 기록을 불러오거나 추가하는 기능은 아직 연결되지 않았어요."].exists)
        addNotice.buttons["확인"].tap()

        app.buttons["healthCare.category.warning"].tap()
        let categoryNotice = app.alerts["미리보기"]
        XCTAssertTrue(categoryNotice.waitForExistence(timeout: 3))
        XCTAssertEqual(app.buttons["healthCare.category.vetVisit"].value as? String, "선택됨")
        categoryNotice.buttons["확인"].tap()

        app.buttons["healthCare.visit.parasite"].tap()
        let visitNotice = app.alerts["미리보기"]
        XCTAssertTrue(visitNotice.waitForExistence(timeout: 3))
        XCTAssertTrue(visitNotice.staticTexts["이 화면은 예시예요. 진료 기록을 불러오거나 추가하는 기능은 아직 연결되지 않았어요."].exists)
    }

    private func launchHealthCareVisitListPreview() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-health-care-visit-list")
        app.launch()

        let disclosure = app.alerts["예시 미리보기"]
        XCTAssertTrue(disclosure.waitForExistence(timeout: 5))
        XCTAssertTrue(disclosure.staticTexts["방문 날짜, 병원, 기록은 Figma 예시예요. 실제 진료 이력이나 진단이 아니며, 방문 일정과 알림은 연결되지 않았어요."].exists)
        disclosure.buttons["계속 보기"].tap()
        XCTAssertTrue(app.staticTexts["healthCare.title"].waitForExistence(timeout: 3))
        return app
    }

    func testVetVisitRecordPreviewShowsSampleFieldsAndLocalToggle() {
        let app = launchVetVisitRecordPreview()

        XCTAssertEqual(app.staticTexts["vetVisit.title"].label, "진료 기록")
        XCTAssertEqual(app.textFields["vetVisit.hospital"].value as? String, "해든 특수동물병원")
        XCTAssertEqual(app.textFields["vetVisit.visitDate"].value as? String, "2026.10.18")
        XCTAssertEqual(app.textFields["vetVisit.symptom"].value as? String, "체중 감소, 활동량 저하")
        XCTAssertEqual(app.textFields["vetVisit.diagnosis"].value as? String, "경미한 장내 기생충")
        XCTAssertEqual(app.textFields["vetVisit.prescription"].value as? String, "구충제 5일분")
        XCTAssertEqual(app.textFields["vetVisit.nextVisitDate"].value as? String, "2026.11.01")
        XCTAssertEqual(app.staticTexts["vetVisit.reminderSample"].label, "다음 방문일 하루 전에 알려드려요")
        // Figma 11-2: 입력 칸 사이 간격
        XCTAssertEqual(
            app.textFields["vetVisit.diagnosis"].frame.midY - app.textFields["vetVisit.symptom"].frame.midY,
            87, accuracy: 1
        )
        XCTAssertEqual(app.switches["vetVisit.medicationSchedule"].value as? String, "1")
        XCTAssertTrue(app.buttons["vetVisit.save"].isHittable)

        app.switches["vetVisit.medicationSchedule"].tap()
        XCTAssertEqual(app.switches["vetVisit.medicationSchedule"].value as? String, "0")
    }

    func testVetVisitRecordRequiresAValidVisitDate() {
        let app = launchVetVisitRecordPreview(emptyDate: true)
        app.buttons["vetVisit.save"].tap()
        XCTAssertTrue(app.staticTexts["vetVisit.visitDate.error"].waitForExistence(timeout: 2))
        XCTAssertFalse(app.alerts["예시 미리보기"].exists)
    }

    func testVetVisitRecordSaveOnlyShowsNotConnectedNotice() {
        let app = launchVetVisitRecordPreview()
        app.buttons["vetVisit.save"].tap()

        let notice = app.alerts["예시 미리보기"]
        XCTAssertTrue(notice.waitForExistence(timeout: 2))
        XCTAssertTrue(notice.staticTexts["입력 내용은 예시이며 실제 진료 기록으로 저장되지 않아요. API 연결 후 사용할 수 있어요."].exists)
    }

    func testPetPlayPreviewShowsFigmaSampleAndLocalTapUpdatesFood() {
        let app = launchPetPlayPreview()

        XCTAssertEqual(app.staticTexts["petPlay.instruction"].label, "바닥을 누르면 먹이가 떨어져요")
        XCTAssertEqual(app.staticTexts["petPlay.foodCount"].label, "3마리 먹었어요")
        XCTAssertTrue(app.images["petPlay.placeholder"].exists)
        XCTAssertTrue(app.staticTexts["petPlay.disclaimer"].exists)
        XCTAssertTrue(app.buttons["petPlay.record"].exists)
        // Figma 12-2: 사진 자리는 화면 가운데, 말풍선은 그 27pt 위
        XCTAssertEqual(app.images["petPlay.placeholder"].frame.midY, app.frame.midY, accuracy: 2)
        XCTAssertEqual(
            app.images["petPlay.placeholder"].frame.midY - app.staticTexts["petPlay.speechBubble"].frame.midY,
            27, accuracy: 2
        )

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma 12-2 pet play iPhone 17e"
        screenshot.lifetime = .keepAlways
        add(screenshot)

        let playfield = app.buttons["petPlay.playfield"]
        XCTAssertTrue(playfield.exists)
        playfield.coordinate(withNormalizedOffset: CGVector(dx: 0.62, dy: 0.76)).tap()
        XCTAssertEqual(app.staticTexts["petPlay.foodCount"].label, "4마리 먹었어요")
    }

    func testPetPlayRecordButtonShowsDisconnectedGuidance() {
        let app = launchPetPlayPreview()
        app.buttons["petPlay.record"].tap()

        XCTAssertTrue(app.staticTexts["petPlay.recordNotice"].waitForExistence(timeout: 2))
        XCTAssertFalse(app.alerts.firstMatch.exists)
    }

    func testPetPlayBackReturnsToPreviewDisclosureAndCanReopen() {
        let app = launchPetPlayPreview()
        app.buttons["petPlay.back"].tap()

        XCTAssertTrue(app.staticTexts["petPlay.preview.disclosure"].waitForExistence(timeout: 3))
        app.buttons["petPlay.preview.reopen"].tap()
        XCTAssertTrue(app.staticTexts["petPlay.instruction"].waitForExistence(timeout: 3))
    }

    func testCohabitationPreviewShowsFigmaFrameAndLocalSelection() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-cohabitation")
        app.launch()

        XCTAssertEqual(app.staticTexts["cohabitation.title"].waitForExistence(timeout: 5), true)
        XCTAssertEqual(app.staticTexts["cohabitation.title"].label, "합사 보기")
        XCTAssertTrue(app.otherElements["cohabitation.habitat"].exists)
        XCTAssertTrue(app.images["cohabitation.habitat.placeholder"].exists)
        XCTAssertTrue(app.staticTexts["cohabitation.limit"].exists)
        XCTAssertEqual(app.staticTexts["cohabitation.limit"].label, "최대 4마리까지 함께 볼 수 있어요")
        // Figma 12-3: 사육장 342×300.
        let habitat = app.otherElements["cohabitation.habitat"].frame
        XCTAssertEqual(habitat.width, 342, accuracy: 1)
        XCTAssertEqual(habitat.height, 300, accuracy: 1)
        XCTAssertEqual(
            app.staticTexts["cohabitation.disclaimer"].label,
            "실제 합사를 권하는 것은 아니에요 · 화면에서만 함께 보여요"
        )

        for name in ["욱이", "레오", "하루", "치토"] {
            XCTAssertTrue(app.buttons["cohabitation.creature.\(name)"].exists)
        }

        let wook = app.buttons["cohabitation.creature.욱이"]
        let leo = app.buttons["cohabitation.creature.레오"]
        let haru = app.buttons["cohabitation.creature.하루"]
        let chito = app.buttons["cohabitation.creature.치토"]
        XCTAssertEqual(wook.value as? String, "선택됨")
        XCTAssertEqual(leo.value as? String, "선택됨")
        XCTAssertEqual(haru.value as? String, "선택됨")
        XCTAssertEqual(chito.value as? String, "선택 안 됨")

        chito.tap()
        XCTAssertEqual(chito.value as? String, "선택됨")
        haru.tap()
        XCTAssertEqual(haru.value as? String, "선택 안 됨")

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma 12-3 cohabitation iPhone 17e"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }

    func testCohabitationBackReturnsToPreviewDisclosureAndCanReopen() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-cohabitation")
        app.launch()

        let back = app.buttons["cohabitation.back"]
        XCTAssertTrue(back.waitForExistence(timeout: 5))
        back.tap()
        XCTAssertTrue(app.staticTexts["cohabitation.preview.disclosure"].waitForExistence(timeout: 3))
        app.buttons["cohabitation.preview.reopen"].tap()
        XCTAssertTrue(app.staticTexts["cohabitation.title"].waitForExistence(timeout: 3))
    }

    func testHabitatItemPurchaseShowsFigmaSampleAndConfirmationAmounts() {
        let app = launchHabitatItemPurchasePreview()

        XCTAssertEqual(app.staticTexts["habitatItemPurchase.title"].label, "사육장 꾸미기")
        XCTAssertTrue(app.otherElements["habitatItemPurchase.canvas"].exists)
        XCTAssertTrue(app.staticTexts["habitatItemPurchase.points"].exists)
        XCTAssertEqual(app.staticTexts["habitatItemPurchase.sheet.title"].label, "코르크 은신처")
        XCTAssertEqual(app.staticTexts["habitatItemPurchase.price"].label, "300P")
        XCTAssertEqual(app.staticTexts["habitatItemPurchase.ownedPoints"].label, "1,240P")
        XCTAssertEqual(app.staticTexts["habitatItemPurchase.remainingPoints"].label, "940P")
        XCTAssertTrue(app.buttons["habitatItemPurchase.cancel"].exists)
        XCTAssertTrue(app.buttons["habitatItemPurchase.buy"].exists)
        let sheet = app.otherElements["habitatItemPurchase.sheet"]
        XCTAssertEqual(sheet.frame.maxY, app.frame.maxY, accuracy: 1)
        XCTAssertEqual(sheet.frame.height, 469, accuracy: 3)

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma 12-4 item purchase iPhone 17e"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }

    func testHabitatItemPurchaseCancelReturnsToStoreWithoutChangingPoints() {
        let app = launchHabitatItemPurchasePreview()
        app.buttons["habitatItemPurchase.cancel"].tap()

        XCTAssertTrue(app.staticTexts["habitatItemPurchase.title"].waitForExistence(timeout: 3))
        XCTAssertFalse(app.staticTexts["habitatItemPurchase.sheet.title"].exists)
        XCTAssertEqual(app.staticTexts["habitatItemPurchase.points"].label, "1,240P")
        XCTAssertTrue(app.buttons["habitatItemPurchase.item.cork"].exists)
    }

    func testHabitatItemPurchaseBuyIsPreviewOnlyAndReturnsToStore() {
        let app = launchHabitatItemPurchasePreview()
        app.buttons["habitatItemPurchase.buy"].tap()

        XCTAssertTrue(app.staticTexts["habitatItemPurchase.title"].waitForExistence(timeout: 3))
        XCTAssertFalse(app.staticTexts["habitatItemPurchase.sheet.title"].exists)
        XCTAssertEqual(app.staticTexts["habitatItemPurchase.points"].label, "1,240P")
        XCTAssertTrue(app.buttons["habitatItemPurchase.item.cork"].exists)
    }

    func testHabitatItemPurchaseCloseThenCorkReopensSheet() {
        let app = launchHabitatItemPurchasePreview()
        app.buttons["habitatItemPurchase.close"].tap()
        XCTAssertTrue(app.staticTexts["habitatItemPurchase.sheet.title"].waitForNonExistence(timeout: 3))

        app.buttons["habitatItemPurchase.item.cork"].tap()
        XCTAssertTrue(app.staticTexts["habitatItemPurchase.sheet.title"].waitForExistence(timeout: 3))
    }

    func testHabitatItemPurchaseBackReturnsToPreviewDisclosureAndCanReopen() {
        let app = launchHabitatItemPurchasePreview()
        app.buttons["habitatItemPurchase.back"].tap()

        XCTAssertTrue(app.staticTexts["habitatItemPurchase.disclosure"].waitForExistence(timeout: 3))
        app.buttons["habitatItemPurchase.reopen"].tap()
        XCTAssertTrue(app.staticTexts["habitatItemPurchase.sheet.title"].waitForExistence(timeout: 3))
    }

    func testGrowthAlbumPreviewShowsFigmaSamplesAndLayout() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-growth-album")
        app.launch()
        XCTAssertTrue(app.staticTexts["growthAlbum.title"].waitForExistence(timeout: 5))

        XCTAssertEqual(app.staticTexts["growthAlbum.title"].label, "성장 앨범")
        XCTAssertTrue(app.buttons["growthAlbum.back"].exists)
        XCTAssertTrue(app.buttons["growthAlbum.addPhoto"].exists)
        XCTAssertEqual(app.staticTexts["growthAlbum.entry.0.date"].label, "2026.10.20")
        XCTAssertEqual(app.staticTexts["growthAlbum.entry.0.weight"].label, "53.4g")
        XCTAssertEqual(app.staticTexts["growthAlbum.entry.0.stage"].label, "성체")
        XCTAssertEqual(app.staticTexts["growthAlbum.entry.1.date"].label, "2026.06.02")
        XCTAssertEqual(app.staticTexts["growthAlbum.entry.1.weight"].label, "46.0g")
        XCTAssertEqual(app.staticTexts["growthAlbum.entry.1.stage"].label, "준성체")
        XCTAssertEqual(app.staticTexts["growthAlbum.entry.2.date"].label, "2025.01.15")
        XCTAssertEqual(app.staticTexts["growthAlbum.entry.2.weight"].label, "22.8g")
        XCTAssertEqual(app.staticTexts["growthAlbum.entry.2.stage"].label, "준성체")
        XCTAssertEqual(app.staticTexts["growthAlbum.entry.3.date"].label, "2024.08.01")
        XCTAssertEqual(app.staticTexts["growthAlbum.entry.3.weight"].label, "4.1g")
        XCTAssertEqual(app.staticTexts["growthAlbum.entry.3.stage"].label, "해칭")
        XCTAssertTrue(app.staticTexts["growthAlbum.graphHint"].exists)
        // Figma 13: 카드 높이 114, 카드 사이 18.
        XCTAssertEqual(
            app.staticTexts["growthAlbum.entry.1.date"].frame.minY - app.staticTexts["growthAlbum.entry.0.date"].frame.minY,
            132, accuracy: 1
        )

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma 13 growth album iPhone 17e"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }

    func testScheduleInventoryPreviewShowsFigmaExamples() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-schedule-inventory")
        app.launch()

        XCTAssertTrue(app.staticTexts["scheduleInventory.title"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["scheduleInventory.schedules.calciumDusting.title"].exists)
        XCTAssertEqual(app.staticTexts["scheduleInventory.schedules.calciumDusting.detail"].label, "욱이 · 하루 · 매주 월·목")
        XCTAssertEqual(app.staticTexts["scheduleInventory.schedules.uvbLamp.status"].label, "D-42")
        XCTAssertTrue(app.staticTexts["scheduleInventory.inventory.crickets.title"].exists)
        XCTAssertEqual(app.staticTexts["scheduleInventory.inventory.mealworms.status"].label, "140마리")
        // Figma 14: 행 간격은 64다.
        XCTAssertEqual(
            app.staticTexts["scheduleInventory.schedules.multivitamin.title"].frame.minY
                - app.staticTexts["scheduleInventory.schedules.calciumDusting.title"].frame.minY,
            64, accuracy: 1
        )
    }

    func testScheduleInventoryTabsChangeLocalSelectionAndKeepBothLists() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-schedule-inventory")
        app.launch()
        XCTAssertTrue(app.staticTexts["scheduleInventory.title"].waitForExistence(timeout: 5))

        let inventoryTab = app.buttons["scheduleInventory.tab.inventory"]
        inventoryTab.tap()

        XCTAssertEqual(inventoryTab.value as? String, "선택됨")
        XCTAssertEqual(app.buttons["scheduleInventory.tab.recurring"].value as? String, "선택 안 됨")
        XCTAssertTrue(app.staticTexts["scheduleInventory.schedules.calciumDusting.title"].exists)
        XCTAssertTrue(app.staticTexts["scheduleInventory.inventory.crickets.title"].exists)
    }

    func testScheduleInventoryAddShowsScheduleFormAndSavesPreview() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-schedule-inventory")
        app.launch()
        XCTAssertTrue(app.staticTexts["scheduleInventory.title"].waitForExistence(timeout: 5))

        app.buttons["scheduleInventory.add"].tap()
        XCTAssertTrue(app.staticTexts["반복 일정 추가"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.textFields["scheduleAdd.name"].value as? String, "칼슘 더스팅")
        XCTAssertTrue(app.buttons["scheduleAdd.recurrence.요일 지정"].exists)
        XCTAssertTrue(app.buttons["scheduleAdd.weekday.0"].exists)
        XCTAssertTrue(app.buttons["scheduleAdd.pet.욱이"].exists)
        XCTAssertTrue(app.buttons["scheduleAdd.notificationTime"].label.contains("오후 8:00"))
        XCTAssertTrue(app.buttons["scheduleAdd.endDate"].label.contains("없음"))

        XCTAssertTrue(app.buttons["scheduleAdd.recurrence.요일 지정"].isSelected)
        XCTAssertTrue(app.buttons["scheduleAdd.weekday.3"].isSelected)
        XCTAssertFalse(app.buttons["scheduleAdd.weekday.1"].isSelected)
        XCTAssertFalse(app.buttons["scheduleAdd.pet.레오"].isSelected)
        assertFigmaBottomButton(app.buttons["scheduleAdd.save"], in: app)

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma 14-1"
        screenshot.lifetime = .keepAlways
        add(screenshot)

        app.buttons["scheduleAdd.recurrence.n일마다"].tap()
        XCTAssertTrue(app.staticTexts["4일마다"].exists)
        app.buttons["scheduleAdd.save"].tap()
        XCTAssertTrue(app.staticTexts["scheduleInventory.title"].waitForExistence(timeout: 5))
    }

    func testScheduleInventoryPreviewBackShowsDisclosureAndCanReopen() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-schedule-inventory")
        app.launch()
        XCTAssertTrue(app.staticTexts["scheduleInventory.title"].waitForExistence(timeout: 5))

        app.buttons["scheduleInventory.back"].tap()
        XCTAssertTrue(app.staticTexts["scheduleInventory.preview.disclosure"].waitForExistence(timeout: 3))
        app.buttons["scheduleInventory.preview.reopen"].tap()
        XCTAssertTrue(app.staticTexts["scheduleInventory.title"].waitForExistence(timeout: 3))
    }

    func testCareGuidePreviewShowsFigmaContentAndBackNavigation() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-care-guide")
        app.launch()

        XCTAssertTrue(app.staticTexts["careGuide.title"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["careGuide.profile.name"].label, "레오파드 게코")
        XCTAssertEqual(app.staticTexts["careGuide.profile.metadata"].label, "관리자 작성 · 2026.10.02 수정")
        XCTAssertEqual(
            app.staticTexts["careGuide.section.습성.detail"].label,
            "야행성이며 온순해요. 꼬리에 영양을 저장해서 꼬리가 통통하면 건강한 편이에요."
        )
        XCTAssertEqual(
            app.staticTexts["careGuide.section.먹이.detail"].label,
            "성체는 4일마다 귀뚜라미·밀웜 4~6마리. 칼슘 더스팅을 함께 해 주세요."
        )
        XCTAssertEqual(
            app.staticTexts["careGuide.section.환경.detail"].label,
            "핫존 30–32°C, 쿨존 24–27°C, 습도 30–40%. 탈피 때는 습식 은신처를 넣어 주세요."
        )
        let healthDetail = app.staticTexts["careGuide.section.건강.detail"]
        XCTAssertEqual(healthDetail.label, "거식이 길어지거나 꼬리가 가늘어지면 특수동물 병원 진료를 권해요.")
        XCTAssertTrue(healthDetail.isHittable, "The fourth guide card should remain visible on iPhone 17e.")

        let habit = app.descendants(matching: .any).matching(identifier: "careGuide.section.습성").firstMatch.frame
        let food = app.descendants(matching: .any).matching(identifier: "careGuide.section.먹이").firstMatch.frame
        XCTAssertEqual(habit.height, 101, accuracy: 1)
        XCTAssertEqual(food.minY - habit.minY, 119, accuracy: 1)

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma 15 care guide iPhone 17e"
        screenshot.lifetime = .keepAlways
        add(screenshot)

        app.buttons["careGuide.back"].tap()
        XCTAssertTrue(app.staticTexts["careGuide.preview.disclosure"].waitForExistence(timeout: 3))
        app.buttons["careGuide.preview.reopen"].tap()
        XCTAssertTrue(app.staticTexts["careGuide.title"].waitForExistence(timeout: 3))
    }

    func testBreedingRecordPreviewShowsFigmaSampleAndRegistrationNotice() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-breeding-record")
        app.launch()

        XCTAssertTrue(app.staticTexts["breedingRecord.title"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["breedingRecord.participant.female.role"].label, "암컷")
        XCTAssertEqual(app.staticTexts["breedingRecord.participant.female.name"].label, "욱이 (내 개체)")
        XCTAssertEqual(app.staticTexts["breedingRecord.participant.male.role"].label, "수컷")
        XCTAssertEqual(app.staticTexts["breedingRecord.participant.male.name"].label, "썬 (외부 개체)")
        XCTAssertEqual(app.staticTexts["breedingRecord.row.matingDate.value"].label, "2026.08.10")
        XCTAssertEqual(app.staticTexts["breedingRecord.row.layingDate.value"].label, "2026.09.04 · 2개")
        XCTAssertEqual(app.staticTexts["breedingRecord.row.incubationTemperature.value"].label, "29.5°C")
        XCTAssertEqual(app.staticTexts["breedingRecord.row.expectedHatchDate.value"].label, "2026.10.30")
        XCTAssertEqual(app.staticTexts["breedingRecord.countdown"].label, "해칭까지 D-10")
        XCTAssertTrue(app.staticTexts["breedingRecord.hatchHelper"].exists)
        XCTAssertTrue(app.buttons["breedingRecord.registerBaby"].isHittable)
        assertFigmaBottomButton(app.buttons["breedingRecord.registerBaby"], in: app)

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma 16 breeding record iPhone 17e"
        screenshot.lifetime = .keepAlways
        add(screenshot)

        app.buttons["breedingRecord.registerBaby"].tap()
        let notice = app.alerts["등록 안내"]
        XCTAssertTrue(notice.waitForExistence(timeout: 3))
        XCTAssertTrue(notice.staticTexts["아기 개체 등록은 아직 연결되지 않았어요."].exists)
        notice.buttons["확인"].tap()

        app.buttons["breedingRecord.back"].tap()
        XCTAssertTrue(app.staticTexts["breedingRecord.preview.disclosure"].waitForExistence(timeout: 3))
        app.buttons["breedingRecord.preview.reopen"].tap()
        XCTAssertTrue(app.staticTexts["breedingRecord.title"].waitForExistence(timeout: 3))
    }

    func testGrowthAlbumStageFiltersOnlyChangeLocalSelection() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-growth-album")
        app.launch()
        XCTAssertTrue(app.staticTexts["growthAlbum.title"].waitForExistence(timeout: 5))
        let adult = app.buttons["growthAlbum.filter.성체"]
        let juvenile = app.buttons["growthAlbum.filter.준성체"]

        XCTAssertEqual(adult.value as? String, "선택됨")
        XCTAssertEqual(juvenile.value as? String, "선택 안 됨")
        juvenile.tap()

        XCTAssertEqual(juvenile.value as? String, "선택됨")
        XCTAssertEqual(adult.value as? String, "선택 안 됨")
        XCTAssertTrue(app.staticTexts["growthAlbum.entry.0.date"].exists)
        XCTAssertTrue(app.staticTexts["growthAlbum.entry.3.date"].exists)
    }

    func testGrowthAlbumPhotoAddShowsDisconnectedNotice() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-growth-album")
        app.launch()
        XCTAssertTrue(app.staticTexts["growthAlbum.title"].waitForExistence(timeout: 5))
        app.buttons["growthAlbum.addPhoto"].tap()

        let notice = app.alerts["사진 추가"]
        XCTAssertTrue(notice.waitForExistence(timeout: 3))
        XCTAssertTrue(notice.staticTexts["사진 추가 기능은 아직 연결되지 않았어요."].exists)
    }

    func testGrowthAlbumBackReturnsToPreviewDisclosureAndCanReopen() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-growth-album")
        app.launch()
        XCTAssertTrue(app.staticTexts["growthAlbum.title"].waitForExistence(timeout: 5))
        app.buttons["growthAlbum.back"].tap()

        XCTAssertTrue(app.staticTexts["growthAlbum.preview.disclosure"].waitForExistence(timeout: 3))
        app.buttons["growthAlbum.preview.reopen"].tap()
        XCTAssertTrue(app.staticTexts["growthAlbum.title"].waitForExistence(timeout: 3))
    }

    private func launchHabitatItemPurchasePreview() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-habitat-item-purchase")
        app.launch()
        XCTAssertTrue(app.staticTexts["habitatItemPurchase.sheet.title"].waitForExistence(timeout: 5))
        return app
    }

    private func launchPetPlayPreview() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-pet-play")
        app.launch()
        XCTAssertTrue(app.staticTexts["petPlay.instruction"].waitForExistence(timeout: 5))
        return app
    }

    private func launchVetVisitRecordPreview(emptyDate: Bool = false) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-vet-visit-record")
        if emptyDate {
            app.launchArguments.append("--preview-vet-visit-record-empty-date")
        }
        app.launch()

        let disclosure = app.alerts["예시 미리보기"]
        XCTAssertTrue(disclosure.waitForExistence(timeout: 5))
        XCTAssertTrue(disclosure.staticTexts["병원명, 방문일, 증상, 진단, 처방과 투약 일정은 Figma 예시예요. 실제 진료 기록이나 의료 판단이 아니며, 저장과 알림은 연결되지 않았어요."].exists)
        disclosure.buttons["계속 보기"].tap()
        XCTAssertTrue(app.staticTexts["vetVisit.title"].waitForExistence(timeout: 3))
        return app
    }

    func testHabitatDecoratePreviewShowsFigmaContentAndRoutesWithoutSaving() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-habitat-decorate")
        app.launch()

        XCTAssertTrue(app.staticTexts["habitatDecorate.title"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.otherElements["habitatDecorate.canvas"].exists)
        XCTAssertEqual(app.staticTexts["habitatDecorate.points"].label, "1,240P")
        XCTAssertTrue(app.staticTexts["habitatDecorate.decorationCount"].exists)
        XCTAssertTrue(app.buttons["habitatDecorate.environment.사막 · 평소"].exists)
        XCTAssertTrue(app.buttons["habitatDecorate.category.은신처"].exists)
        XCTAssertTrue(app.buttons["habitatDecorate.item.cork"].exists)
        let setDefault = app.buttons["habitatDecorate.setDefault"]
        XCTAssertEqual(setDefault.frame.midX, app.frame.midX, accuracy: 1)
        XCTAssertEqual(app.otherElements["habitatDecorate.canvas"].frame.minX, setDefault.frame.minX, accuracy: 1)

        let rainforest = app.buttons["habitatDecorate.environment.열대우림"]
        XCTAssertTrue(app.buttons["habitatDecorate.environment.사막 · 평소"].isSelected)
        rainforest.tap()
        XCTAssertTrue(rainforest.isSelected)

        let plants = app.buttons["habitatDecorate.category.식물"]
        XCTAssertTrue(app.buttons["habitatDecorate.category.은신처"].isSelected)
        plants.tap()
        XCTAssertTrue(plants.isSelected)

        app.buttons["habitatDecorate.item.cork"].tap()
        XCTAssertTrue(app.staticTexts["habitatItemPurchase.sheet.title"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.staticTexts["1,240P"].exists)

        app.buttons["habitatItemPurchase.back"].tap()
        XCTAssertTrue(app.staticTexts["habitatDecorate.title"].waitForExistence(timeout: 3))
        app.buttons["habitatDecorate.setDefault"].tap()
        XCTAssertTrue(app.buttons["creatureDetailRecordEmpty.back"].waitForExistence(timeout: 3))
    }
    func testCharacterCreationResultCloseReturnsToRegistration() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-character-result")
        app.launch()

        XCTAssertTrue(app.staticTexts["캐릭터 만들기"].waitForExistence(timeout: 3))
        let closeButton = app.buttons["characterResult.close"]
        XCTAssertTrue(closeButton.waitForExistence(timeout: 3))
        closeButton.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        XCTAssertTrue(app.staticTexts["새 친구 등록"].waitForExistence(timeout: 3))
    }

    func testCharacterCreationResultSelectionsUpdateAndSaveOpensLocalDetailPreview() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-character-result")
        app.launch()

        XCTAssertTrue(app.staticTexts["캐릭터 만들기"].waitForExistence(timeout: 5))
        let shape = app.buttons["characterResult.체형.도마뱀"]
        let pattern = app.buttons["characterResult.무늬.가로 밴드"]
        let color = app.buttons["characterResult.color.배"]

        // Figma 03-3: 미리보기 높이 210, 버튼 높이 50, 버튼 사이 8.
        let preview = app.descendants(matching: .any)["characterResult.previewCard"].frame
        let save = app.buttons["characterResult.save"].frame
        let otherPhoto = app.buttons["characterResult.otherPhoto"].frame
        XCTAssertEqual(preview.height, 210, accuracy: 1)
        XCTAssertEqual(save.height, 50, accuracy: 1)
        XCTAssertEqual(otherPhoto.minY - save.maxY, 8, accuracy: 1)
        XCTAssertEqual(pattern.frame.minY - shape.frame.minY, 80, accuracy: 3)
        shape.tap()
        pattern.tap()
        color.tap()
        XCTAssertTrue(shape.isSelected)
        XCTAssertTrue(pattern.isSelected)
        XCTAssertTrue(color.isSelected)

        app.buttons["characterResult.save"].tap()
        XCTAssertTrue(app.buttons["creatureDetailRecordEmpty.back"].waitForExistence(timeout: 5))
    }

    func testCharacterCreationResultOtherPhotoOpensPhotoAddPreview() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-character-result")
        app.launch()

        XCTAssertTrue(app.staticTexts["캐릭터 만들기"].waitForExistence(timeout: 5))
        app.buttons["characterResult.otherPhoto"].tap()
        XCTAssertTrue(app.staticTexts["사진 추가"].waitForExistence(timeout: 5))
    }



    func testRegistrationSpeciesSearchFiltersAndAppliesLocalResult() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-registration")
        app.launch()

        let species = app.buttons["registration.species"]
        XCTAssertTrue(species.waitForExistence(timeout: 5))
        species.tap()
        XCTAssertTrue(app.staticTexts["종 선택"].waitForExistence(timeout: 3))

        let search = app.textFields["speciesPicker.search"]
        search.tap()
        search.typeText("크레스티드")
        let searchKey = app.keyboards.buttons.matching(identifier: "Search").firstMatch
        XCTAssertTrue(searchKey.waitForExistence(timeout: 3))
        searchKey.tap()
        let result = app.buttons["speciesPicker.item.크레스티드 게코"]
        XCTAssertTrue(result.waitForExistence(timeout: 3))
        XCTAssertFalse(app.buttons["speciesPicker.item.레오파드 게코"].exists)
        result.tap()
        app.buttons["speciesPicker.select"].tap()

        XCTAssertEqual(species.value as? String, "크레스티드 게코")
        XCTAssertFalse(app.staticTexts["종 선택"].exists)
    }

    func testRegistrationSpeciesFromServerRetriesFiltersAndSelects() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-species-api-stub")
        app.launch()

        let species = app.buttons["registration.species"]
        XCTAssertTrue(species.waitForExistence(timeout: 5))
        species.tap()

        let retry = app.buttons["speciesPicker.retry"]
        XCTAssertTrue(retry.waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["speciesPicker.item.레오파드 게코"].exists, "Sample species must not replace a failed load")
        XCTAssertFalse(app.buttons["speciesPicker.select"].isEnabled)
        retry.tap()

        XCTAssertTrue(app.buttons["speciesPicker.item.테스트 도마뱀"].waitForExistence(timeout: 5))
        app.buttons["speciesPicker.item.테스트 게코"].tap()
        XCTAssertTrue(app.buttons["speciesPicker.item.테스트 게코"].isSelected)
        XCTAssertFalse(app.buttons["speciesPicker.item.테스트 뱀"].exists)

        let last = app.buttons["speciesPicker.item.테스트 도마뱀 5"]
        XCTAssertFalse(last.exists)
        app.buttons["speciesPicker.item.테스트 도마뱀 3"].swipeUp()
        XCTAssertTrue(last.waitForExistence(timeout: 3), "Dragging the wheel reveals species outside the window")

        app.buttons["speciesPicker.category.기타"].tap()
        XCTAssertTrue(app.staticTexts["speciesPicker.empty"].waitForExistence(timeout: 3))
        XCTAssertFalse(app.buttons["speciesPicker.select"].isEnabled)

        let search = app.textFields["speciesPicker.search"]
        search.tap()
        search.typeText("별칭")
        let result = app.buttons["speciesPicker.result.테스트 뱀"]
        XCTAssertTrue(result.waitForExistence(timeout: 3))
        XCTAssertEqual(app.staticTexts["speciesPicker.resultCount"].label, "검색 결과 1개")
        result.tap()

        XCTAssertEqual(species.value as? String, "테스트 뱀")
        species.tap()
        XCTAssertTrue(app.buttons["speciesPicker.item.테스트 뱀"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["speciesPicker.item.테스트 뱀"].isSelected, "Reopening keeps the server selection")
    }

    func testRegistrationSpeciesCustomSearchAppliesEnteredLabel() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-registration")
        app.launch()

        let species = app.buttons["registration.species"]
        XCTAssertTrue(species.waitForExistence(timeout: 5))
        species.tap()
        XCTAssertTrue(app.staticTexts["종 선택"].waitForExistence(timeout: 3))

        let customSpecies = "내가 키우는 도마뱀"
        let search = app.textFields["speciesPicker.search"]
        search.tap()
        search.typeText(customSpecies)
        let searchKey = app.keyboards.buttons.matching(identifier: "Search").firstMatch
        XCTAssertTrue(searchKey.waitForExistence(timeout: 3))
        searchKey.tap()

        XCTAssertEqual(app.staticTexts["speciesPicker.customValue"].label, customSpecies)
        app.buttons["speciesPicker.select"].tap()

        XCTAssertEqual(species.value as? String, customSpecies)
        XCTAssertFalse(app.staticTexts["종 선택"].exists)
    }

    func testRegistrationSpeciesCategorySelectionAppliesOnlyAfterSelect() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-registration")
        app.launch()

        let species = app.buttons["registration.species"]
        XCTAssertTrue(species.waitForExistence(timeout: 5))
        species.tap()
        XCTAssertTrue(app.staticTexts["종 선택"].waitForExistence(timeout: 3))

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma-03-4-species-selection"
        screenshot.lifetime = .keepAlways
        XCTContext.runActivity(named: "Capture the species selection sheet") { activity in
            activity.add(screenshot)
        }

        let snakeCategory = app.buttons["speciesPicker.category.뱀"]
        snakeCategory.tap()
        XCTAssertTrue(snakeCategory.isSelected)
        let snake = app.buttons["speciesPicker.item.콘스네이크"]
        snake.tap()
        XCTAssertTrue(snake.isSelected)
        XCTAssertEqual(species.value as? String, "레오파드 게코")

        app.buttons["speciesPicker.select"].tap()
        XCTAssertEqual(species.value as? String, "콘스네이크")
        XCTAssertFalse(app.staticTexts["종 선택"].exists)
    }

    func testRegistrationSpeciesCloseDismissesWithoutApplyingDraft() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-registration")
        app.launch()

        let species = app.buttons["registration.species"]
        XCTAssertTrue(species.waitForExistence(timeout: 5))
        species.tap()
        XCTAssertTrue(app.staticTexts["종 선택"].waitForExistence(timeout: 3))
        app.buttons["speciesPicker.category.뱀"].tap()
        app.buttons["speciesPicker.item.콘스네이크"].tap()
        app.buttons["speciesPicker.close"].tap()

        XCTAssertEqual(species.value as? String, "레오파드 게코")
        XCTAssertFalse(app.staticTexts["종 선택"].exists)
    }

    func testRegistrationSpeciesSheetSitsAtBottomAndStaysAboveKeyboard() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-registration")
        app.launch()

        let species = app.buttons["registration.species"]
        XCTAssertTrue(species.waitForExistence(timeout: 5))
        species.tap()

        let select = app.buttons["speciesPicker.select"]
        XCTAssertTrue(select.waitForExistence(timeout: 3))
        let screen = app.windows.firstMatch.frame
        // Figma 03-4: 선택 버튼은 화면 맨 아래에서 약 20pt 위, 검색 칸은 화면 중간 아래쪽에 있다.
        XCTAssertEqual(screen.maxY - select.frame.maxY, 20, accuracy: 20)
        let search = app.textFields["speciesPicker.search"]
        XCTAssertGreaterThan(search.frame.minY, screen.height * 0.35)

        search.tap()
        search.typeText("레오")
        let result = app.buttons["speciesPicker.result.레오파드 테일 게코"]
        XCTAssertTrue(result.waitForExistence(timeout: 3))
        XCTAssertGreaterThan(search.frame.minY, 60)
        XCTAssertLessThanOrEqual(result.frame.maxY, app.keyboards.firstMatch.frame.minY)
    }

    func testRegistrationSpeciesLeoSearchShowsTwoHighlightedLocalResultsWithKeyboard() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-registration")
        app.launch()

        let species = app.buttons["registration.species"]
        XCTAssertTrue(species.waitForExistence(timeout: 5))
        species.tap()
        let search = app.textFields["speciesPicker.search"]
        XCTAssertTrue(search.waitForExistence(timeout: 3))
        search.tap()
        search.typeText("레오")

        XCTAssertTrue(app.staticTexts["speciesPicker.resultCount"].waitForExistence(timeout: 3))
        XCTAssertEqual(app.staticTexts["speciesPicker.resultCount"].label, "검색 결과 2개")
        XCTAssertTrue(app.buttons["speciesPicker.result.레오파드 게코"].exists)
        XCTAssertTrue(app.buttons["speciesPicker.result.레오파드 테일 게코"].exists)
        XCTAssertTrue(app.keyboards.firstMatch.exists)
        XCTAssertTrue(app.keyboards.buttons.matching(identifier: "Search").firstMatch.exists)

        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Figma-03-4a-leo-search-results"
        screenshot.lifetime = .keepAlways
        XCTContext.runActivity(named: "Capture the Figma 03-4a search state") { activity in
            activity.add(screenshot)
        }
    }

    func testRegistrationSpeciesLeoDirectEntryReturnsToRegistration() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-registration")
        app.launch()

        let species = app.buttons["registration.species"]
        XCTAssertTrue(species.waitForExistence(timeout: 5))
        species.tap()
        let search = app.textFields["speciesPicker.search"]
        XCTAssertTrue(search.waitForExistence(timeout: 3))
        search.tap()
        search.typeText("레오")

        let directEntry = app.buttons["speciesPicker.directEntry"]
        XCTAssertTrue(directEntry.waitForExistence(timeout: 3))
        directEntry.tap()
        XCTAssertEqual(species.value as? String, "레오")
        XCTAssertFalse(app.buttons["speciesPicker.close"].exists)
    }

    func testRegistrationSpeciesUnmatchedSearchDirectEntryAppliesQuery() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-registration")
        app.launch()

        let species = app.buttons["registration.species"]
        XCTAssertTrue(species.waitForExistence(timeout: 5))
        species.tap()
        let search = app.textFields["speciesPicker.search"]
        XCTAssertTrue(search.waitForExistence(timeout: 3))
        search.tap()

        let unmatchedQuery = "내가 키우는 도마뱀"
        search.typeText(unmatchedQuery)
        XCTAssertEqual(app.staticTexts["speciesPicker.customValue"].label, unmatchedQuery)

        let searchKey = app.keyboards.buttons.matching(identifier: "Search").firstMatch
        XCTAssertTrue(searchKey.waitForExistence(timeout: 3))
        searchKey.tap()
        let directEntryAction = app.buttons["speciesPicker.select"]
        XCTAssertTrue(directEntryAction.waitForExistence(timeout: 3))
        directEntryAction.tap()

        XCTAssertEqual(species.value as? String, unmatchedQuery)
        XCTAssertFalse(app.buttons["speciesPicker.close"].exists)
    }

    func testRegistrationSpeciesCloseWithActiveSearchDoesNotApplyDraft() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-registration")
        app.launch()

        let species = app.buttons["registration.species"]
        XCTAssertTrue(species.waitForExistence(timeout: 5))
        species.tap()
        let search = app.textFields["speciesPicker.search"]
        XCTAssertTrue(search.waitForExistence(timeout: 3))
        search.tap()
        search.typeText("콘스네이크")

        XCTAssertEqual(species.value as? String, "레오파드 게코")
        XCTAssertTrue(app.buttons["speciesPicker.close"].exists)
        app.buttons["speciesPicker.close"].tap()

        XCTAssertEqual(species.value as? String, "레오파드 게코")
        XCTAssertFalse(app.buttons["speciesPicker.close"].exists)
    }

    func testRegistrationSpeciesSecondLeoResultAppliesSelection() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-registration")
        app.launch()

        let species = app.buttons["registration.species"]
        XCTAssertTrue(species.waitForExistence(timeout: 5))
        species.tap()
        let search = app.textFields["speciesPicker.search"]
        XCTAssertTrue(search.waitForExistence(timeout: 3))
        search.tap()
        search.typeText("레오")

        let secondResult = app.buttons["speciesPicker.result.레오파드 테일 게코"]
        XCTAssertTrue(secondResult.waitForExistence(timeout: 3))
        secondResult.tap()

        XCTAssertEqual(species.value as? String, "레오파드 테일 게코")
        XCTAssertFalse(app.buttons["speciesPicker.close"].exists)
    }

    func testRegistrationSpeciesFirstLeoResultAppliesSelection() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-registration")
        app.launch()

        let species = app.buttons["registration.species"]
        XCTAssertTrue(species.waitForExistence(timeout: 5))
        species.tap()
        let search = app.textFields["speciesPicker.search"]
        XCTAssertTrue(search.waitForExistence(timeout: 3))
        search.tap()
        search.typeText("레오")

        let firstResult = app.buttons["speciesPicker.result.레오파드 게코"]
        XCTAssertTrue(firstResult.waitForExistence(timeout: 3))
        firstResult.tap()

        XCTAssertEqual(species.value as? String, "레오파드 게코")
        XCTAssertFalse(app.buttons["speciesPicker.close"].exists)
    }

    func testCharacterNotFoundPreviewShowsFallbackContentAndStaticToast() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-character-not-found")
        app.launch()

        XCTAssertTrue(app.staticTexts["characterNotFound.title"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["characterNotFound.title"].label, "사진에서 파충류를 찾지 못했어요")
        XCTAssertTrue(app.otherElements["characterNotFound.preview"].exists)
        // Figma 03-7: 미리보기 높이 210, 다음 버튼까지 20.
        let preview = app.otherElements["characterNotFound.preview"].frame
        XCTAssertEqual(preview.height, 210, accuracy: 1)
        XCTAssertEqual(app.buttons["characterNotFound.directEdit"].frame.minY - preview.maxY, 20, accuracy: 1)
        XCTAssertTrue(app.staticTexts["characterNotFound.unsupportedFileToast"].exists)
        XCTAssertTrue(app.buttons["characterNotFound.directEdit"].exists)
        XCTAssertTrue(app.buttons["characterNotFound.directEdit"].isEnabled)
        XCTAssertTrue(app.buttons["characterNotFound.chooseAnotherPhoto"].exists)
    }

    func testCharacterNotFoundCloseOpensRegistrationPreview() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-character-not-found")
        app.launch()

        let close = app.buttons["characterNotFound.close"]
        XCTAssertTrue(close.waitForExistence(timeout: 5))
        close.tap()

        XCTAssertTrue(app.buttons["registration.species"].waitForExistence(timeout: 5))
    }

    func testCharacterNotFoundChooseAnotherPhotoOpensPhotoAddPreview() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-character-not-found")
        app.launch()

        let chooseAnother = app.buttons["characterNotFound.chooseAnotherPhoto"]
        XCTAssertTrue(chooseAnother.waitForExistence(timeout: 5))
        chooseAnother.tap()

        XCTAssertTrue(app.staticTexts["사진 추가"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["photoAdd.camera"].exists)
        XCTAssertTrue(app.buttons["photoAdd.album"].exists)
    }

    func testCharacterNotFoundDirectEditOpensCharacterResultPreview() {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-character-not-found")
        app.launch()

        let directEdit = app.buttons["characterNotFound.directEdit"]
        XCTAssertTrue(directEdit.waitForExistence(timeout: 5))
        XCTAssertTrue(directEdit.isEnabled)
        directEdit.tap()

        XCTAssertTrue(app.buttons["characterResult.save"].waitForExistence(timeout: 5))
    }

    func testProfileEditValidSaveRunsLocalSaveCallbackThenReturns() {
        let app = launchProfileEditPreview()
        XCTAssertEqual(app.textFields["profileEdit.nickname"].value as? String, "민준")

        assertFigmaBottomButton(app.buttons["profileEdit.save"], in: app)

        app.buttons["profileEdit.save"].tap()

        XCTAssertTrue(app.staticTexts["profileEdit.return.title"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["profileEdit.return.savedNickname"].label, "저장 콜백 확인: 민준")
    }

    func testProfileEditInvalidNicknameKeepsSaveDisabledAndDoesNotReturn() {
        let app = launchProfileEditPreview()
        let nickname = app.textFields["profileEdit.nickname"]
        nickname.tap()
        nickname.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 10))
        nickname.typeText("A")

        let save = app.buttons["profileEdit.save"]
        XCTAssertFalse(save.isEnabled)
        XCTAssertFalse(app.staticTexts["profileEdit.return.title"].exists)
        XCTAssertTrue(app.staticTexts["profileEdit.nickname.hint"].label.contains("2–10자"))
    }

    func testProfileEditBackReturnsWithoutCallingSaveCallback() {
        let app = launchProfileEditPreview()
        app.buttons["profileEdit.back"].tap()

        XCTAssertTrue(app.staticTexts["profileEdit.return.title"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["profileEdit.return.message"].exists)
        XCTAssertFalse(app.staticTexts["profileEdit.return.savedNickname"].exists)
    }

    /// Figma 하단 버튼: 높이 50, 화면 아래에서 34pt, 좌우 여백은 기본 24pt.
    private func assertFigmaBottomButton(_ button: XCUIElement, in app: XCUIApplication, inset: CGFloat = 24) {
        XCTAssertEqual(button.frame.height, 50, accuracy: 1)
        XCTAssertEqual(button.frame.width, min(app.frame.width, 390) - inset * 2, accuracy: 1)
        XCTAssertEqual(app.frame.maxY - button.frame.maxY, 34, accuracy: 2)
    }

    /// Figma 하단 시트의 버튼은 화면 아래에서 35pt 위에 있고 좌우 가운데다.
    private func assertSheetReachesBottomEdge(
        saveButton: XCUIElement, in app: XCUIApplication, file: StaticString = #filePath, line: UInt = #line
    ) {
        XCTAssertEqual(app.frame.maxY - saveButton.frame.maxY, 35, accuracy: 2, file: file, line: line)
        XCTAssertEqual(saveButton.frame.midX, app.frame.midX, accuracy: 1, file: file, line: line)
    }

    private func launchFeedingCycleSettingsPreview() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-feeding-cycle-settings")
        app.launch()
        XCTAssertTrue(app.staticTexts["cycleSettings.title"].waitForExistence(timeout: 5))
        return app
    }

    private func launchHabitatThemePreview(holdToast: Bool = true) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-habitat-theme")
        if holdToast {
            app.launchArguments.append("--ui-test-habitat-theme-toast-hold")
        }
        app.launch()
        XCTAssertTrue(app.staticTexts["사육장 테마"].waitForExistence(timeout: 5))
        return app
    }

    private func launchNotificationSettingsPreview() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-notification-settings")
        app.launch()
        XCTAssertTrue(app.staticTexts["알림 설정"].waitForExistence(timeout: 5))
        return app
    }

    private func launchProfileEditPreview() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-profile-edit")
        app.launch()
        XCTAssertTrue(app.staticTexts["profileEdit.title"].waitForExistence(timeout: 5))
        return app
    }
}

final class WeightTrendUITests: XCTestCase {
    func testPeriodSelectionFiltersSamplesAndSelectedPointUpdatesTooltip() {
        let app = launchWeightTrendPreview()

        XCTAssertEqual(app.staticTexts["weightTrend.currentValue"].label, "53.4")
        XCTAssertEqual(app.staticTexts["weightTrend.summary"].label, "6개월 동안 +12.4g · 건강한 증가 범위예요")

        XCTAssertTrue(app.buttons["weightTrend.period.sixMonths"].isSelected)
        // 선택한 9월 점은 Figma 그래프의 (245, 40)에 있다.
        let chart = app.descendants(matching: .any)["weightTrend.chart.maximum"].frame
        let september = app.buttons["weightTrend.chart.point.six-0929"].frame
        XCTAssertEqual(september.midX - chart.minX, 243, accuracy: 2)
        XCTAssertEqual(september.midY - chart.midY, 31, accuracy: 2)

        app.buttons["weightTrend.period.oneMonth"].tap()
        XCTAssertEqual(app.staticTexts["weightTrend.summary"].label, "1개월 동안 +3.3g 변화")

        let recentPoint = app.buttons["weightTrend.chart.point.month-1013"]
        XCTAssertTrue(recentPoint.waitForExistence(timeout: 5))
        recentPoint.tap()
        XCTAssertTrue(app.staticTexts["weightTrend.chart.selection"].label.contains("10월 13일"))

        app.buttons["weightTrend.period.oneYear"].tap()
        XCTAssertEqual(app.staticTexts["weightTrend.summary"].label, "기록된 6개월 · +12.4g 변화")
        XCTAssertTrue(
            app.descendants(matching: .any)["weightTrend.record.six-record-0929"].exists
        )
    }

    func testRecordButtonOpensExistingWeightInputAndBackReturnsToDetail() {
        let app = launchWeightTrendPreview()

        let recordButton = app.buttons["weightTrend.recordWeight"]
        XCTAssertTrue(recordButton.waitForExistence(timeout: 5))
        XCTAssertEqual(app.frame.maxY - recordButton.frame.maxY, 34, accuracy: 2)
        recordButton.tap()

        let weightType = app.buttons["feeding.type.weight"]
        XCTAssertTrue(weightType.waitForExistence(timeout: 5))
        XCTAssertEqual(weightType.value as? String, "선택됨")

        app.buttons["feeding.close"].tap()
        XCTAssertTrue(app.staticTexts["weightTrend.title"].waitForExistence(timeout: 5))

        app.buttons["weightTrend.back"].tap()
        XCTAssertTrue(app.scrollViews["creatureDetailRecordEmpty.scroll"].waitForExistence(timeout: 5))
    }

    private func launchWeightTrendPreview() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments.append("--preview-weight-trend")
        app.launch()
        XCTAssertTrue(app.staticTexts["weightTrend.title"].waitForExistence(timeout: 5))
        return app
    }

}
