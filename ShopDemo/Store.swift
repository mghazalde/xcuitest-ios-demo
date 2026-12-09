import Foundation

struct Product: Identifiable, Equatable {
    let id: String
    let name: String
    let price: Double
}

/// In-memory state of the demo shop. Everything here is fake test data.
final class Store: ObservableObject {
    static let validUser = "demo@example.com"
    static let validPassword = "Secret123"

    static let catalog: [Product] = [
        Product(id: "backpack", name: "Backpack", price: 29.99),
        Product(id: "bikelight", name: "Bike Light", price: 9.99),
        Product(id: "tshirt", name: "T-Shirt", price: 15.99),
    ]

    @Published var isLoggedIn = false
    @Published var cart: [Product] = []
    @Published var orderPlaced = false

    var total: Double { cart.reduce(0) { $0 + $1.price } }

    /// Returns an error message, or nil when the login succeeded.
    func login(username: String, password: String) -> String? {
        if username.isEmpty { return "Username is required" }
        if password.isEmpty { return "Password is required" }
        guard username == Store.validUser, password == Store.validPassword else {
            return "Invalid username or password"
        }
        isLoggedIn = true
        return nil
    }

    func logout() {
        isLoggedIn = false
        cart = []
        orderPlaced = false
    }

    func add(_ product: Product) { cart.append(product) }

    func checkout() {
        cart = []
        orderPlaced = true
    }
}
