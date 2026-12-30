import XCTest
@testable import TailFriends

final class ContactInquiryTests: XCTestCase {
    func testMessageLimitKeepsTextAtOrBelowOneThousandCharacters() {
        let maximum = String(repeating: "가", count: InquiryTextLimit.maximumCount)
        let overLimit = maximum + "나"

        XCTAssertEqual(InquiryTextLimit.limited(maximum), maximum)
        XCTAssertEqual(InquiryTextLimit.limited(overLimit).count, InquiryTextLimit.maximumCount)
    }

    func testMessageLimitPreservesShortAndEmptyInput() {
        XCTAssertEqual(InquiryTextLimit.limited("문의 내용"), "문의 내용")
        XCTAssertEqual(InquiryTextLimit.limited(""), "")
    }
}
