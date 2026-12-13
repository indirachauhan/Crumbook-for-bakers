import SwiftUI

// MARK: - Products

enum ProductType: String, CaseIterable, Identifiable {
    case cake = "Custom cake"
    case cakePops = "Cake pops"
    case cupcakes = "Cupcakes"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .cake: "birthday.cake"
        case .cakePops: "lollipop"
        case .cupcakes: "takeoutbag.and.cup.and.straw"
        }
    }

    var defaultUnit: String {
        switch self {
        case .cake: "each"
        case .cakePops: "dozen"
        case .cupcakes: "6 / 12 / 24"
        }
    }
}

struct ProductOption: Identifiable, Hashable {
    var id = UUID()
    var name: String
    var priceDelta: Double = 0
}

struct OptionGroup: Identifiable, Hashable {
    var id = UUID()
    var name: String
    var options: [ProductOption] = []
    var isRequired: Bool = true
    var maxPicks: Int = 1
}

enum QuestionKind: String, CaseIterable, Identifiable {
    case text = "Short answer"
    case choice = "Multiple choice"
    case yesNo = "Yes / No"
    case photo = "Photo upload"
    var id: String { rawValue }
}

/// B-27: custom questions on the request form, per product.
struct FormQuestion: Identifiable, Hashable {
    var id = UUID()
    var text: String
    var kind: QuestionKind = .text
    var choices: [String] = []
    var isRequired: Bool = false
}

struct Product: Identifiable, Hashable {
    var id = UUID()
    var type: ProductType
    var name: String
    var unit: String
    var basePrice: Double
    var minimum: Int = 1
    var leadTimeDays: Int = 7
    var isActive: Bool = true
    var optionGroups: [OptionGroup] = []
    var questions: [FormQuestion] = []
}

// MARK: - Customers

struct Customer: Identifiable, Hashable {
    var id = UUID()
    var name: String
    var phone: String
    var email: String
    var allergies: String = ""
    var notes: String = ""
    var marketingOptIn: Bool = false   // B-36 announcements
}

extension Customer {
    /// Phone digits only, so "(469) 555-0142" and "4695550142" match.
    static func digits(_ text: String) -> String { text.filter(\.isNumber) }

    var phoneDigits: String { Customer.digits(phone) }

    /// True when allergies are recorded and aren't just "None".
    var hasAllergies: Bool {
        let a = allergies.trimmingCharacters(in: .whitespaces).lowercased()
        return !a.isEmpty && a != "none" && a != "no"
    }

    /// Same person: same record, or same phone number or email.
    func isSamePerson(as other: Customer) -> Bool {
        if id == other.id { return true }
        if !phoneDigits.isEmpty && phoneDigits == other.phoneDigits { return true }
        let e = email.lowercased()
        return !e.isEmpty && e == other.email.lowercased()
    }

    /// Search match on name, email, or phone digits (3+ digits typed).
    func matches(_ query: String) -> Bool {
        let q = query.trimmingCharacters(in: .whitespaces).lowercased()
        guard !q.isEmpty else { return true }
        if name.lowercased().contains(q) || email.lowercased().contains(q) { return true }
        let qd = Customer.digits(q)
        return qd.count >= 3 && phoneDigits.contains(qd)
    }
}

// MARK: - Orders

enum OrderStatus: String, CaseIterable, Identifiable {
    case requested = "Requested"
    case quoted = "Quoted"
    case booked = "Booked"
    case designApproved = "Design approved"
    case inProduction = "In production"
    case ready = "Ready"
    case pickedUp = "Picked up"
    case declined = "Declined"
    case expired = "Expired"
    case cancelled = "Cancelled"

    var id: String { rawValue }

    /// Position in the main lifecycle; side exits return nil.
    var step: Int? {
        switch self {
        case .requested: 0
        case .quoted: 1
        case .booked: 2
        case .designApproved: 3
        case .inProduction: 4
        case .ready: 5
        case .pickedUp: 6
        default: nil
        }
    }

