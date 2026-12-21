import SwiftUI

/// B-10, B-28: record a payment (online or offline) and send a receipt.
struct RecordPaymentView: View {
    @Environment(BakeryStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let orderID: Order.ID

    @State private var kind: PaymentKind = .deposit
    @State private var method: PaymentMethod = .zelle
    @State private var amount: Double = 0
    @State private var date = Date.now
    @State private var note = ""
    @State private var sendReceipt = true

    private var order: Order { store.orders.first { $0.id == orderID } ?? .placeholder }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    KeyValueRow(key: "Order total", value: order.total.money)
                    KeyValueRow(key: "Paid so far", value: order.paid.money)
                    KeyValueRow(key: "Balance", value: order.balance.money, emphasize: true)
                }

                Section("Payment") {
                    Picker("Type", selection: $kind) {
                        ForEach(PaymentKind.allCases) { Text($0.rawValue).tag($0) }
                    }
                    Picker("Method", selection: $method) {
                        ForEach(PaymentMethod.allCases) { Text($0.rawValue).tag($0) }
                    }
                    LabeledContent("Amount") {
                        TextField("0", value: $amount, format: .currency(code: "USD"))
                            .keyboardType(.decimalPad).multilineTextAlignment(.trailing)
                    }
                    DatePicker("Date received", selection: $date, displayedComponents: [.date, .hourAndMinute])
                    TextField("Note (optional)", text: $note)
                }

                Section {
                    Toggle("Send receipt to customer", isOn: $sendReceipt)
                } footer: {
                    Text(method.isOffline
                         ? "Offline payments (\(method.rawValue)) aren't verified automatically. Record them once the money arrives."
                         : "Card and Apple Pay payments made through the order link are recorded automatically by Stripe.")
                }

                Section {
                    Button {
                        store.sendPaymentLink(orderID, amount: order.balance)
                        dismiss()
                    } label: {
                        Label("Email a payment link instead", systemImage: "link")
                    }
                    .disabled(!store.bakery.payments.stripeConnected)
                } footer: {
                    if !store.bakery.payments.stripeConnected {
                        Text("Connect Stripe in Settings › Payment methods to take card and Apple Pay payments.")
                    }
                }
            }
            .navigationTitle("Record payment")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        store.recordPayment(orderID, kind: kind, method: method, amount: amount,
                                            date: date, note: note, sendReceipt: sendReceipt)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .disabled(amount <= 0)
                }
            }
            .onAppear {
                if order.payments.isEmpty {
                    kind = .deposit
                    amount = (order.quote?.deposit ?? order.total).rounded(toPlaces: 2)
                } else {
                    kind = .balance
                    amount = order.balance.rounded(toPlaces: 2)
                }
            }
        }
    }
}

/// B-28, C-19: branded receipt for any payment, shareable as text or PDF later.
struct ReceiptView: View {
    @Environment(\.dismiss) private var dismiss
    let order: Order
    let payment: Payment
    let bakery: Bakery

    private var receiptText: String {
        """
        \(bakery.name) — Receipt \(payment.receiptNumber)
        Order #\(order.number) for \(order.customer.name)
        \(payment.kind.rawValue) paid by \(payment.method.rawValue): \(payment.amount.money)
        Date: \(payment.date.formatted(date: .long, time: .shortened))
        Order total: \(order.total.money) · Balance: \(order.balance.money)
        """
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack(spacing: 12) {
                    PhotoTile(data: bakery.logoData, hue: 0.9, symbol: "birthday.cake").frame(width: 48, height: 48)
                    VStack(alignment: .leading) {
                        Text(bakery.name).font(.headline)
                        Text("Receipt \(payment.receiptNumber)").font(.subheadline).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Image(systemName: "checkmark.seal.fill").font(.title).foregroundStyle(Theme.success)
                }
                Rectangle().fill(bakery.brandColor).frame(height: 3)

                VStack(spacing: 8) {
                    KeyValueRow(key: "Customer", value: order.customer.name)
                    KeyValueRow(key: "Order", value: "#\(order.number)")
                    KeyValueRow(key: "Payment", value: payment.kind.rawValue)
                    KeyValueRow(key: "Method", value: payment.method.rawValue)
                    KeyValueRow(key: "Date", value: payment.date.dayAndTime)
                    Divider()
                    KeyValueRow(key: "Amount", value: payment.amount.money, emphasize: true)
                    KeyValueRow(key: "Order total", value: order.total.money)
                    KeyValueRow(key: "Remaining balance", value: order.balance.money)
                }
                .card()

                Text(payment.receiptSent ? "Emailed to \(order.customer.email)." : "Not sent to the customer yet.")
                    .font(.footnote).foregroundStyle(.secondary)

                ShareLink(item: receiptText) { Label("Share receipt", systemImage: "square.and.arrow.up") }
                    .buttonStyle(SecondaryButtonStyle())
            }
            .padding()
        }
        .background(Theme.background)
        .navigationTitle("Receipt")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
    }
}

extension Double {
    func rounded(toPlaces places: Int) -> Double {
        let factor = pow(10.0, Double(places))
        return (self * factor).rounded() / factor
    }
}

#Preview {
    let store = BakeryStore()
    return RecordPaymentView(orderID: store.orders[2].id).environment(store)
}
