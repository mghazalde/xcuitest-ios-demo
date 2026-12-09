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
    }

    private func logInAndWaitForCatalog() {
        logIn()
        XCTAssertTrue(app.navigationBars["Catalog"].waitForExistence(timeout: 10))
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
        XCTAssertTrue(app.buttons["Cart (0)"].exists)
        app.buttons["add_backpack"].tap()
        app.buttons["add_tshirt"].tap()
        XCTAssertTrue(app.buttons["Cart (2)"].waitForExistence(timeout: 5))
    }

    func testTC07_cartShowsItemsAndTotal() {
        logInAndWaitForCatalog()
        app.buttons["add_backpack"].tap()
        app.buttons["add_bikelight"].tap()
        app.buttons["Cart (2)"].tap()
        XCTAssertTrue(app.staticTexts["Backpack"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Bike Light"].exists)
        XCTAssertEqual(app.staticTexts["totalLabel"].label, "Total: $39.98")
    }

    func testTC08_checkoutConfirmsTheOrderAndEmptiesTheCart() {
        logInAndWaitForCatalog()
        app.buttons["add_tshirt"].tap()
        app.buttons["Cart (1)"].tap()
        app.buttons["checkoutButton"].tap()
        XCTAssertTrue(app.staticTexts["orderConfirmation"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Cart (0)"].exists)
    }

    func testTC09_logoutReturnsToLoginScreen() {
        logInAndWaitForCatalog()
        app.buttons["logoutButton"].tap()
        XCTAssertTrue(app.buttons["loginButton"].waitForExistence(timeout: 5))
    }
}