    static let lifecycle: [OrderStatus] = [.requested, .quoted, .booked, .designApproved, .inProduction, .ready, .pickedUp]

    /// Muted, professional status palette (see Theme).
    var color: Color {
        switch self {
        case .requested: Theme.warning
        case .quoted: Theme.accent
        case .booked: Theme.info
        case .designApproved: Theme.teal
        case .inProduction: Theme.indigo
        case .ready: Theme.success
        case .pickedUp: Theme.neutral
        case .declined, .expired, .cancelled: Theme.danger
        }
    }

    var isActive: Bool { ![.pickedUp, .declined, .expired, .cancelled].contains(self) }
}

enum Fulfillment: String, CaseIterable, Identifiable {
    case pickup = "Pickup"
    case delivery = "Delivery"
    var id: String { rawValue }
}

enum OrderSource: String {
    case shopLink = "Shop link"
    case bakerEntered = "Entered by baker"
}

struct OrderItem: Identifiable, Hashable {
    var id = UUID()
    var productType: ProductType
    var name: String
    var options: [String] = []
    var quantity: Int = 1
    var unitPrice: Double = 0
    var lineTotal: Double { Double(quantity) * unitPrice }
}

struct QuestionAnswer: Identifiable, Hashable {
    var id = UUID()
    var question: String
    var answer: String
}

struct QuoteLine: Identifiable, Hashable {
    var id = UUID()
    var label: String
    var amount: Double
}

/// B-05 quote builder data.
struct Quote: Hashable {
    var lines: [QuoteLine] = []
    var discount: Double = 0
    var taxRate: Double = 0             // percent; 0 when the bakery doesn't charge sales tax
    var deliveryFee: Double = 0
    var depositIsPercent: Bool = true
    var depositValue: Double = 50       // percent or dollars
    var balanceDueDate: Date = .now
    var expiryHours: Int = 48
    var sentAt: Date?
    var viewedAt: Date?                 // B-29
    var viewCount: Int = 0

    var subtotal: Double { lines.reduce(0.0) { $0 + $1.amount } }
    var tax: Double { max(subtotal - discount, 0) * taxRate / 100 }
    var total: Double { max(subtotal - discount, 0) + tax + deliveryFee }
    var deposit: Double { depositIsPercent ? total * depositValue / 100 : min(depositValue, total) }
    var expiresAt: Date? { sentAt.map { $0.addingTimeInterval(Double(expiryHours) * 3600) } }
}

enum DesignAssetKind: String, CaseIterable, Identifiable {
    case inspiration = "Customer inspiration"
    case sketch = "Baker sketch / mock"
    case final = "Finished cake"
    var id: String { rawValue }
}

struct DesignAsset: Identifiable, Hashable {
    var id = UUID()
    var kind: DesignAssetKind
    var note: String = ""
    var version: Int = 1
    var imageData: Data?
    var placeholderHue: Double = 0.9
    var addedAt: Date = .now
}

enum PaymentKind: String, CaseIterable, Identifiable {
    case deposit = "Deposit"
    case balance = "Balance"
    case tip = "Tip"
    case refund = "Refund"
    var id: String { rawValue }
}

enum PaymentMethod: String, CaseIterable, Identifiable {
    case card = "Card"
    case applePay = "Apple Pay"
    case cash = "Cash"
    case zelle = "Zelle"
    case venmo = "Venmo"
    case paypal = "PayPal"
    case cashApp = "Cash App"
    var id: String { rawValue }
    var isOffline: Bool { ![.card, .applePay].contains(self) }
}

struct Payment: Identifiable, Hashable {
    var id = UUID()
    var kind: PaymentKind
    var method: PaymentMethod
    var amount: Double
    var date: Date = .now
    var note: String = ""
    var receiptNumber: String
    var receiptSent: Bool = true
}

