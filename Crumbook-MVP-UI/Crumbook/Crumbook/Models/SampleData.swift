import SwiftUI

/// Realistic sample content so every screen has something to show in Previews and the simulator.
enum SampleData {
    struct Content {
        var bakery: Bakery
        var products: [Product]
        var orders: [Order]
        var windows: [PickupWindow]
        var quickReplies: [QuickReply]
    }

    /// Starter menu for a new bakery: the three MVP products with typical options, all editable.
    static func starterProducts() -> [Product] {
        let sample = make().products
        return sample.map { product in
            var p = product
            p.id = UUID()
            return p
        }
    }

    static func make() -> Content {
        let bakery = Bakery(
            name: "Cake Flavors by Indira",
            bio: "Custom celebration cakes, cake pops and cupcakes, baked to order in Prosper, TX.",
            slug: "cake-flavors-by-indira",
            city: "Prosper, TX",
            pickupAddress: "Shared after booking",
            brandColor: Theme.accent,
            contactPhone: "(469) 555-0100",
            contactEmail: "hello@cakeflavors.example",
            pickupInstructions: "Text when you arrive and I'll bring your order to the porch.",
            instagram: "@cakeflavorsbyindira",
            facebook: "cakeflavorsbyindira",
            youtube: "@cakeflavorsbyindira"
        )

        let sizes = OptionGroup(name: "Size", options: [
            ProductOption(name: "6\" (8–10 servings)"),
            ProductOption(name: "8\" (16–20 servings)", priceDelta: 25),
            ProductOption(name: "10\" (28–35 servings)", priceDelta: 55)
        ])
        let tiers = OptionGroup(name: "Tiers", options: [
            ProductOption(name: "1 tier"),
            ProductOption(name: "2 tiers", priceDelta: 90),
            ProductOption(name: "3 tiers", priceDelta: 190)
        ])
        let cakeFlavors = OptionGroup(name: "Flavor", options: [
            ProductOption(name: "Vanilla bean"), ProductOption(name: "Chocolate fudge"),
            ProductOption(name: "Red velvet"), ProductOption(name: "Lemon raspberry", priceDelta: 10)
        ])
        let frosting = OptionGroup(name: "Frosting", options: [
            ProductOption(name: "Buttercream"), ProductOption(name: "Cream cheese"),
            ProductOption(name: "Fondant finish", priceDelta: 35)
        ])

        let cake = Product(type: .cake, name: "Custom celebration cake", unit: "each", basePrice: 65,
                           minimum: 1, leadTimeDays: 10,
                           optionGroups: [sizes, tiers, cakeFlavors, frosting],
                           questions: [
                               FormQuestion(text: "What is the occasion?", kind: .choice,
                                            choices: ["Birthday", "Baby shower", "Wedding", "Graduation", "Other"], isRequired: true),
                               FormQuestion(text: "Will the cake travel more than 30 minutes?", kind: .yesNo),
                               FormQuestion(text: "Theme or colors", kind: .text)
                           ])
        let pops = Product(type: .cakePops, name: "Cake pops", unit: "dozen", basePrice: 36, minimum: 1, leadTimeDays: 5,
                           optionGroups: [
                               OptionGroup(name: "Flavor", options: [ProductOption(name: "Vanilla"), ProductOption(name: "Chocolate"), ProductOption(name: "Birthday cake")]),
                               OptionGroup(name: "Coating color", options: [ProductOption(name: "Match the cake"), ProductOption(name: "White"), ProductOption(name: "Pastel mix")]),
                               OptionGroup(name: "Packaging", options: [ProductOption(name: "Tray"), ProductOption(name: "Individually bagged", priceDelta: 6)])
                           ],
                           questions: [FormQuestion(text: "Should they match a cake order?", kind: .yesNo)])
        let cupcakes = Product(type: .cupcakes, name: "Cupcakes", unit: "6 / 12 / 24", basePrice: 3.5, minimum: 6, leadTimeDays: 5,
                               optionGroups: [
                                   OptionGroup(name: "Flavor", options: [ProductOption(name: "Vanilla"), ProductOption(name: "Chocolate"), ProductOption(name: "Strawberry")], maxPicks: 2),
                                   OptionGroup(name: "Piping", options: [ProductOption(name: "Classic swirl"), ProductOption(name: "Rosette", priceDelta: 0.5), ProductOption(name: "Themed toppers", priceDelta: 1)])
                               ])

        let maria = Customer(name: "Maria Lopez", phone: "(469) 555-0142", email: "maria.lopez@example.com",
                             allergies: "None", notes: "Prefers vanilla", marketingOptIn: true)
        let dan = Customer(name: "Dan Whitaker", phone: "(214) 555-0187", email: "dan.w@example.com", marketingOptIn: true)
        let priya = Customer(name: "Priya Shah", phone: "(972) 555-0119", email: "priya.shah@example.com",
                             allergies: "Tree nuts", notes: "Likes pastel colors; daughter's birthday in May",
                             marketingOptIn: false)
        let jordan = Customer(name: "Jordan Ellis", phone: "(469) 555-0175", email: "jordan.ellis@example.com")

        var orders: [Order] = []

        // New request from the shop link
        orders.append(Order(
            number: 1042, customer: dan, status: .requested, eventDate: .days(12, hour: 11), slotStart: .days(12, hour: 11),
            servings: 20, inscription: "Happy 40th, Sam!", allergies: "None", notes: "Navy and gold, simple and elegant.",
            items: [OrderItem(productType: .cake, name: "Custom celebration cake", options: ["8\"", "2 tiers", "Chocolate fudge", "Buttercream"], quantity: 1, unitPrice: 180)],
            answers: [QuestionAnswer(question: "What is the occasion?", answer: "Birthday"),
                      QuestionAnswer(question: "Will the cake travel more than 30 minutes?", answer: "No"),
                      QuestionAnswer(question: "Theme or colors", answer: "Navy and gold")],
            design: [DesignAsset(kind: .inspiration, note: "This shape", placeholderHue: 0.62),
                     DesignAsset(kind: .inspiration, note: "Gold drip like this", placeholderHue: 0.12)],
            messages: [Message(fromBaker: false, text: "Hi! Is the 8\" two-tier enough for 20 people?", date: .days(0, hour: 9), isRead: false)],
            events: [OrderEvent(date: .days(0, hour: 9), text: "Request submitted from shop link")]
        ))

        orders.append(Order(
            number: 1043, customer: priya, status: .requested, eventDate: .days(9, hour: 14), slotStart: .days(9, hour: 14),
            servings: 24, allergies: "Tree nuts",
            items: [OrderItem(productType: .cupcakes, name: "Cupcakes", options: ["Strawberry", "Rosette"], quantity: 24, unitPrice: 4)],
            answers: [],
            design: [DesignAsset(kind: .inspiration, note: "Pink rosettes", placeholderHue: 0.95)],
            events: [OrderEvent(date: .days(-1, hour: 18), text: "Request submitted from shop link")]
        ))

        // Quote sent and viewed (B-29)
        var q1 = Quote(lines: [QuoteLine(label: "Cake pops, 3 dozen", amount: 108), QuoteLine(label: "Individually bagged", amount: 18)],
                       balanceDueDate: .days(6))
        q1.sentAt = .days(-1, hour: 16)
        q1.viewedAt = .days(-1, hour: 19)
        q1.viewCount = 2
        orders.append(Order(
            number: 1040, customer: jordan, status: .quoted, eventDate: .days(8, hour: 10), slotStart: .days(8, hour: 10),
            servings: 36,
            items: [OrderItem(productType: .cakePops, name: "Cake pops", options: ["Birthday cake", "Pastel mix", "Individually bagged"], quantity: 3, unitPrice: 42)],
            quote: q1,
            events: [OrderEvent(date: .days(-2, hour: 12), text: "Request submitted from shop link"),
                     OrderEvent(date: .days(-1, hour: 16), text: "Quote sent"),
                     OrderEvent(date: .days(-1, hour: 19), text: "Customer viewed the quote")]
        ))

        // Booked, awaiting design approval
        var q2 = Quote(lines: [QuoteLine(label: "Custom celebration cake, 10\" 3 tiers", amount: 310), QuoteLine(label: "Fondant finish", amount: 35)],
                       balanceDueDate: .days(3))
        q2.sentAt = .days(-6)
        q2.viewedAt = .days(-6, hour: 13)
        orders.append(Order(
            number: 1036, customer: maria, status: .booked, eventDate: .days(5, hour: 12), slotStart: .days(5, hour: 12),
            fulfillment: .delivery, deliveryAddress: "1450 Frontier Pkwy, Prosper, TX 75078",
            servings: 35, inscription: "Congratulations Ana & Luis", allergies: "None",
            items: [OrderItem(productType: .cake, name: "Custom celebration cake", options: ["10\"", "3 tiers", "Vanilla bean", "Fondant finish"], quantity: 1, unitPrice: 345)],
            quote: q2,
            payments: [Payment(kind: .deposit, method: .zelle, amount: 172.50, date: .days(-5), receiptNumber: "R-2001")],
            design: [DesignAsset(kind: .inspiration, note: "Ivory with sugar flowers", placeholderHue: 0.1),
                     DesignAsset(kind: .sketch, note: "Sketch v1 – cascading roses", placeholderHue: 0.85)],
            designSignOffRequested: true,
            messages: [Message(fromBaker: true, text: "Here's the sketch. Let me know if you'd like the roses on the left side instead.", date: .days(-1, hour: 10)),
                       Message(fromBaker: false, text: "Love it! Could we add a little gold leaf on the middle tier?", date: .days(-1, hour: 12), isRead: false)],
            events: [OrderEvent(date: .days(-7), text: "Request submitted from shop link"),
                     OrderEvent(date: .days(-6), text: "Quote sent"),
                     OrderEvent(date: .days(-5), text: "Deposit of $172.50 recorded (Zelle), receipt R-2001 sent"),
                     OrderEvent(date: .days(-1, hour: 10), text: "Design sign-off requested")],
            termsAcceptedBy: "Maria Lopez", termsAcceptedAt: .days(-5)
        ))

        // In production, today's pickup
        var q3 = Quote(lines: [QuoteLine(label: "Cupcakes, 24", amount: 96)], depositIsPercent: false, depositValue: 96, balanceDueDate: .days(0))
        q3.sentAt = .days(-9)
        orders.append(Order(
            number: 1031, customer: maria, status: .inProduction, eventDate: .days(0, hour: 15), slotStart: .days(0, hour: 15),
            servings: 24,
            items: [OrderItem(productType: .cupcakes, name: "Cupcakes", options: ["Vanilla", "Chocolate", "Classic swirl"], quantity: 24, unitPrice: 4)],
            quote: q3,
            payments: [Payment(kind: .deposit, method: .card, amount: 96, date: .days(-8), receiptNumber: "R-1998")],
            design: [DesignAsset(kind: .sketch, note: "Pastel swirl", placeholderHue: 0.5)],
            designApprovedAt: .days(-4),
            events: [OrderEvent(date: .days(-9), text: "Quote sent"),
                     OrderEvent(date: .days(-8), text: "Paid in full by card, receipt R-1998 sent"),
                     OrderEvent(date: .days(-4), text: "Design approved by customer")],
            termsAcceptedBy: "Maria Lopez", termsAcceptedAt: .days(-8)
        ))

        // Ready
        var q4 = Quote(lines: [QuoteLine(label: "Custom celebration cake, 6\"", amount: 85)], balanceDueDate: .days(0))
        q4.sentAt = .days(-12)
        orders.append(Order(
            number: 1029, customer: priya, status: .ready, eventDate: .days(0, hour: 17), slotStart: .days(0, hour: 17),
            servings: 10, inscription: "Happy Birthday Mira", allergies: "Tree nuts",
            items: [OrderItem(productType: .cake, name: "Custom celebration cake", options: ["6\"", "1 tier", "Red velvet", "Cream cheese"], quantity: 1, unitPrice: 85)],
            quote: q4,
            payments: [Payment(kind: .deposit, method: .venmo, amount: 42.50, date: .days(-11), receiptNumber: "R-1995")],
            design: [DesignAsset(kind: .final, note: "Finished cake", placeholderHue: 0.98)],
            designApprovedAt: .days(-6),
            events: [OrderEvent(date: .days(0, hour: 13), text: "Marked ready; customer notified with photo")],
            termsAcceptedBy: "Priya Shah", termsAcceptedAt: .days(-11)
        ))

        // Completed
        var q5 = Quote(lines: [QuoteLine(label: "Cake pops, 2 dozen", amount: 72)], balanceDueDate: .days(-10))
        q5.sentAt = .days(-20)
        orders.append(Order(
            number: 1018, customer: dan, status: .pickedUp, eventDate: .days(-9, hour: 11), slotStart: .days(-9, hour: 11),
            items: [OrderItem(productType: .cakePops, name: "Cake pops", options: ["Chocolate", "White"], quantity: 2, unitPrice: 36)],
            quote: q5,
            payments: [Payment(kind: .deposit, method: .card, amount: 36, date: .days(-19), receiptNumber: "R-1980"),
                       Payment(kind: .balance, method: .cash, amount: 36, date: .days(-9), receiptNumber: "R-1986"),
                       Payment(kind: .tip, method: .cash, amount: 10, date: .days(-9), receiptNumber: "R-1987")],
            events: [OrderEvent(date: .days(-9), text: "Picked up")]
        ))

        let windows = [
            PickupWindow(weekday: 3, startHour: 16, endHour: 19),
            PickupWindow(weekday: 5, startHour: 16, endHour: 19),
            PickupWindow(weekday: 7, startHour: 9, endHour: 13, slotMinutes: 30, slotLimit: 3)
        ]

        let replies = [
            QuickReply(title: "Send order link", text: "Thanks for reaching out! Please send your request here so I have every detail: \(bakery.shopURL)"),
            QuickReply(title: "Fully booked", text: "Thank you! That date is fully booked, but you can see my open dates here: \(bakery.shopURL)")
        ]

        return Content(bakery: bakery, products: [cake, pops, cupcakes], orders: orders, windows: windows, quickReplies: replies)
    }
}
