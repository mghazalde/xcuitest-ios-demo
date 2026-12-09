# XCUITest iOS demo

[![XCUITest iOS tests](https://github.com/mghazalde/xcuitest-ios-demo/actions/workflows/xcuitest.yml/badge.svg)](https://github.com/mghazalde/xcuitest-ios-demo/actions/workflows/xcuitest.yml)

Native iOS UI test automation with **XCUITest** (Swift, Apple's XCTest framework). The app under test is **ShopDemo**, a tiny SwiftUI shop I wrote for this repo, so there is no third-party code and no license question. The tests run on an iPhone simulator in GitHub Actions on every push.

Author: Mohamed Ghazal, Senior QA / Test Automation Lead.

## What is tested

ShopDemo has a login screen, a catalog, a cart and a checkout. Test data is fake: user `demo@example.com`, password `Secret123`.

| ID | Test | What it checks |
| --- | --- | --- |
| TC01 | `testTC01_loginScreenShowsAllControls` | Login screen shows username, password and the login button |
| TC02 | `testTC02_emptyUsernameShowsError` | Empty username shows "Username is required" |
| TC03 | `testTC03_emptyPasswordShowsError` | Empty password shows "Password is required" |
| TC04 | `testTC04_wrongPasswordShowsError` | Wrong password shows "Invalid username or password" |
| TC05 | `testTC05_validLoginShowsCatalog` | Valid login shows the catalog with three products |
| TC06 | `testTC06_addingProductsUpdatesCartCount` | Adding two products changes the cart count from 0 to 2 |
| TC07 | `testTC07_cartShowsItemsAndTotal` | Cart lists both items and shows "Total: $39.98" |
| TC08 | `testTC08_checkoutConfirmsTheOrderAndEmptiesTheCart` | Checkout shows the order confirmation and empties the cart |
| TC09 | `testTC09_logoutReturnsToLoginScreen` | Log out returns to the login screen |

Tests live in `ShopDemoUITests/ShopDemoUITests.swift`. Elements are found by accessibility identifier.

## Project layout

```
ShopDemo/            SwiftUI app (RootView, Store, ShopDemoApp)
ShopDemoUITests/     the XCUITest cases
project.yml          XcodeGen spec; the .xcodeproj is generated, not committed
.github/workflows/   GitHub Actions workflow (macos-latest)
```

## Run it locally (needs a Mac)

XCUITest only runs on macOS with Xcode. It cannot run on Windows or Linux. This repo's CI runs the tests on a GitHub macOS runner, so you can see a green run without owning a Mac.

Prerequisites: macOS, Xcode 15 or newer, [Homebrew](https://brew.sh).

```bash
# 1. Install XcodeGen and generate the Xcode project
brew install xcodegen
xcodegen generate

# 2. Run all tests from the command line (pick any installed iPhone simulator name)
xcodebuild test \
  -project ShopDemo.xcodeproj \
  -scheme ShopDemo \
  -destination 'platform=iOS Simulator,name=iPhone 16'

# Or open ShopDemo.xcodeproj in Xcode and press Cmd+U
```

## CI

`.github/workflows/xcuitest.yml` runs on `macos-latest`: installs XcodeGen, generates the project, picks an available iPhone simulator, runs `xcodebuild test`, and uploads the `.xcresult` bundle and log as an artifact.

## Notes

- Password autofill prompts can cover buttons in simulator runs. The app disables them on the login fields and the tests dismiss "Not Now" if it shows.
- SwiftUI List rows and toolbar buttons were unreliable to tap in CI, so the cart count, cart link and log out button sit in the catalog body.

## License

MIT, see `LICENSE`. All app code and tests in this repo were written by me.
