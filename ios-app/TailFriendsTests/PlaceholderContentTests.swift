import XCTest
@testable import TailFriends

final class PlaceholderContentTests: XCTestCase {
    func testPlaceholderHasTitleAndMessage() {
        XCTAssertEqual(PlaceholderContent.title, "Tail Friends")
        XCTAssertEqual(PlaceholderContent.message, "The iOS app shell is ready.")
    }
}

final class WeightTrendSamplesTests: XCTestCase {
    func testSixMonthSnapshotMatchesFigmaValuesAndRows() {
        let snapshot = WeightTrendSamples.snapshot(for: .sixMonths)

        XCTAssertEqual(snapshot.latestWeight, 53.4, accuracy: 0.001)
        XCTAssertEqual(snapshot.minimumWeight, 41.0, accuracy: 0.001)
        XCTAssertEqual(snapshot.maximumWeight, 53.4, accuracy: 0.001)
        XCTAssertEqual(snapshot.change, 12.4, accuracy: 0.001)
        XCTAssertEqual(snapshot.points.map(\.weight), [41.0, 50.1, 53.4])
        XCTAssertEqual(snapshot.axisLabels, ["5월", "6월", "7월", "8월", "9월", "10월"])
        XCTAssertEqual(snapshot.summary, "6개월 동안 +12.4g · 건강한 증가 범위예요")
        XCTAssertEqual(snapshot.selectedPoint?.selectedLabel, "9월")
        XCTAssertEqual(snapshot.selectedPoint?.weight, 50.1)
        XCTAssertEqual(snapshot.records.map(\.dateLabel), ["10월 20일", "10월 13일", "10월 6일", "9월 29일"])
    }

    func testShorterPeriodFiltersTheProvidedRecentMeasurements() {
        let snapshot = WeightTrendSamples.snapshot(for: .oneMonth)

        XCTAssertEqual(snapshot.points.map(\.weight), [50.1, 51.0, 52.0, 53.4])
        XCTAssertEqual(snapshot.axisLabels, ["9월", "10월"])
        XCTAssertEqual(snapshot.records.map(\.dateLabel), ["10월 20일", "10월 13일", "10월 6일", "9월 29일"])
        XCTAssertEqual(snapshot.change, 3.3, accuracy: 0.001)
        XCTAssertEqual(snapshot.summary, "1개월 동안 +3.3g 변화")
    }

    func testLongerRangesDoNotInventMeasurementsOutsideTheAvailableSixMonths() {
        let sixMonths = WeightTrendSamples.snapshot(for: .sixMonths)

        for period in [WeightTrendPeriod.oneYear, .all] {
            let snapshot = WeightTrendSamples.snapshot(for: period)
            XCTAssertEqual(snapshot.points, sixMonths.points)
            XCTAssertEqual(snapshot.records, sixMonths.records)
            XCTAssertFalse(snapshot.summary.contains("건강한"))
        }
    }
}

final class HabitatThemeToastTimingTests: XCTestCase {
    func testFigmaComingSoonToastKeepsItsDesignDismissDelay() {
        XCTAssertEqual(HabitatThemeToast.figmaComingSoon.dismissDuration, 1.6)
        XCTAssertEqual(HabitatThemeToast.legacyUnavailable.dismissDuration, 1.5)
    }
}