struct Message: Identifiable, Hashable {
    var id = UUID()
    var fromBaker: Bool
    var text: String
    var date: Date = .now
    var hasPhoto: Bool = false
    var isRead: Bool = true
}

struct OrderEvent: Identifiable, Hashable {
    var id = UUID()
    var date: Date = .now
    var text: String
}

struct Order: Identifiable, Hashable {
    var id = UUID()
    var number: Int
    var customer: Customer
    var status: OrderStatus
    var source: OrderSource = .shopLink
    var eventDate: Date
    var slotStart: Date
    var fulfillment: Fulfillment = .pickup
    var deliveryAddress: String = ""
    var servings: Int = 0
    var inscription: String = ""
    var allergies: String = ""
    var notes: String = ""
    var items: [OrderItem] = []
    var answers: [QuestionAnswer] = []
    var quote: Quote?
    var payments: [Payment] = []
    var design: [DesignAsset] = []
    var designSignOffRequested: Bool = false
    var designApprovedAt: Date?
    var messages: [Message] = []
    var events: [OrderEvent] = []
    var termsAcceptedBy: String?        // B-30 typed-name signature
    var termsAcceptedAt: Date?
    var declineReason: String = ""

    var total: Double { quote?.total ?? items.reduce(0.0) { $0 + $1.lineTotal } }
    var paid: Double {
        payments.reduce(0.0) { sum, p in
            switch p.kind {
            case .refund: sum - p.amount
            case .tip: sum
            default: sum + p.amount
            }
        }
    }
    var tips: Double { payments.filter { $0.kind == .tip }.reduce(0.0) { $0 + $1.amount } }
    var balance: Double { max(total - paid, 0) }
    var unreadCount: Int { messages.filter { !$0.fromBaker && !$0.isRead }.count }
    var mainType: ProductType { items.first?.productType ?? .cake }
    var title: String { items.map(\.name).joined(separator: " + ") }
    /// Private order page for the customer (web). The real token comes from the backend.
    var orderLink: String { "https://crumbook.app/o/" + id.uuidString.prefix(6).lowercased() }

    static let placeholder = Order(number: 0, customer: Customer(name: "", phone: "", email: ""), status: .requested, eventDate: .now, slotStart: .now)
}

// MARK: - Availability (B-08, B-09)

struct PickupWindow: Identifiable, Hashable {
    var id = UUID()
    var weekday: Int          // 1 = Sunday ... 7 = Saturday
    var startHour: Int
    var endHour: Int
    var slotMinutes: Int = 30
    var slotLimit: Int = 2
}

// MARK: - Bakery settings

struct ReminderSettings: Hashable {
    var quoteExpiring = true
    var depositDue = true
    var designApprovalDue = true
    var balanceDue = true
    var pickupTomorrow = true
    var quietStartHour = 21
    var quietEndHour = 8
    var quoteExpiringHoursBefore = 12   // remind before the quote expires
    var balanceDueDaysBefore = 2        // remind before the balance due date
    var pickupHoursBefore = 24          // remind before pickup or delivery
}

struct PaymentSettings: Hashable {
    var stripeConnected = false
    var acceptCash = true
    var zelle = ""
    var venmo = ""
    var paypal = ""
    var cashApp = ""
    var allowPayAtPickup = true
}

struct TipSettings: Hashable {
    var enabled = true
    var suggestions: [Int] = [10, 15, 20]
    var allowCustom = true
}

struct DeliverySettings: Hashable {
    var enabled = false
    var flatFee: Double = 15
    var radiusMiles: Int = 10
    var zipCodes = ""
}

