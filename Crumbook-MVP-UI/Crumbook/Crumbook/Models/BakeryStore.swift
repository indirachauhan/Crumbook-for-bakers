import SwiftUI
import Observation

/// In-memory store with sample data so every screen works in the simulator.
/// Replace the method bodies with Supabase / Stripe calls when wiring the backend.
@Observable
final class BakeryStore {
    var isSignedIn = false
    var isPro = false
    /// True for a new baker until the guided setup is finished (B-40).
    var needsSetup = false

    var bakery: Bakery
    var products: [Product]
    var orders: [Order]
    var pickupWindows: [PickupWindow]
    var dailyCapacity: [ProductType: Int]
    var blockedDates: Set<DateComponents>
    var quickReplies: [QuickReply]
    var announcements: [Announcement]

    init() {
        let sample = SampleData.make()
        bakery = sample.bakery
        products = sample.products
        orders = sample.orders
        pickupWindows = sample.windows
        dailyCapacity = [.cake: 3, .cakePops: 120, .cupcakes: 96]
        blockedDates = []
        quickReplies = sample.quickReplies
        announcements = []
    }

    // MARK: Lookups

    var newRequests: [Order] { orders.filter { $0.status == .requested }.sorted { $0.eventDate < $1.eventDate } }
    /// One entry per person, alphabetical. The newest order's copy wins, so the latest
    /// contact details and notes show. Duplicates by phone or email are merged.
    var customers: [Customer] {
        var result: [Customer] = []
        for customer in orders.sorted(by: { $0.slotStart > $1.slotStart }).map(\.customer)
        where !result.contains(where: { $0.isSamePerson(as: customer) }) {
            result.append(customer)
        }
        return result.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }
    var optedInCustomers: [Customer] { customers.filter(\.marketingOptIn) }

    /// Customers matching name, phone or email.
    func searchCustomers(_ query: String, limit: Int? = nil) -> [Customer] {
        let found = customers.filter { $0.matches(query) }
        guard let limit else { return found }
        return Array(found.prefix(limit))
    }

    /// Every order for this person, newest first.
    func orders(for customer: Customer) -> [Order] {
        orders.filter { $0.customer.isSamePerson(as: customer) }
            .sorted { $0.slotStart > $1.slotStart }
    }

    /// An existing customer with exactly this phone number or email, if any.
    func existingCustomer(phone: String, email: String) -> Customer? {
        let probe = Customer(name: "", phone: phone, email: email)
        guard !probe.phoneDigits.isEmpty || !probe.email.isEmpty else { return nil }
        return customers.first { $0.isSamePerson(as: probe) && $0.id != probe.id }
    }

    /// Saves customer edits to every order that belongs to them. Pass the record as it was
    /// before editing, so orders still match after a phone number or email changes.
    func updateCustomer(_ customer: Customer, original: Customer? = nil) {
        let before = original ?? customer
        for i in orders.indices
        where orders[i].customer.isSamePerson(as: before) || orders[i].customer.isSamePerson(as: customer) {
            orders[i].customer = customer
        }
    }

    func schedule(on day: Date) -> [Order] {
        orders.filter { Calendar.current.isDate($0.slotStart, inSameDayAs: day) && $0.status != .declined && $0.status != .expired }
            .sorted { $0.slotStart < $1.slotStart }
    }

    /// Capacity used on a day, counting only booked-or-later orders (unpaid quotes do not hold capacity).
    func capacityUsed(_ type: ProductType, on day: Date) -> Int {
        schedule(on: day)
            .filter { ($0.status.step ?? -1) >= 2 && $0.status != .pickedUp }
            .flatMap(\.items)
            .filter { $0.productType == type }
            .reduce(0) { $0 + (type == .cake ? 1 : $1.quantity) }
    }

    func binding(for id: Order.ID) -> Binding<Order> {
        Binding(
            get: { self.orders.first { $0.id == id } ?? .placeholder },
            set: { newValue in
                if let i = self.orders.firstIndex(where: { $0.id == id }) { self.orders[i] = newValue }
            }
        )
    }

    var nextOrderNumber: Int { (orders.map(\.number).max() ?? 1000) + 1 }
    var nextReceiptNumber: String { "R-\(2000 + orders.flatMap(\.payments).count + 1)" }

    // MARK: Money summary (basic sales summary)

