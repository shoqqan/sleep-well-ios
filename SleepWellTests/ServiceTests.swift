import XCTest
@testable import SleepWell

/// Services talk to `APIClient`, so a mock lets us test them without a server.
final class ServiceTests: XCTestCase {

    private var client: MockAPIClient!

    override func setUp() {
        super.setUp()
        client = MockAPIClient()
    }

    func testCurrentSleepIsNilWhenAwake() {
        client.stub("/sleep/current", json: #"{"session":null}"#)
        let done = expectation(description: "current")
        SleepService(client: client).current { result in
            XCTAssertNil(try? result.get() ?? nil)
            done.fulfill()
        }
        wait(for: [done], timeout: 1)
    }

    func testFinishSleepReturnsReward() {
        client.stub("/sleep/abc/finish", json: Fixtures.finish)
        let done = expectation(description: "finish")
        SleepService(client: client).finish(sessionID: "abc") { result in
            let response = try? result.get()
            XCTAssertEqual(response?.reward.coins, 500)
            XCTAssertEqual(response?.streak.current, 6)
            done.fulfill()
        }
        wait(for: [done], timeout: 1)
    }

    func testSkyServicePassesServerErrorThrough() {
        client.stub("/sky", error: .server(status: 500, message: "Boom"))
        let done = expectation(description: "sky")
        SkyService(client: client).fetchSky(range: .week) { result in
            if case .failure(let error) = result {
                XCTAssertEqual(error.message, "Boom")
            } else {
                XCTFail("Expected an error")
            }
            done.fulfill()
        }
        wait(for: [done], timeout: 1)
    }

    func testEndpointBuildsAuthorizedRequest() throws {
        let base = try XCTUnwrap(URL(string: "http://localhost:3000"))
        let request = try Endpoint.sky(range: .month).makeRequest(baseURL: base, token: "t0k3n")
        XCTAssertEqual(request.url?.absoluteString, "http://localhost:3000/sky?range=month")
        XCTAssertEqual(request.httpMethod, "GET")
        XCTAssertEqual(request.value(forHTTPHeaderField: "Authorization"), "Bearer t0k3n")
    }

    func testPublicEndpointHasNoToken() throws {
        let base = try XCTUnwrap(URL(string: "http://localhost:3000"))
        let login = Endpoint.login(LoginRequest(email: "a@b.c", password: "12345678"))
        let request = try login.makeRequest(baseURL: base, token: "t0k3n")
        XCTAssertNil(request.value(forHTTPHeaderField: "Authorization"))
        XCTAssertEqual(request.httpMethod, "POST")
    }

    func testScheduleDurationCrossesMidnight() {
        XCTAssertEqual(SleepSchedule(bedtimeMinutes: 23 * 60, wakeMinutes: 7 * 60).durationMinutes, 480)
        XCTAssertEqual(SleepSchedule(bedtimeMinutes: 60, wakeMinutes: 9 * 60).durationMinutes, 480)
        XCTAssertEqual(TimeFormatter.duration(minutes: 475), "7h 55m")
        XCTAssertEqual(TimeFormatter.clock(minutesFromMidnight: 1380), "23:00")
    }
}
