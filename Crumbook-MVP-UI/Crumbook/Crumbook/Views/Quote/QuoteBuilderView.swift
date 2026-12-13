import SwiftUI

/// B-05, B-06, B-28: quote builder with line items, discount, tax, delivery fee, deposit,
/// balance due date and expiry; branded preview before sending.
struct QuoteBuilderView: View {
    @Environment(BakeryStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let orderID: Order.ID

    @State private var quote = Quote()
    @State private var loaded = false
    @State private var showPreview = false

    private var order: Order { store.orders.first { $0.id == orderID } ?? .placeholder }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    ForEach($quote.lines) { $line in
                        HStack {
                            TextField("Item", text: $line.label)
                            TextField("Amount", value: $line.amount, format: .currency(code: "USD"))
                                .keyboardType(.decimalPad)
                                .multilineTextAlignment(.trailing)
                                .frame(width: 110)
                        }
                    }
                    .onDelete { quote.lines.remove(atOffsets: $0) }
                    Button {
                        quote.lines.append(QuoteLine(label: "", amount: 0))
                    } label: {
                        Label("Add line item", systemImage: "plus.circle")
                    }
                } header: {
                    Text("Items and add-ons")
                } footer: {
                    Text("One order can hold several products, such as a cake, cake pops and cupcakes for the same pickup.")
                }

                Section("Adjustments") {
                    LabeledContent("Discount") {
                        TextField("0", value: $quote.discount, format: .currency(code: "USD"))
                            .keyboardType(.decimalPad).multilineTextAlignment(.trailing)
                    }
                    if store.bakery.chargesSalesTax {
                        LabeledContent("Sales tax (%)") {
                            TextField("0", value: $quote.taxRate, format: .number)
                                .keyboardType(.decimalPad).multilineTextAlignment(.trailing)
                        }
                    }
                    if order.fulfillment == .delivery {
                        LabeledContent("Delivery fee") {
                            TextField("0", value: $quote.deliveryFee, format: .currency(code: "USD"))
                                .keyboardType(.decimalPad).multilineTextAlignment(.trailing)
                        }
                    }
                }

                Section {
                    Picker("Deposit type", selection: $quote.depositIsPercent) {
                        Text("Percent").tag(true)
                        Text("Fixed amount").tag(false)
                    }
                    .pickerStyle(.segmented)
                    LabeledContent(quote.depositIsPercent ? "Deposit (%)" : "Deposit ($)") {
                        TextField("0", value: $quote.depositValue, format: .number)
                            .keyboardType(.decimalPad).multilineTextAlignment(.trailing)
                    }
                    DatePicker("Balance due", selection: $quote.balanceDueDate, displayedComponents: .date)
                    Stepper("Quote expires in \(quote.expiryHours) hours", value: $quote.expiryHours, in: 12...168, step: 12)
                } header: {
                    Text("Deposit and timing")
                } footer: {
                    if quote.total < store.bakery.policies.fullPayThreshold {
                        Text("Orders under \(store.bakery.policies.fullPayThreshold.money) require full payment under your policy.")
                    }
                }

                Section("Summary") {
                    KeyValueRow(key: "Subtotal", value: quote.subtotal.money)
                    if quote.discount > 0 { KeyValueRow(key: "Discount", value: "−" + quote.discount.money) }
                    if quote.taxRate > 0 { KeyValueRow(key: "Sales tax", value: quote.tax.money) }
                    if quote.deliveryFee > 0 { KeyValueRow(key: "Delivery", value: quote.deliveryFee.money) }
                    KeyValueRow(key: "Total", value: quote.total.money, emphasize: true)
                    KeyValueRow(key: "Due now to book", value: quote.deposit.money, emphasize: true)
                }