    var revenueThisMonth: Double {
        let cal = Calendar.current
        return orders.flatMap(\.payments)
            .filter { cal.isDate($0.date, equalTo: .now, toGranularity: .month) }
            .reduce(0.0) { $0 + ($1.kind == .refund ? -$1.amount : $1.amount) }
    }
    var depositsHeld: Double {
        orders.filter { $0.status.isActive }
            .flatMap(\.payments).filter { $0.kind == .deposit }
            .reduce(0.0) { $0 + $1.amount }
    }
    var balancesOutstanding: Double {
        orders.filter { ($0.status.step ?? -1) >= 2 && $0.status.isActive }.reduce(0.0) { $0 + $1.balance }
    }

    // MARK: Actions

    private func update(_ id: Order.ID, _ change: (inout Order) -> Void) {
        guard let i = orders.firstIndex(where: { $0.id == id }) else { return }
        change(&orders[i])
    }

    func log(_ id: Order.ID, _ text: String) {
        update(id) { $0.events.append(OrderEvent(text: text)) }
    }

    func sendQuote(_ id: Order.ID, quote: Quote) {
        update(id) { order in
            var q = quote
            q.sentAt = .now
            order.quote = q
            order.status = .quoted
            order.events.append(OrderEvent(text: "Quote sent: \(q.total.money), deposit \(q.deposit.money)"))
        }
    }

    func decline(_ id: Order.ID, reason: String) {
        update(id) {
            $0.status = .declined
            $0.declineReason = reason
            $0.events.append(OrderEvent(text: "Request declined" + (reason.isEmpty ? "" : ": \(reason)")))
        }
    }

    func setStatus(_ id: Order.ID, _ status: OrderStatus) {
        update(id) {
            $0.status = status
            $0.events.append(OrderEvent(text: "Status changed to \(status.rawValue)"))
        }
    }

    func recordPayment(_ id: Order.ID, kind: PaymentKind, method: PaymentMethod, amount: Double, date: Date, note: String, sendReceipt: Bool) {
        let receipt = nextReceiptNumber
        update(id) { order in
            order.payments.append(Payment(kind: kind, method: method, amount: amount, date: date, note: note,
                                          receiptNumber: receipt, receiptSent: sendReceipt))
            order.events.append(OrderEvent(text: "\(kind.rawValue) of \(amount.money) recorded (\(method.rawValue))" + (sendReceipt ? ", receipt \(receipt) sent" : "")))
            if kind == .deposit, order.status == .quoted { order.status = .booked }
        }
    }

    func sendPaymentLink(_ id: Order.ID, amount: Double) {
        log(id, "Payment link for \(amount.money) sent by email")
    }

    func requestDesignSignOff(_ id: Order.ID) {
        update(id) {
            $0.designSignOffRequested = true
            $0.events.append(OrderEvent(text: "Design sign-off requested"))
        }
    }

    func addDesign(_ id: Order.ID, kind: DesignAssetKind, data: Data?, note: String) {
        update(id) { order in
            let version = (order.design.filter { $0.kind == kind }.map(\.version).max() ?? 0) + 1
            order.design.append(DesignAsset(kind: kind, note: note, version: version, imageData: data, placeholderHue: .random(in: 0...1)))
            order.events.append(OrderEvent(text: "\(kind.rawValue) added (v\(version))"))
        }
    }

    func markReady(_ id: Order.ID, photo: Data?) {
        addDesign(id, kind: .final, data: photo, note: "Finished cake")
        update(id) {
            $0.status = .ready
            $0.events.append(OrderEvent(text: "Marked ready; customer emailed with photo"))
        }
    }

    func sendMessage(_ id: Order.ID, text: String, hasPhoto: Bool) {
        update(id) { $0.messages.append(Message(fromBaker: true, text: text, hasPhoto: hasPhoto)) }
    }

    func markMessagesRead(_ id: Order.ID) {
        update(id) { order in
            for i in order.messages.indices { order.messages[i].isRead = true }
        }
    }

    @discardableResult
    func createManualOrder(customer: Customer, item: OrderItem, slot: Date, fulfillment: Fulfillment,
                           address: String, inscription: String, allergies: String, notes: String,
                           sendToCustomer: Bool) -> Order.ID {
        var quote = Quote(lines: [QuoteLine(label: "\(item.quantity) × \(item.name)", amount: item.lineTotal)],
                          taxRate: bakery.effectiveTaxRate,
                          deliveryFee: fulfillment == .delivery ? bakery.delivery.flatFee : 0,
                          depositValue: bakery.policies.depositPercent,
                          balanceDueDate: Calendar.current.date(byAdding: .day, value: -2, to: slot) ?? slot,
                          expiryHours: bakery.policies.quoteExpiryHours)
        quote.sentAt = sendToCustomer ? .now : nil
        var order = Order(number: nextOrderNumber, customer: customer,
                          status: sendToCustomer ? .quoted : .requested,
                          source: .bakerEntered, eventDate: slot, slotStart: slot,
                          fulfillment: fulfillment, deliveryAddress: address,
                          inscription: inscription, allergies: allergies, notes: notes,
                          items: [item], quote: quote)
        order.events.append(OrderEvent(text: "Order entered by baker"))
        if sendToCustomer {
            order.events.append(OrderEvent(text: "Sent to customer by email to confirm and pay the deposit"))
        }
        orders.append(order)
        return order.id
    }

