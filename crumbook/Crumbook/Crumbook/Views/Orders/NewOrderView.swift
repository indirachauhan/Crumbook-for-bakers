import SwiftUI

/// B-15: the baker enters an order taken by DM, phone or in person, then sends the customer
/// a link to review, accept terms and pay the deposit.
struct NewOrderView: View {
    @Environment(BakeryStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    /// Start the order for a known customer (from their customer page).
    var prefill: Customer? = nil

    @State private var name = ""
    @State private var phone = ""
    @State private var email = ""
    /// The existing customer record this order reuses, once picked from suggestions.
    @State private var linkedCustomer: Customer?
    @State private var didPrefill = false
    @FocusState private var focus: CustomerField?

    enum CustomerField { case name, phone, email }
    @State private var productType: ProductType = .cake
    @State private var description = ""
    @State private var quantity = 1
    @State private var unitPrice: Double = 0
    @State private var slot = Date.days(7, hour: 11)
    @State private var fulfillment: Fulfillment = .pickup
    @State private var address = ""
    @State private var inscription = ""
    @State private var allergies = ""
    @State private var notes = ""
    @State private var sendToCustomer = true
    @State private var createdID: Order.ID?
    @State private var showText = false

    private var canSave: Bool { !name.isEmpty && (phone.count >= 7 || email.contains("@")) && unitPrice > 0 }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Full name", text: $name).textContentType(.name)
                        .focused($focus, equals: .name)
                    if focus == .name { suggestionRows }
                    TextField("Mobile number", text: $phone).keyboardType(.phonePad).textContentType(.telephoneNumber)
                        .focused($focus, equals: .phone)
                    if focus == .phone { suggestionRows }
                    TextField("Email", text: $email).keyboardType(.emailAddress).textInputAutocapitalization(.never)
                        .focused($focus, equals: .email)
                    if focus == .email { suggestionRows }
                    if let linkedCustomer { linkedBanner(linkedCustomer) }
                } header: {
                    Text("Customer")
                } footer: {
                    if let linkedCustomer {
                        Text("This order is added to \(firstName(linkedCustomer))'s customer record. Any changes to name, phone or email update their record.")
                    } else {
                        Text("Start typing a name, phone or email to find an existing customer.")
                    }
                }

                Section("What they ordered") {
                    Picker("Product", selection: $productType) {
                        ForEach(ProductType.allCases) { Label($0.rawValue, systemImage: $0.symbol).tag($0) }
                    }
                    TextField("Details (size, flavor, design)", text: $description, axis: .vertical)
                        .lineLimit(2...4)
                    Stepper("Quantity: \(quantity)", value: $quantity, in: 1...200)
                    LabeledContent("Price each") {
                        TextField("0", value: $unitPrice, format: .currency(code: "USD"))
                            .keyboardType(.decimalPad).multilineTextAlignment(.trailing)
                    }
                    KeyValueRow(key: "Line total", value: (Double(quantity) * unitPrice).money)
                }