                Section {
                    Button { showPreview = true } label: {
                        Label("Preview what the customer sees", systemImage: "eye")
                    }
                }
            }
            .navigationTitle("Quote for #\(order.number)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Send") {
                        store.sendQuote(orderID, quote: quote)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .disabled(quote.lines.isEmpty || quote.total <= 0)
                }
            }
            .sheet(isPresented: $showPreview) {
                NavigationStack {
                    QuoteDocumentView(order: order, quote: quote, bakery: store.bakery, title: "Quote")
                        .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { showPreview = false } } }
                }
            }
            .onAppear(perform: load)
        }
    }

    private func load() {
        guard !loaded else { return }
        loaded = true
        if let existing = order.quote {
            quote = existing
            return
        }
        let bakery = store.bakery
        quote.lines = order.items.map { item in
            let detail = item.options.isEmpty ? "" : " (" + item.options.joined(separator: ", ") + ")"
            return QuoteLine(label: "\(item.quantity) × \(item.name)\(detail)", amount: item.lineTotal)
        }
        quote.taxRate = bakery.effectiveTaxRate
        quote.deliveryFee = order.fulfillment == .delivery ? bakery.delivery.flatFee : 0
        quote.depositValue = bakery.policies.depositPercent
        quote.expiryHours = bakery.policies.quoteExpiryHours
        quote.balanceDueDate = Calendar.current.date(byAdding: .day, value: -2, to: order.slotStart) ?? order.slotStart
        if quote.total < bakery.policies.fullPayThreshold { quote.depositValue = 100 }
    }
}

/// Branded quote / invoice document, as the customer sees it (B-28). Also used for invoices.
struct QuoteDocumentView: View {
    let order: Order
    let quote: Quote
    let bakery: Bakery
    var title: String = "Quote"

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                // Brand header
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 12) {
                        PhotoTile(data: bakery.logoData, hue: 0.9, symbol: "birthday.cake").frame(width: 52, height: 52)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(bakery.name).font(.headline)
                            Text(bakery.city).font(.subheadline).foregroundStyle(.secondary)
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 2) {
                            Text(title.uppercased()).font(.caption.weight(.bold)).foregroundStyle(bakery.brandColor)
                            Text("#\(order.number)").font(.subheadline.monospacedDigit())
                        }
                    }
                    Rectangle().fill(bakery.brandColor).frame(height: 3)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("Prepared for").font(.caption).foregroundStyle(.secondary)
                    Text(order.customer.name).font(.subheadline.weight(.semibold))
                    Text("\(order.fulfillment.rawValue): \(order.slotStart.dayAndTime)").font(.subheadline)
                }

                let photos = order.design.filter { $0.kind == .inspiration }
                if !photos.isEmpty {
                    HStack(spacing: 8) {
                        ForEach(photos.prefix(3)) { PhotoTile(data: $0.imageData, hue: $0.placeholderHue).frame(width: 72) }
                    }
                }

                VStack(spacing: 8) {
                    ForEach(quote.lines) { line in
                        KeyValueRow(key: line.label, value: line.amount.money)
                    }
                    Divider()
                    KeyValueRow(key: "Subtotal", value: quote.subtotal.money)
                    if quote.discount > 0 { KeyValueRow(key: "Discount", value: "−" + quote.discount.money) }
                    if quote.taxRate > 0 {
                        KeyValueRow(key: "Sales tax (\(quote.taxRate.formatted())%)", value: quote.tax.money)
                    }
                    if quote.deliveryFee > 0 { KeyValueRow(key: "Delivery", value: quote.deliveryFee.money) }
                    KeyValueRow(key: "Total", value: quote.total.money, emphasize: true)
                }
                .card()

                VStack(alignment: .leading, spacing: 6) {
                    KeyValueRow(key: "Deposit to book", value: quote.deposit.money, emphasize: true)
                    KeyValueRow(key: "Balance due", value: quote.balanceDueDate.shortDay)
                    KeyValueRow(key: "This quote expires", value: "\(quote.expiryHours) hours after sending")
                }
                .card()

                VStack(alignment: .leading, spacing: 6) {
                    Text("Terms").font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                    Text(bakery.policies.cancellation).font(.caption)
                    Text(bakery.policies.allergen).font(.caption)
                    Text(bakery.policies.designLikeness).font(.caption)
                }
                .foregroundStyle(.secondary)
            }
            .padding()
        }
        .background(Theme.background)
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    let store = BakeryStore()
    return QuoteBuilderView(orderID: store.newRequests[0].id).environment(store)
}