struct Policies: Hashable {
    var depositPercent: Double = 50
    var fullPayThreshold: Double = 75
    var quoteExpiryHours = 48
    var changeCutoffHours = 72
    var cancellation = "Deposits are non-refundable within 7 days of pickup. Cancellations earlier than 7 days receive a 50% deposit refund."
    var generalTerms = "Orders are confirmed only after the deposit is paid."
    var pickupTerms = "Please arrive within your pickup window. Cakes are the customer's responsibility once picked up."
    var deliveryTerms = "Someone must be available to receive the order at the delivery address."
    var allergen = "Our kitchen handles wheat, eggs, milk, soy and nuts. We cannot guarantee allergen-free products."
    var designLikeness = "Each cake is handmade. Inspiration photos guide the design; an exact copy is not guaranteed."
    var requireSignature = true
}

struct Bakery: Hashable {
    var name: String
    var bio: String
    var slug: String
    var city: String
    var pickupAddress: String
    var brandColor: Color
    var contactPhone: String = ""        // shown to customers on the shop and order pages
    var contactEmail: String = ""
    var pickupInstructions: String = ""  // e.g. "Text when you arrive; side door"
    var logoData: Data?
    var coverData: Data?
    var instagram: String = ""
    var facebook: String = ""
    var youtube: String = ""
    /// Off by default: many states exempt cottage-food bakery sales (e.g. Texas). The baker turns it on if it applies.
    var chargesSalesTax: Bool = false
    var salesTaxRate: Double = 8.25
    var timeZoneID: String = "America/Chicago"
    var policies = Policies()
    var payments = PaymentSettings()
    var tips = TipSettings()
    var delivery = DeliverySettings()
    var reminders = ReminderSettings()

    var shopURL: String { "https://crumbook.app/\(slug)" }
    /// The rate applied to new quotes: zero unless sales tax is turned on.
    var effectiveTaxRate: Double { chargesSalesTax ? salesTaxRate : 0 }

    static func slugify(_ name: String) -> String {
        let cleaned = name.lowercased()
            .replacingOccurrences(of: "'", with: "")
            .replacingOccurrences(of: "\u{2019}", with: "")
        let allowed = cleaned.map { $0.isLetter || $0.isNumber ? $0 : "-" }
        return String(allowed).split(separator: "-").joined(separator: "-")
    }

    /// Social profiles shown on the shop page so customers can see recent work.
    var socialLinks: [SocialLink] {
        [
            SocialLink(network: .instagram, handle: instagram),
            SocialLink(network: .facebook, handle: facebook),
            SocialLink(network: .youtube, handle: youtube)
        ].filter { $0.url != nil }
    }
}

enum SocialNetwork: String, CaseIterable, Identifiable {
    case instagram = "Instagram"
    case facebook = "Facebook"
    case youtube = "YouTube"
    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .instagram: "camera"
        case .facebook: "person.2"
        case .youtube: "play.rectangle"
        }
    }

    var baseURL: String {
        switch self {
        case .instagram: "https://instagram.com/"
        case .facebook: "https://facebook.com/"
        case .youtube: "https://youtube.com/"
        }
    }
}

struct SocialLink: Identifiable, Hashable {
    var network: SocialNetwork
    var handle: String
    var id: String { network.rawValue }

    /// Accepts a full link, a handle with @, or a plain page name.
    var url: URL? {
        let trimmed = handle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        if trimmed.lowercased().hasPrefix("http") { return URL(string: trimmed) }
        if trimmed.contains(".com/") { return URL(string: "https://" + trimmed) }
        var name = trimmed
        if network != .youtube, name.hasPrefix("@") { name.removeFirst() }
        if network == .youtube, !name.hasPrefix("@") { name = "@" + name }
        return URL(string: network.baseURL + name)
    }
}

// MARK: - Marketing and messaging helpers

struct QuickReply: Identifiable, Hashable {
    var id = UUID()
    var title: String
    var text: String
}

/// B-36: email in the MVP; in-app with push once the customer app ships (Phase 3).
struct Announcement: Identifiable, Hashable {
    var id = UUID()
    var subject: String
    var body: String
    var sentAt: Date = .now
    var recipients: Int
}
