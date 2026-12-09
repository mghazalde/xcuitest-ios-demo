import SwiftUI

struct RootView: View {
    @EnvironmentObject var store: Store

    var body: some View {
        NavigationStack {
            if store.isLoggedIn {
                CatalogView()
            } else {
                LoginView()
            }
        }
    }
}

struct LoginView: View {
    @EnvironmentObject var store: Store
    @State private var username = ""
    @State private var password = ""
    @State private var error: String?

    var body: some View {
        Form {
            Section("Sign in") {
                TextField("Username", text: $username)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .textContentType(.oneTimeCode)
                    .accessibilityIdentifier("usernameField")
                SecureField("Password", text: $password)
                    .textContentType(.oneTimeCode)
                    .accessibilityIdentifier("passwordField")
                Button("Log in") {
                    error = store.login(username: username, password: password)
                }
                .accessibilityIdentifier("loginButton")
            }
            if let error {
                Text(error)
                    .foregroundColor(.red)
                    .accessibilityIdentifier("errorLabel")
            }
        }
        .navigationTitle("Shop Demo")
    }
}

struct CatalogView: View {
    @EnvironmentObject var store: Store

    var body: some View {
        ScrollView {
          VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Cart: \(store.cart.count)")
                    .accessibilityIdentifier("cartCount")
                Spacer()
                NavigationLink("Open cart") { CartView() }
                    .buttonStyle(.bordered)
                    .accessibilityIdentifier("cartLink")
                Button("Log out") { store.logout() }
                    .buttonStyle(.bordered)
                    .accessibilityIdentifier("logoutButton")
            }
            ForEach(Store.catalog) { product in
                HStack {
                    VStack(alignment: .leading) {
                        Text(product.name)
                        Text(String(format: "$%.2f", product.price)).font(.caption)
                    }
                    Spacer()
                    Button("Add") { store.add(product) }
                        .buttonStyle(.bordered)
                        .accessibilityIdentifier("add_\(product.id)")
                }
            }
            if store.orderPlaced {
                Text("Order placed")
                    .accessibilityIdentifier("orderConfirmation")
            }
          }
          .padding()
        }
        .navigationTitle("Catalog")
    }
}

struct CartView: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        List {
            if store.cart.isEmpty {
                Text("Your cart is empty").accessibilityIdentifier("emptyCartLabel")
            }
            ForEach(Array(store.cart.enumerated()), id: \.offset) { _, product in
                Text(product.name)
            }
            if !store.cart.isEmpty {
                Text(String(format: "Total: $%.2f", store.total))
                    .accessibilityIdentifier("totalLabel")
                Button("Checkout") {
                    store.checkout()
                    dismiss()
                }
                .accessibilityIdentifier("checkoutButton")
            }
        }
        .navigationTitle("Cart")
    }
}
