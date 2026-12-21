import SwiftUI

/// Customer directory with search by name, phone or email.
/// Each customer opens a page with all their orders, allergies, notes and marketing opt-in.
struct CustomersView: View {
    @Environment(BakeryStore.self) private var store
    @State private var search = ""
    @State private var filter: Filter = .all

    enum Filter: String, CaseIterable, Identifiable {
        case all = "All", repeatCustomers = "Repeat", allergies = "Allergies", optedIn = "Opted in"
        var id: String { rawValue }
    }

    private var results: [Customer] {
        store.searchCustomers(search).filter { customer in
            switch filter {
            case .all: true
            case .repeatCustomers: store.orders(for: customer).count > 1
            case .allergies: customer.hasAllergies
            case .optedIn: customer.marketingOptIn
            }
        }
    }

    var body: some View {
        List {
            Section {
                Picker("Show", selection: $filter) {
                    ForEach(Filter.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
            }

            if store.customers.isEmpty {
                ContentUnavailableView("No customers yet",
                                       systemImage: "person.2",
                                       description: Text("Customers appear here after their first request or order."))
                    .listRowBackground(Color.clear)
            } else if results.isEmpty {
                ContentUnavailableView.search(text: search)
                    .listRowBackground(Color.clear)
            } else {
                Section {
                    ForEach(results) { customer in
                        NavigationLink {
                            CustomerDetailView(customerID: customer.id)
                        } label: {
                            CustomerRow(customer: customer, orderCount: store.orders(for: customer).count)
                        }
                    }
                } header: {
                    Text(results.count == 1 ? "1 customer" : "\(results.count) customers")
                }
            }
        }
        .listStyle(.insetGrouped)
        .searchable(text: $search, prompt: "Name, phone or email")
        .navigationTitle("Customers")
    }
}

struct CustomerRow: View {
    let customer: Customer
    let orderCount: Int

    var body: some View {
        HStack(spacing: 12) {
            InitialsAvatar(name: customer.name, size: 40)
            VStack(alignment: .leading, spacing: 3) {
                Text(customer.name).font(.body.weight(.semibold)).lineLimit(1)
                Text(customer.phone.isEmpty ? customer.email : customer.phone)
                    .font(.subheadline).foregroundStyle(.secondary).lineLimit(1)
                HStack(spacing: 6) {
                    Pill(text: orderCount == 1 ? "1 order" : "\(orderCount) orders", symbol: "bag")
                    if customer.hasAllergies {
                        Pill(text: customer.allergies, symbol: "exclamationmark.triangle.fill", tint: Theme.warning)
                    }
                    if customer.marketingOptIn {
                        Image(systemName: "envelope.badge")
                            .font(.caption)
                            .foregroundStyle(Theme.success)
                            .accessibilityLabel("Opted in to announcements")
                    }
                }
            }
        }
        .padding(.vertical, 2)
    }
}

/// One customer: contact actions, all orders, allergies, notes and marketing opt-in.
struct CustomerDetailView: View {
    @Environment(BakeryStore.self) private var store
    let customerID: Customer.ID
    @State private var showEdit = false
    @State private var showNewOrder = false

    private var customer: Customer? { store.customers.first { $0.id == customerID } }

    var body: some View {
        if let customer {
            content(customer)
        } else {
            ContentUnavailableView("Customer not found", systemImage: "person.crop.circle.badge.questionmark")
        }
    }

    private func content(_ customer: Customer) -> some View {
        let orders = store.orders(for: customer)
        let active = orders.filter { $0.status.isActive }
        let past = orders.filter { !$0.status.isActive }
        let spent = orders.filter { $0.status != .declined && $0.status != .expired && $0.status != .cancelled }
            .reduce(0.0) { $0 + $1.paid }

        return List {
            Section {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 12) {
                        InitialsAvatar(name: customer.name, size: 48)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(customer.name).font(.title3.weight(.semibold))
                            Text(summary(orders))
                                .font(.subheadline).foregroundStyle(.secondary)
                        }
                    }
                    HStack(spacing: 10) {
                        contactButton("Text", symbol: "message.fill", url: "sms:\(customer.phoneDigits)",
                                      enabled: !customer.phoneDigits.isEmpty)
                        contactButton("Call", symbol: "phone.fill", url: "tel:\(customer.phoneDigits)",
                                      enabled: !customer.phoneDigits.isEmpty)
                        contactButton("Email", symbol: "envelope.fill", url: "mailto:\(customer.email)",
                                      enabled: customer.email.contains("@"))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
            }

            Section("Contact") {
                if !customer.phone.isEmpty { LabeledContent("Phone", value: customer.phone) }
                if !customer.email.isEmpty { LabeledContent("Email", value: customer.email) }
                LabeledContent("Total paid", value: spent.money)
            }

            Section {
                if customer.hasAllergies {
                    Label(customer.allergies, systemImage: "exclamationmark.triangle.fill")
                        .foregroundStyle(Theme.warning)
                } else {
                    Text(customer.allergies.isEmpty ? "None recorded" : customer.allergies)
                        .foregroundStyle(.secondary)
                }
            } header: {
                Text("Allergies")
            } footer: {
                Text("Shown on every new order for this customer.")
            }

            Section("Notes") {
                Text(customer.notes.isEmpty ? "No notes yet" : customer.notes)
                    .foregroundStyle(customer.notes.isEmpty ? .secondary : .primary)
            }

            Section {
                Toggle("Announcements by email", isOn: optInBinding(customer))
            } header: {
                Text("Marketing")
            } footer: {
                Text("Only turn this on if the customer agreed to get announcements. They can unsubscribe from any email.")
            }

            if !active.isEmpty {
                Section("Active orders (\(active.count))") {
                    ForEach(active) { order in
                        NavigationLink(value: order.id) { CustomerOrderRow(order: order) }
                    }
                }
            }
            Section(past.isEmpty && active.isEmpty ? "Orders" : "Past orders (\(past.count))") {
                if past.isEmpty {
                    Text(active.isEmpty ? "No orders yet" : "No past orders").foregroundStyle(.secondary)
                } else {
                    ForEach(past) { order in
                        NavigationLink(value: order.id) { CustomerOrderRow(order: order) }
                    }
                }
            }

            Section {
                Button {
                    showNewOrder = true
                } label: {
                    Label("New order for \(customer.name.split(separator: " ").first.map(String.init) ?? customer.name)",
                          systemImage: "plus")
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle(customer.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) { Button("Edit") { showEdit = true } }
        }
        .sheet(isPresented: $showEdit) { CustomerEditView(customer: customer) }
        .sheet(isPresented: $showNewOrder) { NewOrderView(prefill: customer) }
    }

    /// "2 orders · last on Mon, Dec 14"
    private func summary(_ orders: [Order]) -> String {
        let count = orders.count == 1 ? "1 order" : "\(orders.count) orders"
        guard let last = orders.first else { return "No orders yet" }
        return "\(count) · last on \(last.slotStart.shortDay)"
    }

    private func optInBinding(_ customer: Customer) -> Binding<Bool> {
        Binding(
            get: { customer.marketingOptIn },
            set: { newValue in
                var updated = customer
                updated.marketingOptIn = newValue
                store.updateCustomer(updated)
            }
        )
    }

    private func contactButton(_ title: String, symbol: String, url: String, enabled: Bool) -> some View {
        Group {
            if enabled, let link = URL(string: url) {
                Link(destination: link) { contactLabel(title, symbol: symbol) }
            } else {
                contactLabel(title, symbol: symbol).opacity(0.35)
            }
        }
    }

    private func contactLabel(_ title: String, symbol: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: symbol).font(.headline)
            Text(title).font(.caption.weight(.medium))
        }
        .frame(width: 76, height: 56)
        .foregroundStyle(Theme.accent)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

struct CustomerOrderRow: View {
    let order: Order

    var body: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 3) {
                Text("#\(order.number) · \(order.title.isEmpty ? "Custom order" : order.title)")
                    .font(.subheadline.weight(.semibold)).lineLimit(1)
                Text(order.slotStart.shortDay).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                StatusBadge(status: order.status)
                Text(order.total.money).font(.caption).foregroundStyle(.secondary)
            }
        }
    }
}

