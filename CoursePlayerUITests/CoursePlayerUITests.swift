import XCTest

final class CoursePlayerUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func test_openFirstLesson_showsVideoPlayer() throws {
        let app = XCUIApplication()
        app.launch()

        let firstLesson = app.descendants(matching: .any)["lessonCell"].firstMatch
        XCTAssertTrue(firstLesson.waitForExistence(timeout: 15), "A lista de aulas deve carregar")
        firstLesson.tap()

        let player = app.descendants(matching: .any)["videoPlayer"].firstMatch
        XCTAssertTrue(player.waitForExistence(timeout: 10), "A tela de detalhe deve exibir o player")
        XCTAssertTrue(player.isHittable)
    }

    @MainActor
    func testLaunchPerformance() throws {
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }
}
