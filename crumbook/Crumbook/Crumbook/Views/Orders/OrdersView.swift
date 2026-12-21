import SwiftUI

/// B-38: every order with search and filters by status, product and date.
struct OrdersView: View {
    @Environment(BakeryStore.self) private var store
    @State private var search = ""
    @State private var scope: Scope = .active
    @State private var productFilter: ProductType?
    @State private var statusFilter: OrderStatus?
    @State private var showNewOrder = false

    enum Scope: String, CaseIterable, Identifiable {
        case active = "Active", upcoming = "Next 7 days", completed = "Completed", all = "All"
        var id: String { rawValue }
    }

    private var isSearching: Bool { !search.trimmingCharacters(in: .whitespaces).isEmpty }

    /// Customers matching the search, shown above order results (up to 3).
    private var matchingCustomers: [Customer] {
        isSearching ? store.searchCustomers(search, limit: 3) : []
    }

    /// With search text, every order is searched (the Active/Completed tabs are ignored)
    /// and results show newest first. Product and status filters still apply.
    private var filtered: [Order] {
        let results = store.orders
            .filter { order in
                if isSearching { return true }
                switch scope {
                case .active: return order.status.isActive
                case .upcoming: return order.status.isActive && order.slotStart >= Calendar.current.startOfDay(for: .now)
                    && order.slotStart <= Date.days(7, hour: 23)
                case .completed: return !order.status.isActive
                case .all: return true
                }
            }
            .filter { order in
                guard let productFilter else { return true }
                return order.items.contains { item in item.productType == productFilter }
            }
            .filter { order in statusFilter == nil || order.status == statusFilter }
            .filter { order in
                guard isSearching else { return true }
                let q = search.trimmingCharacters(in: .whitespaces).lowercased()
                let number = q.hasPrefix("#") ? String(q.dropFirst()) : q
                return order.customer.matches(q)            // name, email, phone digits
                    || "\(order.number)".contains(number)
                    || order.title.lowercased().contains(q)
                    || order.status.rawValue.lowercased().contains(q)
            }
        return isSearching
            ? results.sorted { $0.slotStart > $1.slotStart }
            : results.sorted { $0.slotStart < $1.slotStart }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    if isSearching {
                        Label("Searching all orders, newest first", systemImage: "magnifyingglass")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .listRowBackground(Color.clear)
                    } else {
                        Picker("Show", selection: $scope) {
                            ForEach(Scope.allCases) { Text($0.rawValue).tag($0) }
                        }
                        .pickerStyle(.segmented)
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets())
                    }
                }

                if isSearching && !matchingCustomers.isEmpty {
                    Section("Customers") {
                        ForEach(matchingCustomers) { customer in
                            NavigationLink {
                                CustomerDetailView(customerID: customer.id)
                            } label: {
                                CustomerRow(customer: customer, orderCount: store.orders(for: customer).count)
                            }
                        }
                    }
                }

                if filtered.isEmpty {
                    ContentUnavailableView.search(text: search)
                        .listRowBackground(Color.clear)
                } else {
                    Section {
                        ForEach(filtered) { order in
                            NavigationLink(value: order.id) { OrderRow(order: order) }
                        }
                    } header: {
                        Text(isSearching
                             ? "\(filtered.count) \(filtered.count == 1 ? "order" : "orders") · all dates"
                             : "\(filtered.count) orders")
                    }
                }
            }
            .listStyle(.insetGrouped)
            .searchable(text: $search, prompt: "Name, phone, email, order # or product")
            .navigationTitle("Orders")
            .navigationDestination(for: Order.ID.self) { OrderDetailView(orderID: $0) }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { filterMenu }
                ToolbarItemGroup(placement: .topBarTrailing) {
                    NavigationLink { CustomersView() } label: { Image(systemName: "person.2") }
                        .accessibilityLabel("Customers")
                    Button { showNewOrder = true } label: { Image(systemName: "plus") }
                        .accessibilityLabel("New order")
                }
            }
            .sheet(isPresented: $showNewOrder) { NewOrderView() }
        }
    }

    private var filterMenu: some View {
        Menu {
            Picker("Product", selection: $productFilter) {
                Text("All products").tag(ProductType?.none)
                ForEach(ProductType.allCases) { Text($0.rawValue).tag(Optional($0)) }
            }
            Picker("Status", selection: $statusFilter) {
                Text("All statuses").tag(OrderStatus?.none)
                ForEach(OrderStatus.allCases) { Text($0.rawValue).tag(Optional($0)) }
            }
            if productFilter != nil || statusFilter != nil {
                Button("Clear filters", role: .destructive) { productFilter = nil; statusFilter = nil }
            }
        } label: {
            Image(systemName: productFilter == nil && statusFilter == nil
                  ? "line.3.horizontal.decrease.circle" : "line.3.horizontal.decrease.circle.fill")
        }
        .accessibilityLabel("Filter")
    }
}

#Preview {
    OrdersView().environment(BakeryStore())
}
