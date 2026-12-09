import XCTest
@testable import SleepWell

/// Checks that every model reads the snake_case JSON the backend really sends.
final class DecodingTests: XCTestCase {

    private func decode<T: Decodable>(_ type: T.Type, _ json: String) throws -> T {
        try JSONDecoder.api.decode(T.self, from: Data(json.utf8))
    }

    func testUserDecodesSnakeCaseKeys() throws {
        let user = try decode(User.self, Fixtures.user)
        XCTAssertEqual(user.birthYear, 2003)
        XCTAssertEqual(user.sleepGoalMinutes, 480)
        XCTAssertEqual(user.currentStreak, 5)
        XCTAssertEqual(user.activeSkyItem?.slug, "crescent-moon")
        XCTAssertEqual(user.initials, "DD")
        XCTAssertEqual(user.schedule.durationMinutes, 480)
    }

    func testSessionDecodesDatesAndStage() throws {
        let session = try decode(SleepSession.self, Fixtures.session)
        XCTAssertEqual(session.stage, .bright)
        XCTAssertEqual(session.durationText, "8h 9m")
        XCTAssertNotNil(session.endedAt)
        XCTAssertEqual(session.nightDate, "2026-12-07")
    }

    func testNightDetailReadsSessionAndExtras() throws {
        let detail = try decode(SkyNightDetail.self, Fixtures.nightDetail)
        XCTAssertEqual(detail.session.coinsEarned, 500)
        XCTAssertEqual(detail.goalMinutes, 480)
        XCTAssertEqual(detail.skyItemDescription, "A calm moon for steady, regular nights.")
    }

    func testSkyResponseFormatsPeriod() throws {
        let sky = try decode(SkyResponse.self, Fixtures.sky)
        XCTAssertEqual(sky.nights.count, 1)
        XCTAssertEqual(sky.stats.coinsEarned, 500)
        XCTAssertEqual(sky.periodText, "Dec 7 – 13")
    }

    func testShopItemStateDependsOnBalance() throws {
        let catalog = try decode(ShopCatalog.self, Fixtures.shop)
        let states = catalog.items.map { $0.state(balance: catalog.coins) }
        XCTAssertEqual(states, [.active, .owned, .buyable, .tooExpensive])
    }

    func testErrorBodyDecodes() throws {
        let error = try decode(APIErrorResponse.self, #"{"status":400,"message":"Not enough coins"}"#)
        XCTAssertEqual(error.message, "Not enough coins")
    }
}