/// Edit a customer's details. Changes apply to all their orders.
struct CustomerEditView: View {
    @Environment(BakeryStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let original: Customer
    @State private var draft: Customer

    init(customer: Customer) {
        original = customer
        _draft = State(initialValue: customer)
    }

    private var canSave: Bool {
        !draft.name.trimmingCharacters(in: .whitespaces).isEmpty
            && (draft.phoneDigits.count >= 7 || draft.email.contains("@"))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Contact") {
                    TextField("Full name", text: $draft.name).textContentType(.name)
                    TextField("Mobile number", text: $draft.phone).keyboardType(.phonePad)
                    TextField("Email", text: $draft.email)
                        .keyboardType(.emailAddress).textInputAutocapitalization(.never)
                }
                Section("Allergies") {
                    TextField("e.g. Tree nuts, dairy", text: $draft.allergies)
                }
                Section("Notes") {
                    TextField("Preferences, family birthdays, how they like to pay", text: $draft.notes, axis: .vertical)
                        .lineLimit(3...6)
                }
                Section {
                    Toggle("Announcements by email", isOn: $draft.marketingOptIn)
                } footer: {
                    Text("Only turn this on if the customer agreed to get announcements.")
                }
            }
            .navigationTitle("Edit customer")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        store.updateCustomer(draft, original: original)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .disabled(!canSave)
                }
            }
        }
    }
}

#Preview {
    NavigationStack { CustomersView() }.environment(BakeryStore())
}
