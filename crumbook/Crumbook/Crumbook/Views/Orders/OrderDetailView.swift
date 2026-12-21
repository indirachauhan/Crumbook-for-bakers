import SwiftUI
import PhotosUI

/// B-11, B-13, B-29, B-30: the full order with status actions, money, design, chat and change log.
struct OrderDetailView: View {
    @Environment(BakeryStore.self) private var store
    let orderID: Order.ID

    @State private var showQuote = false
    @State private var showPayment = false
    @State private var showReady = false
    @State private var showCancel = false
    @State private var receipt: Payment?
    @State private var textTemplate: TextTemplate?

    private var order: Order { store.orders.first { $0.id == orderID } ?? .placeholder }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                summaryCard
                nextStepCard
                itemsCard
                moneyCard
                linksCard
                if order.termsAcceptedBy != nil || order.status == .quoted { termsCard }
                historyCard
            }
            .padding()
        }
        .background(Theme.background)
        .navigationTitle("Order #\(order.number)")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button { showQuote = true } label: { Label(order.quote == nil ? "Build quote" : "Edit and resend quote", systemImage: "doc.text") }
                    Button { showPayment = true } label: { Label("Record a payment", systemImage: "dollarsign.circle") }
                    Button { store.sendPaymentLink(orderID, amount: order.balance) } label: { Label("Email payment link", systemImage: "link") }
                    Button { textTemplate = .orderLink } label: { Label("Text customer from my phone", systemImage: "message") }
                    Divider()
                    if order.status.isActive {
                        Button(role: .destructive) { showCancel = true } label: { Label("Cancel order", systemImage: "xmark.circle") }
                    }
                } label: { Image(systemName: "ellipsis.circle") }
            }
        }
        .sheet(isPresented: $showQuote) { QuoteBuilderView(orderID: orderID) }
        .sheet(isPresented: $showPayment) { RecordPaymentView(orderID: orderID) }
        .sheet(isPresented: $showReady) { MarkReadyView(orderID: orderID) }
        .sheet(item: $textTemplate) { template in
            TextCustomerView(orderID: orderID, initialTemplate: template)
        }
        .sheet(item: $receipt) { payment in
            NavigationStack { ReceiptView(order: order, payment: payment, bakery: store.bakery) }
        }
        .confirmationDialog("Cancel this order?", isPresented: $showCancel, titleVisibility: .visible) {
            Button("Cancel order and apply policy", role: .destructive) { store.setStatus(orderID, .cancelled) }
        } message: {
            Text(store.bakery.policies.cancellation)
        }
    }

    /// Picks the most useful text for where the order is.
    private var suggestedTemplate: TextTemplate {
        switch order.status {
        case .ready: .ready
        case .booked, .designApproved, .inProduction: order.balance > 0 ? .balance : .blank
        default: .orderLink
        }
    }

    // MARK: Cards

    private var summaryCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                InitialsAvatar(name: order.customer.name, size: 48)
                VStack(alignment: .leading, spacing: 3) {
                    Text(order.customer.name).font(.headline)
                    Text(order.customer.phone).font(.subheadline).foregroundStyle(.secondary)
                }
                Spacer()
                StatusBadge(status: order.status)
            }
            HStack(spacing: 10) {
                Button { textTemplate = suggestedTemplate } label: {
                    Label("Text", systemImage: "message")
                }
                .buttonStyle(SecondaryButtonStyle())
                if let url = URL(string: "tel:" + order.customer.phone.filter(\.isNumber)), !order.customer.phone.isEmpty {
                    Link(destination: url) { Label("Call", systemImage: "phone") }
                        .buttonStyle(SecondaryButtonStyle())
                }
                if let url = URL(string: "mailto:" + order.customer.email), !order.customer.email.isEmpty {
                    Link(destination: url) { Label("Email", systemImage: "envelope") }
                        .buttonStyle(SecondaryButtonStyle())
                }
            }
            LifecycleProgress(status: order.status)
            HStack(spacing: 8) {
                Pill(text: order.fulfillment.rawValue, symbol: order.fulfillment == .pickup ? "bag" : "car", tint: Theme.info)
                Pill(text: order.slotStart.dayAndTime, symbol: "clock", tint: Theme.neutral)
            }
            if order.fulfillment == .delivery, !order.deliveryAddress.isEmpty {
                Label(order.deliveryAddress, systemImage: "mappin.and.ellipse")
                    .font(.subheadline).foregroundStyle(.secondary)
            }
            if let viewed = order.quote?.viewedAt {
                Label("Customer viewed the quote \(viewed.formatted(.relative(presentation: .named)))"
                      + ((order.quote?.viewCount ?? 0) > 1 ? " · \(order.quote?.viewCount ?? 0) views" : ""),
                      systemImage: "eye")
                    .font(.footnote)
                    .foregroundStyle(Theme.accent)
            } else if order.quote?.sentAt != nil {
                Label("Quote sent, not opened yet", systemImage: "eye.slash")
                    .font(.footnote).foregroundStyle(.secondary)
            }
        }
        .card()
    }

    @ViewBuilder
    private var nextStepCard: some View {
        switch order.status {
        case .requested:
            nextStep("Send a quote", detail: "The customer gets a link to review, accept terms and pay the deposit.",
                     button: "Build quote", symbol: "doc.text") { showQuote = true }
        case .quoted:
            nextStep("Waiting for the deposit", detail: "Record a deposit paid outside the app, or resend the payment link.",
                     button: "Record deposit", symbol: "dollarsign.circle") { showPayment = true }
        case .booked:
            if order.designSignOffRequested {
                nextStep("Waiting for design approval", detail: "The customer can approve or comment on the design board.",
                         button: "Mark design approved", symbol: "checkmark.seal") { store.setStatus(orderID, .designApproved) }
            } else {
                nextStep("Share the design", detail: "Upload a sketch or mock and ask the customer to sign off.",
                         button: "Request sign-off", symbol: "paintpalette") { store.requestDesignSignOff(orderID) }
            }
        case .designApproved:
            nextStep("Start baking", detail: "Changes lock \(store.bakery.policies.changeCutoffHours) hours before pickup.",
                     button: "Move to In production", symbol: "flame") { store.setStatus(orderID, .inProduction) }
        case .inProduction:
            nextStep("Finish and notify", detail: "Add a photo of the finished cake; the customer is told it's ready.",
                     button: "Mark ready with photo", symbol: "camera") { showReady = true }
        case .ready:
            nextStep(order.balance > 0 ? "Collect \(order.balance.money) at handoff" : "Paid in full",
                     detail: "Confirm the handoff to close the order.",
                     button: "Mark \(order.fulfillment == .pickup ? "picked up" : "delivered")", symbol: "checkmark.circle") {
                store.setStatus(orderID, .pickedUp)
            }
        default:
            EmptyView()
        }
    }

    private func nextStep(_ title: String, detail: String, button: String, symbol: String, action: @escaping () -> Void) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("NEXT STEP").font(.caption2.weight(.bold)).foregroundStyle(Theme.accent)
                Text(title).font(.headline)
                Text(detail).font(.subheadline).foregroundStyle(.secondary)
            }
            Button(action: action) { Label(button, systemImage: symbol) }
                .buttonStyle(PrimaryButtonStyle())
        }
        .card()
    }

    private var itemsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionTitle(title: "Order details")
            ForEach(order.items) { item in
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: item.productType.symbol)
                        .foregroundStyle(Theme.accent).frame(width: 24)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(item.quantity) × \(item.name)").font(.subheadline.weight(.semibold))
                        if !item.options.isEmpty {
                            Text(item.options.joined(separator: " · ")).font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }
            }
            Divider()
            if order.servings > 0 { KeyValueRow(key: "Guests", value: "\(order.servings)") }
            if !order.inscription.isEmpty { KeyValueRow(key: "Inscription", value: "“\(order.inscription)”") }
            KeyValueRow(key: "Allergies", value: order.allergies.isEmpty ? "None given" : order.allergies)
            ForEach(order.answers) { KeyValueRow(key: $0.question, value: $0.answer) }
            if !order.notes.isEmpty {
                Text(order.notes).font(.subheadline).foregroundStyle(.secondary)
            }
        }
        .card()
    }

    private var moneyCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionTitle(title: "Payments")
            KeyValueRow(key: "Order total", value: order.total.money)
            KeyValueRow(key: "Paid", value: order.paid.money)
            if order.tips > 0 { KeyValueRow(key: "Tips", value: order.tips.money) }
            KeyValueRow(key: "Balance", value: order.balance.money, emphasize: true)
            if !order.payments.isEmpty {
                Divider()
                ForEach(order.payments) { payment in
                    Button { receipt = payment } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(payment.kind.rawValue) · \(payment.method.rawValue)").font(.subheadline)
                                Text("\(payment.date.shortDay) · Receipt \(payment.receiptNumber)")
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text((payment.kind == .refund ? "−" : "") + payment.amount.money)
                                .font(.subheadline.monospacedDigit())
                            Image(systemName: "chevron.right").font(.caption).foregroundStyle(.tertiary)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            Button { showPayment = true } label: { Label("Record a payment", systemImage: "plus") }
                .font(.subheadline.weight(.semibold))
                .padding(.top, 4)
        }
        .card()
    }

    private var linksCard: some View {
        VStack(spacing: 0) {
            NavigationLink { DesignBoardView(orderID: orderID) } label: {
                linkRow("Design board", detail: designDetail, symbol: "photo.on.rectangle.angled")
            }
            Divider().padding(.leading, 44)
            NavigationLink { ChatView(orderID: orderID) } label: {
                linkRow("Messages", detail: order.unreadCount > 0 ? "\(order.unreadCount) unread" : "\(order.messages.count) messages",
                        symbol: "bubble.left.and.bubble.right", highlight: order.unreadCount > 0)
            }
        }
        .buttonStyle(.plain)
        .card()
    }

    private var designDetail: String {
        if order.designApprovedAt != nil { return "Approved" }
        if order.designSignOffRequested { return "Waiting for approval" }
        return "\(order.design.count) photos"
    }

    private func linkRow(_ title: String, detail: String, symbol: String, highlight: Bool = false) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol).foregroundStyle(Theme.accent).frame(width: 28)
            Text(title).font(.body)
            Spacer()
            Text(detail).font(.subheadline).foregroundStyle(highlight ? Theme.accent : .secondary)
            Image(systemName: "chevron.right").font(.caption).foregroundStyle(.tertiary)
        }
        .padding(.vertical, 10)
        .contentShape(Rectangle())
    }

    private var termsCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionTitle(title: "Terms")
            if let name = order.termsAcceptedBy, let date = order.termsAcceptedAt {
                Label("Signed by \(name) on \(date.shortDay)", systemImage: "signature")
                    .font(.subheadline)
                Text("Deposit, cancellation, allergen, design likeness and \(order.fulfillment.rawValue.lowercased()) terms accepted.")
                    .font(.caption).foregroundStyle(.secondary)
            } else {
                Label("Waiting for the customer to accept and sign", systemImage: "hourglass")
                    .font(.subheadline).foregroundStyle(.secondary)
            }
        }
        .card()
    }

    private var historyCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionTitle(title: "Change log")
            ForEach(order.events.sorted { $0.date > $1.date }) { event in
                HStack(alignment: .top, spacing: 10) {
                    Circle().fill(Theme.accent.opacity(0.5)).frame(width: 7, height: 7).padding(.top, 6)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(event.text).font(.subheadline)
                        Text(event.date.dayAndTime).font(.caption).foregroundStyle(.secondary)
                    }
                }
            }
            Text("Visible to you and the customer.").font(.caption2).foregroundStyle(.tertiary)
        }
        .card()
    }
}

/// B-13: mark ready with a photo of the finished cake.
struct MarkReadyView: View {
    @Environment(BakeryStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let orderID: Order.ID
    @State private var item: PhotosPickerItem?
    @State private var data: Data?

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                PhotoTile(data: data, hue: 0.95, symbol: "camera")
                    .frame(maxWidth: 280)
                PhotosPicker(selection: $item, matching: .images) {
                    Label(data == nil ? "Choose a photo" : "Choose a different photo", systemImage: "photo")
                }
                .buttonStyle(SecondaryButtonStyle())
                Text("The customer gets an email with this photo and their pickup details. You can also text them from the order screen.")
                    .font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center)
                Spacer()
                Button("Mark ready and notify") {
                    store.markReady(orderID, photo: data)
                    dismiss()
                }
                .buttonStyle(PrimaryButtonStyle())
            }
            .padding(24)
            .navigationTitle("Ready for pickup")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } } }
            .onChange(of: item) { _, newItem in
                Task { data = try? await newItem?.loadTransferable(type: Data.self) }
            }
        }
    }
}

#Preview {
    let store = BakeryStore()
    return NavigationStack { OrderDetailView(orderID: store.orders[3].id) }.environment(store)
}