                Section("When and how") {
                    DatePicker("Date and time", selection: $slot, in: Date.now..., displayedComponents: [.date, .hourAndMinute])
                    Picker("Fulfillment", selection: $fulfillment) {
                        ForEach(Fulfillment.allCases) { Text($0.rawValue).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    if fulfillment == .delivery {
                        TextField("Delivery address", text: $address, axis: .vertical)
                        Text("Flat delivery fee: \(store.bakery.delivery.flatFee.money)")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                }

                Section("Extras") {
                    TextField("Inscription", text: $inscription)
                    TextField("Allergies", text: $allergies)
                    TextField("Notes", text: $notes, axis: .vertical)
                }

                Section {
                    Toggle("Send to customer to confirm", isOn: $sendToCustomer)
                } footer: {
                    Text(sendToCustomer
                         ? "They get an email with a link to review the details, ask for changes, accept your terms and pay the deposit. Next, you can text them the same link from your phone."
                         : "Saved as a draft request. You can send it later.")
                }
            }
            .sheet(isPresented: $showText, onDismiss: { dismiss() }) {
                if let createdID {
                    TextCustomerView(orderID: createdID, initialTemplate: .orderLink)
                }
            }
            .navigationTitle("New order")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                if let prefill, !didPrefill { apply(prefill) }
                didPrefill = true
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(sendToCustomer ? "Send" : "Save") { save() }
                        .fontWeight(.semibold)
                        .disabled(!canSave)
                }
            }
        }
    }

    // MARK: Customer suggestions

    /// Text in the field being typed in.
    private var query: String {
        switch focus {
        case .name: name
        case .phone: phone
        case .email: email
        case nil: ""
        }
    }

    /// Up to 4 matches while typing: 2+ letters of a name or email, or 3+ phone digits.
    private var suggestions: [Customer] {
        guard linkedCustomer == nil, let focus else { return [] }
        let q = query.trimmingCharacters(in: .whitespaces)
        let longEnough = focus == .phone ? Customer.digits(q).count >= 3 : q.count >= 2
        guard longEnough else { return [] }
        return store.searchCustomers(q, limit: 4)
    }

    @ViewBuilder
    private var suggestionRows: some View {
        ForEach(suggestions) { customer in
            Button { apply(customer) } label: {
                HStack(spacing: 10) {
                    InitialsAvatar(name: customer.name, size: 32)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(customer.name).font(.subheadline.weight(.semibold)).foregroundStyle(.primary)
                        Text([customer.phone, customer.email].filter { !$0.isEmpty }.joined(separator: " · "))
                            .font(.caption).foregroundStyle(.secondary).lineLimit(1)
                    }
                    Spacer()
                    let count = store.orders(for: customer).count
                    Text(count == 1 ? "1 order" : "\(count) orders")
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
            .accessibilityHint("Fills in this customer's details")
        }
    }

    private func linkedBanner(_ customer: Customer) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label("Existing customer", systemImage: "checkmark.circle.fill")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.success)
                Spacer()
                Button("Not them?") { unlink() }
                    .font(.subheadline)
                    .buttonStyle(.borderless)
            }
            let count = store.orders(for: customer).count
            Text(count == 1 ? "1 past order" : "\(count) past orders")
                .font(.caption).foregroundStyle(.secondary)
            if customer.hasAllergies {
                Label("Allergies on file: \(customer.allergies)", systemImage: "exclamationmark.triangle.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Theme.warning)
            }
            if !customer.notes.isEmpty {
                Label(customer.notes, systemImage: "note.text")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }

    /// Fills in the rest from an existing customer and reuses their record.
    private func apply(_ customer: Customer) {
        linkedCustomer = customer
        name = customer.name
        phone = customer.phone
        email = customer.email
        if allergies.isEmpty && customer.hasAllergies { allergies = customer.allergies }
        focus = nil
    }

    private func unlink() {
        linkedCustomer = nil
        name = ""; phone = ""; email = ""
        allergies = ""
        focus = .name
    }

    private func firstName(_ customer: Customer) -> String {
        customer.name.split(separator: " ").first.map(String.init) ?? customer.name
    }

    private func save() {
        // Reuse the picked customer, or one with the same phone or email, so repeat
        // customers never get a second record.
        let customer: Customer
        if let existing = linkedCustomer ?? store.existingCustomer(phone: phone, email: email) {
            var updated = existing
            updated.name = name
            updated.phone = phone
            updated.email = email
            // Save newly mentioned allergies to the customer if none were on file.
            if !allergies.isEmpty && !existing.hasAllergies { updated.allergies = allergies }
            store.updateCustomer(updated, original: existing)
            customer = updated
        } else {
            customer = Customer(name: name, phone: phone, email: email, allergies: allergies)
        }
        let options = description.isEmpty ? [] : [description]
        let item = OrderItem(productType: productType,
                             name: store.products.first { $0.type == productType }?.name ?? productType.rawValue,
                             options: options, quantity: quantity, unitPrice: unitPrice)
        let id = store.createManualOrder(customer: customer, item: item, slot: slot, fulfillment: fulfillment,
                                         address: address, inscription: inscription, allergies: allergies,
                                         notes: notes, sendToCustomer: sendToCustomer)
        if sendToCustomer && !phone.isEmpty {
            createdID = id
            showText = true
        } else {
            dismiss()
        }
    }
}

#Preview {
    NewOrderView().environment(BakeryStore())
}
