import XCTest

final class ShopDemoUITests: XCTestCase {
    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }

    // MARK: helpers

    private func logIn(user: String = "demo@example.com", password: String = "Secret123") {
        let username = app.textFields["usernameField"]
        XCTAssertTrue(username.waitForExistence(timeout: 10))
        username.tap()
        username.typeText(user)
        if !password.isEmpty {
            let field = app.secureTextFields["passwordField"]
            field.tap()
            field.typeText(password)
        }
        app.buttons["loginButton"].tap()
        // Dismiss iOS password-save / keyboard prompts if they show up
        for label in ["Not Now", "Cancel"] where app.buttons[label].waitForExistence(timeout: 1) {
            app.buttons[label].tap()
        }
    }

    private func logInAndWaitForCatalog() {
        logIn()
        XCTAssertTrue(app.navigationBars["Catalog"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.buttons["add_backpack"].waitForExistence(timeout: 10))
    }

    /// Waits for the element, then taps its centre by coordinate.
    /// SwiftUI List rows can report buttons as not hittable on CI simulators even when they are visible.
    private func tapWhenHittable(_ element: XCUIElement, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertTrue(element.waitForExistence(timeout: 10), "Missing: \(element)", file: file, line: line)
        if element.isHittable {
            element.tap()
        } else {
            element.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        }
    }

    /// True when the catalog shows "Cart: <n>".
    private func cartCount(_ n: String) -> Bool {
        app.staticTexts["cartCount"].waitForExistence(timeout: 5) && NSPredicate(format: "label == %@", "Cart: \(n)").evaluate(with: app.staticTexts["cartCount"])
    }

    // MARK: login

    func testTC01_loginScreenShowsAllControls() {
        XCTAssertTrue(app.navigationBars["Shop Demo"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.textFields["usernameField"].exists)
        XCTAssertTrue(app.secureTextFields["passwordField"].exists)
        XCTAssertTrue(app.buttons["loginButton"].exists)
    }

    func testTC02_emptyUsernameShowsError() {
        XCTAssertTrue(app.buttons["loginButton"].waitForExistence(timeout: 10))
        app.buttons["loginButton"].tap()
        XCTAssertEqual(app.staticTexts["errorLabel"].label, "Username is required")
    }

    func testTC03_emptyPasswordShowsError() {
        logIn(password: "")
        XCTAssertEqual(app.staticTexts["errorLabel"].label, "Password is required")
    }

    func testTC04_wrongPasswordShowsError() {
        logIn(password: "wrong")
        XCTAssertEqual(app.staticTexts["errorLabel"].label, "Invalid username or password")
    }

    func testTC05_validLoginShowsCatalog() {
        logInAndWaitForCatalog()
        XCTAssertTrue(app.buttons["add_backpack"].exists)
        XCTAssertTrue(app.buttons["add_bikelight"].exists)
        XCTAssertTrue(app.buttons["add_tshirt"].exists)
    }

    // MARK: cart and checkout

    func testTC06_addingProductsUpdatesCartCount() {
        logInAndWaitForCatalog()
        XCTAssertTrue(cartCount("0"))
        tapWhenHittable(app.buttons["add_backpack"])
        tapWhenHittable(app.buttons["add_tshirt"])
        XCTAssertTrue(cartCount("2"))
    }

    func testTC07_cartShowsItemsAndTotal() {
        logInAndWaitForCatalog()
        tapWhenHittable(app.buttons["add_backpack"])
        tapWhenHittable(app.buttons["add_bikelight"])
        tapWhenHittable(app.buttons["cartLink"])
        XCTAssertTrue(app.staticTexts["Backpack"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Bike Light"].exists)
        XCTAssertEqual(app.staticTexts["totalLabel"].label, "Total: $39.98")
    }

    func testTC08_checkoutConfirmsTheOrderAndEmptiesTheCart() {
        logInAndWaitForCatalog()
        tapWhenHittable(app.buttons["add_tshirt"])
        tapWhenHittable(app.buttons["cartLink"])
        tapWhenHittable(app.buttons["checkoutButton"])
        XCTAssertTrue(app.staticTexts["orderConfirmation"].waitForExistence(timeout: 5))
        XCTAssertTrue(cartCount("0"))
    }

    func testTC09_logoutReturnsToLoginScreen() {
        logInAndWaitForCatalog()
        tapWhenHittable(app.buttons["logoutButton"])
        XCTAssertTrue(app.buttons["loginButton"].waitForExistence(timeout: 5))
    }
}