    func sendAnnouncement(subject: String, body: String) {
        announcements.insert(Announcement(subject: subject, body: body, recipients: optedInCustomers.count), at: 0)
    }

    // MARK: New bakery setup (B-40, B-41)

    /// Starts a brand-new bakery with empty orders and starter products, then shows the guided setup.
    func startNewBakery(email: String) {
        bakery = Bakery(name: "", bio: "", slug: "", city: "", pickupAddress: "", brandColor: Theme.accent)
        products = SampleData.starterProducts()
        orders = []
        pickupWindows = []
        dailyCapacity = [.cake: 3, .cakePops: 96, .cupcakes: 72]
        blockedDates = []
        quickReplies = []
        announcements = []
        isPro = false
        needsSetup = true
        isSignedIn = true
    }

    func finishSetup() {
        if bakery.slug.isEmpty { bakery.slug = Bakery.slugify(bakery.name) }
        quickReplies = [
            QuickReply(title: "Send order link", text: "Thanks for reaching out! Please send your request here so I have every detail: \(bakery.shopURL)"),
            QuickReply(title: "Fully booked", text: "Thank you! That date is fully booked, but you can see my open dates here: \(bakery.shopURL)")
        ]
        needsSetup = false
    }

    struct ChecklistItem: Identifiable {
        let id: String
        let title: String
        let done: Bool
    }

    /// Dashboard checklist of setup items still worth finishing.
    var setupChecklist: [ChecklistItem] {
        [
            ChecklistItem(id: "logo", title: "Add your logo", done: bakery.logoData != nil),
            ChecklistItem(id: "address", title: "Add your pickup address", done: !bakery.pickupAddress.isEmpty && bakery.pickupAddress != "Shared after booking"),
            ChecklistItem(id: "stripe", title: "Connect Stripe for card payments", done: bakery.payments.stripeConnected),
            ChecklistItem(id: "social", title: "Add Instagram, Facebook or YouTube", done: !bakery.socialLinks.isEmpty),
            ChecklistItem(id: "share", title: "Share your shop link", done: !orders.isEmpty)
        ]
    }
    var checklistRemaining: Int { setupChecklist.filter { !$0.done }.count }

    // MARK: Export (B-21)

    func exportCSV(_ kind: ExportKind) -> URL {
        var rows: [[String]] = []
        switch kind {
        case .orders:
            rows.append(["Order", "Customer", "Status", "Pickup", "Fulfillment", "Items", "Total", "Paid", "Balance"])
            for o in orders {
                rows.append(["\(o.number)", o.customer.name, o.status.rawValue, o.slotStart.formatted(),
                             o.fulfillment.rawValue, o.title, String(format: "%.2f", o.total),
                             String(format: "%.2f", o.paid), String(format: "%.2f", o.balance)])
            }
        case .customers:
            rows.append(["Name", "Phone", "Email", "Allergies", "Notes", "Marketing opt-in"])
            for c in customers {
                rows.append([c.name, c.phone, c.email, c.allergies, c.notes, c.marketingOptIn ? "Yes" : "No"])
            }
        case .payments:
            rows.append(["Receipt", "Order", "Customer", "Kind", "Method", "Amount", "Date"])
            for o in orders {
                for p in o.payments {
                    rows.append([p.receiptNumber, "\(o.number)", o.customer.name, p.kind.rawValue,
                                 p.method.rawValue, String(format: "%.2f", p.amount), p.date.formatted()])
                }
            }
        }
        let csv = rows.map { row in
            row.map { "\"\($0.replacingOccurrences(of: "\"", with: "\"\""))\"" }.joined(separator: ",")
        }.joined(separator: "\n")
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("crumbook-\(kind.rawValue.lowercased()).csv")
        try? csv.write(to: url, atomically: true, encoding: .utf8)
        return url
    }
}

enum ExportKind: String, CaseIterable, Identifiable {
    case orders = "Orders"
    case customers = "Customers"
    case payments = "Payments"
    var id: String { rawValue }
}
