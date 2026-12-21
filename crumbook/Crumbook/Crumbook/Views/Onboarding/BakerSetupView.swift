import SwiftUI
import PhotosUI
import UIKit

/// B-40: guided setup for a new baker. Runs once after the first sign-in.
/// Every value written here can be changed later in Settings.
struct BakerSetupView: View {
    @Environment(BakeryStore.self) private var store

    enum Step: Int, CaseIterable {
        case welcome, bakery, products, schedule, policies, taxDelivery, payments, reminders, social, done

        var title: String {
            switch self {
            case .welcome: "Welcome"
            case .bakery: "Your bakery"
            case .products: "What you make"
            case .schedule: "Pickup times and capacity"
            case .policies: "Deposits and policies"
            case .taxDelivery: "Sales tax, delivery and tips"
            case .payments: "How you get paid"
            case .reminders: "Customer reminders"
            case .social: "Show your recent work"
            case .done: "You're ready"
            }
        }

        var isOptional: Bool { [.payments, .reminders, .social].contains(self) }
    }

    @State private var step: Step = .welcome

    // Schedule step works on simple choices, then writes pickup windows.
    @State private var pickupDays: Set<Int> = [5, 6, 7]    // Thu, Fri, Sat
    @State private var startHour = 10
    @State private var endHour = 18
    @State private var slotMinutes = 30
    @State private var slotLimit = 2

    @State private var logoItem: PhotosPickerItem?
    @State private var coverItem: PhotosPickerItem?

    private var canContinue: Bool {
        switch step {
        case .bakery: !store.bakery.name.trimmingCharacters(in: .whitespaces).isEmpty && !store.bakery.city.isEmpty
        case .products: store.products.contains { $0.isActive }
        case .schedule: !pickupDays.isEmpty && endHour > startHour
        default: true
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if step != .welcome && step != .done { progressHeader }
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        content
                    }
                    .padding(20)
                }
                footer
            }
            .background(Theme.background)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if step != .welcome && step != .done {
                    ToolbarItem(placement: .topBarLeading) {
                        Button { go(-1) } label: { Image(systemName: "chevron.left") }
                            .accessibilityLabel("Back")
                    }
                }
                if step.isOptional {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Skip") { go(1) }
                    }
                }
            }
            .onChange(of: logoItem) { _, item in
                Task { await loadImage(item, isLogo: true) }
            }
            .onChange(of: coverItem) { _, item in
                Task { await loadImage(item, isLogo: false) }
            }
        }
    }

    // MARK: Layout pieces

    private var progressHeader: some View {
        let total = Step.done.rawValue - 1
        let current = step.rawValue
        return VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 4) {
                ForEach(1...total, id: \.self) { i in
                    Capsule().fill(i <= current ? Theme.accent : Theme.hairline).frame(height: 4)
                }
            }
            Text("Step \(current) of \(total)").font(.caption).foregroundStyle(.secondary)
        }
        .padding(.horizontal, 20)
        .padding(.top, 4)
    }

    private var footer: some View {
        VStack(spacing: 8) {
            Button(primaryTitle) { go(1) }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(!canContinue)
                .opacity(canContinue ? 1 : 0.5)
            if step == .done {
                Text("You can change any of this later in Settings.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
        }
        .padding(20)
        .background(.bar)
    }

    private var primaryTitle: String {
        switch step {
        case .welcome: "Set up my bakery"
        case .done: "Go to my dashboard"
        default: "Continue"
        }
    }

    private func header(_ title: String, _ subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.title2.weight(.bold))
            Text(subtitle).font(.subheadline).foregroundStyle(.secondary)
        }
        .padding(.bottom, 4)
    }

    // MARK: Steps

    @ViewBuilder
    private var content: some View {
        @Bindable var store = store
        switch step {
        case .welcome:
            VStack(alignment: .leading, spacing: 20) {
                Image(systemName: "birthday.cake")
                    .font(.system(size: 30, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 64, height: 64)
                    .background(Theme.accent, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .padding(.top, 30)
                Text("Let's set up your bakery").font(.largeTitle.weight(.bold))
                Text("About 5 minutes. When you're done, you'll have a shop link to share with customers.")
                    .foregroundStyle(.secondary)
                VStack(alignment: .leading, spacing: 14) {
                    welcomeRow("person.crop.square", "Your bakery details and shop link")
                    welcomeRow("birthday.cake", "Cakes, cake pops and cupcakes with your prices")
                    welcomeRow("calendar", "Pickup times and how much you can bake each day")
                    welcomeRow("doc.text", "Deposits, policies and sales tax")
                    welcomeRow("creditcard", "How customers pay you")
                    welcomeRow("bell", "Automatic reminders to customers")
                }
                .card()
            }

        case .bakery:
            header("Your bakery", "This is what customers see on your shop page.")
            // Live preview of the shop page header, then the two pickers that change it.
            VStack(alignment: .leading, spacing: 12) {
                ShopCoverHeader(coverData: store.bakery.coverData,
                                logoData: store.bakery.logoData,
                                brandColor: store.bakery.brandColor,
                                coverHeight: 130,
                                logoSize: 68,
                                coverCornerRadius: 14)
                HStack(spacing: 10) {
                    PhotosPicker(selection: $logoItem, matching: .images) {
                        Label(store.bakery.logoData == nil ? "Add logo" : "Change logo", systemImage: "person.crop.square")
                            .lineLimit(1).minimumScaleFactor(0.8)
                    }
                    .buttonStyle(SecondaryButtonStyle())
                    PhotosPicker(selection: $coverItem, matching: .images) {
                        Label(store.bakery.coverData == nil ? "Add cover photo" : "Change cover", systemImage: "photo.on.rectangle")
                            .lineLimit(1).minimumScaleFactor(0.8)
                    }
                    .buttonStyle(SecondaryButtonStyle())
                }
                Text(store.bakery.coverData == nil
                     ? "No cover photo yet, so customers see your brand color."
                     : "Customers see this at the top of your shop page.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            formCard {
                ColorPicker("Brand color", selection: $store.bakery.brandColor, supportsOpacity: false)
            }
            formCard {
                fieldRow("Bakery name", text: $store.bakery.name, placeholder: "e.g. Cake Flavors by Indira")
                Divider()
                fieldRow("City and state", text: $store.bakery.city, placeholder: "e.g. Prosper, TX")
                Divider()
                VStack(alignment: .leading, spacing: 4) {
                    Text("Short bio").font(.caption).foregroundStyle(.secondary)
                    TextField("Custom cakes baked to order…", text: $store.bakery.bio, axis: .vertical).lineLimit(2...4)
                }
                Divider()
                VStack(alignment: .leading, spacing: 4) {
                    Text("Pickup address").font(.caption).foregroundStyle(.secondary)
                    TextField("Street, city, ZIP", text: $store.bakery.pickupAddress, axis: .vertical)
                    Text("Only shown to customers after they pay the deposit.").font(.caption2).foregroundStyle(.secondary)
                }
            }
            formCard {
                Text("Contact details customers see").font(.caption).foregroundStyle(.secondary)
                TextField("Business phone", text: $store.bakery.contactPhone).keyboardType(.phonePad)
                Divider()
                TextField("Business email", text: $store.bakery.contactEmail)
                    .keyboardType(.emailAddress).textInputAutocapitalization(.never).autocorrectionDisabled()
            }
            formCard {
                Text("Shop link").font(.caption).foregroundStyle(.secondary)
                HStack(spacing: 2) {
                    Text("crumbook.app/").foregroundStyle(.secondary)
                    TextField(Bakery.slugify(store.bakery.name).isEmpty ? "your-bakery" : Bakery.slugify(store.bakery.name),
                              text: $store.bakery.slug)
                        .textInputAutocapitalization(.never).autocorrectionDisabled()
                        .foregroundStyle(Theme.accent)
                }
                .font(.subheadline.monospaced())
                Text("Leave blank to use your bakery name.").font(.caption2).foregroundStyle(.secondary)
            }

        case .products:
            header("What you make", "Turn on what you sell and set starting prices. Customize sizes, flavors and order-form questions now or later in Settings › Products.")
            ForEach(store.products.indices, id: \.self) { i in
                let product = store.products[i]
                VStack(alignment: .leading, spacing: 10) {
                    Toggle(isOn: $store.products[i].isActive) {
                        Label(product.type.rawValue, systemImage: product.type.symbol).font(.headline)
                    }
                    if product.isActive {
                        Divider()
                        LabeledContent("Starting price per \(product.unit)") {
                            TextField("0", value: $store.products[i].basePrice, format: .currency(code: "USD"))
                                .keyboardType(.decimalPad).multilineTextAlignment(.trailing).frame(width: 100)
                        }
                        Stepper("Minimum order: \(product.minimum)", value: $store.products[i].minimum, in: 1...100)
                        Stepper("Book \(product.leadTimeDays) days ahead", value: $store.products[i].leadTimeDays, in: 1...60)
                        Text(product.optionGroups.map(\.name).joined(separator: " · ") + " options included")
                            .font(.caption).foregroundStyle(.secondary)
                        NavigationLink {
                            ProductEditorView(product: $store.products[i])
                        } label: {
                            Label("Customize sizes, flavors and order-form questions", systemImage: "slider.horizontal.3")
                                .font(.subheadline)
                        }
                    }
                }
                .card()
            }

        case .schedule:
            header("Pickup times and capacity", "Customers can only choose these times, and full days are greyed out.")
            formCard {
                Text("Pickup days").font(.caption).foregroundStyle(.secondary)
                HStack(spacing: 6) {
                    ForEach(1...7, id: \.self) { day in
                        let on = pickupDays.contains(day)
                        Button {
                            if on { pickupDays.remove(day) } else { pickupDays.insert(day) }
                        } label: {
                            Text(Calendar.current.veryShortStandaloneWeekdaySymbols[day - 1])
                                .font(.subheadline.weight(.semibold))
                                .frame(maxWidth: .infinity, minHeight: 36)
                                .foregroundStyle(on ? Color.white : Color.primary)
                                .background(on ? Theme.accent : Theme.background, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
                Divider()
                Stepper("From \(hourLabel(startHour))", value: $startHour, in: 6...(endHour - 1))
                Stepper("Until \(hourLabel(endHour))", value: $endHour, in: (startHour + 1)...22)
                Picker("Time slots", selection: $slotMinutes) {
                    Text("15 min").tag(15)
                    Text("30 min").tag(30)
                    Text("60 min").tag(60)
                }
                Stepper("Up to \(slotLimit) orders per slot", value: $slotLimit, in: 1...10)
            }
            formCard {
                Text("Most you can make in one day").font(.caption).foregroundStyle(.secondary)
                ForEach(store.products.filter(\.isActive).map(\.type), id: \.self) { type in
                    Stepper(value: Binding(
                        get: { store.dailyCapacity[type] ?? 0 },
                        set: { store.dailyCapacity[type] = $0 }),
                            in: 0...500, step: type == .cake ? 1 : 12) {
                        Text("\(type.rawValue): \(store.dailyCapacity[type] ?? 0)\(type == .cake ? " cakes" : " pieces")")
                    }
                }
            }
            formCard {
                Text("Pickup instructions").font(.caption).foregroundStyle(.secondary)
                TextField("e.g. Text when you arrive; I'll bring it to the porch", text: $store.bakery.pickupInstructions, axis: .vertical)
                    .lineLimit(2...4)
                Text("Shown to customers after booking, with the address.").font(.caption2).foregroundStyle(.secondary)
            }
            formCard {
                Text("Blocked dates and vacations").font(.caption).foregroundStyle(.secondary)
                MultiDatePicker("Blocked dates", selection: $store.blockedDates, in: Date.now...)
                    .frame(maxHeight: 360)
            }

        case .policies:
            header("Deposits and policies", "Customers accept these with a typed signature before paying. We've filled in common wording; edit it to match how you work.")
            formCard {
                Stepper("Deposit to book: \(Int(store.bakery.policies.depositPercent))%", value: $store.bakery.policies.depositPercent, in: 0...100, step: 5)
                LabeledContent("Pay in full for orders under") {
                    TextField("0", value: $store.bakery.policies.fullPayThreshold, format: .currency(code: "USD"))
                        .keyboardType(.decimalPad).multilineTextAlignment(.trailing).frame(width: 90)
                }
                Stepper("Quotes expire after \(store.bakery.policies.quoteExpiryHours) hours", value: $store.bakery.policies.quoteExpiryHours, in: 12...168, step: 12)
                Stepper("Changes lock \(store.bakery.policies.changeCutoffHours) hours before pickup", value: $store.bakery.policies.changeCutoffHours, in: 24...336, step: 24)
            }
            policyCard("Cancellation and refunds", text: $store.bakery.policies.cancellation)
            policyCard("General terms", text: $store.bakery.policies.generalTerms)
            policyCard("Pickup terms", text: $store.bakery.policies.pickupTerms)
            policyCard("Delivery terms", text: $store.bakery.policies.deliveryTerms)
            policyCard("Allergen note", text: $store.bakery.policies.allergen)
            policyCard("Design likeness", text: $store.bakery.policies.designLikeness)
            formCard {
                Toggle("Require typed-name signature", isOn: $store.bakery.policies.requireSignature)
            }

        case .taxDelivery:
            header("Sales tax, delivery and tips", "Choose what applies to your bakery.")
            VStack(alignment: .leading, spacing: 10) {
                Toggle(isOn: $store.bakery.chargesSalesTax) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Charge sales tax").font(.headline)
                        Text(store.bakery.chargesSalesTax ? "Added to every quote" : "Quotes show no sales tax")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                }
                if store.bakery.chargesSalesTax {
                    LabeledContent("Rate (%)") {
                        TextField("0", value: $store.bakery.salesTaxRate, format: .number)
                            .keyboardType(.decimalPad).multilineTextAlignment(.trailing).frame(width: 80)
                    }
                }
                Label("Many states exempt cottage-food bakery sales from sales tax, such as Texas. Leave this off unless your state or city requires it. Crumbook doesn't give tax advice.",
                      systemImage: "info.circle")
                    .font(.caption).foregroundStyle(.secondary)
            }
            .card()

            VStack(alignment: .leading, spacing: 10) {
                Toggle(isOn: $store.bakery.delivery.enabled) {
                    Text("Offer delivery").font(.headline)
                }
                if store.bakery.delivery.enabled {
                    LabeledContent("Flat delivery fee") {
                        TextField("0", value: $store.bakery.delivery.flatFee, format: .currency(code: "USD"))
                            .keyboardType(.decimalPad).multilineTextAlignment(.trailing).frame(width: 90)
                    }
                    Stepper("Within \(store.bakery.delivery.radiusMiles) miles", value: $store.bakery.delivery.radiusMiles, in: 1...50)
                    TextField("Or only these ZIP codes (comma separated)", text: $store.bakery.delivery.zipCodes)
                        .keyboardType(.numbersAndPunctuation)
                }
            }
            .card()

            VStack(alignment: .leading, spacing: 6) {
                Toggle(isOn: $store.bakery.tips.enabled) {
                    Text("Offer optional tips").font(.headline)
                }
                Text("Shown only when customers pay the balance; \"No tip\" is always an equal choice.")
                    .font(.caption).foregroundStyle(.secondary)
                if store.bakery.tips.enabled {
                    ForEach(store.bakery.tips.suggestions.indices, id: \.self) { i in
                        Stepper("Suggested: \(store.bakery.tips.suggestions[i])%", value: $store.bakery.tips.suggestions[i], in: 5...30, step: 5)
                    }
                    Toggle("Allow a custom amount", isOn: $store.bakery.tips.allowCustom)
                }
            }
            .card()

            formCard {
                Picker("Time zone", selection: $store.bakery.timeZoneID) {
                    ForEach(["America/New_York", "America/Chicago", "America/Denver", "America/Phoenix", "America/Los_Angeles", "America/Anchorage", "Pacific/Honolulu"], id: \.self) { id in
                        Text(TimeZone(identifier: id)?.localizedName(for: .generic, locale: .current) ?? id).tag(id)
                    }
                }
            }

        case .payments:
            header("How you get paid", "Show customers the ways you accept payment. You can connect cards later.")
            formCard {
                Toggle("Cash", isOn: $store.bakery.payments.acceptCash)
                Divider()
                handleRow("Zelle", placeholder: "Email or phone", text: $store.bakery.payments.zelle)
                handleRow("Venmo", placeholder: "@username", text: $store.bakery.payments.venmo)
                handleRow("PayPal", placeholder: "Email or link", text: $store.bakery.payments.paypal)
                handleRow("Cash App", placeholder: "$cashtag", text: $store.bakery.payments.cashApp)
                Divider()
                Toggle("Allow pay at pickup", isOn: $store.bakery.payments.allowPayAtPickup)
            }
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Label("Card and Apple Pay", systemImage: "creditcard").font(.headline)
                    Spacer()
                    if store.bakery.payments.stripeConnected {
                        Pill(text: "Connected", symbol: "checkmark", tint: Theme.success)
                    }
                }
                Text("Customers pay deposits online and money goes straight to your bank. Stripe charges about 2.9% + 30¢ per card payment.")
                    .font(.caption).foregroundStyle(.secondary)
                Button(store.bakery.payments.stripeConnected ? "Stripe connected" : "Connect Stripe (optional)") {
                    store.bakery.payments.stripeConnected = true
                }
                .buttonStyle(SecondaryButtonStyle())
                .disabled(store.bakery.payments.stripeConnected)
            }
            .card()

        case .reminders:
            header("Customer reminders", "Sent automatically by email with a link to the order. You get a push alert when the customer acts.")
            formCard {
                Toggle("Quote about to expire", isOn: $store.bakery.reminders.quoteExpiring)
                Toggle("Deposit due", isOn: $store.bakery.reminders.depositDue)
                Toggle("Design approval due", isOn: $store.bakery.reminders.designApprovalDue)
                Toggle("Balance due", isOn: $store.bakery.reminders.balanceDue)
                Toggle("Pickup or delivery coming up", isOn: $store.bakery.reminders.pickupTomorrow)
            }
            formCard {
                Text("When to send").font(.caption).foregroundStyle(.secondary)
                Stepper("Quote expiring: \(store.bakery.reminders.quoteExpiringHoursBefore) h before", value: $store.bakery.reminders.quoteExpiringHoursBefore, in: 2...48, step: 2)
                Stepper("Balance due: \(store.bakery.reminders.balanceDueDaysBefore) days before", value: $store.bakery.reminders.balanceDueDaysBefore, in: 0...14)
                Stepper("Pickup: \(store.bakery.reminders.pickupHoursBefore) h before", value: $store.bakery.reminders.pickupHoursBefore, in: 2...72, step: 2)
                Divider()
                Stepper("Quiet after \(hourLabel(store.bakery.reminders.quietStartHour))", value: $store.bakery.reminders.quietStartHour, in: 18...23)
                Stepper("Resume at \(hourLabel(store.bakery.reminders.quietEndHour))", value: $store.bakery.reminders.quietEndHour, in: 6...11)
            }

        case .social:
            header("Show your recent work", "Customers see these as buttons on your shop page. Enter a handle or paste a link.")
            formCard {
                handleRow("Instagram", placeholder: "@yourbakery", text: $store.bakery.instagram)
                handleRow("Facebook", placeholder: "Page name or link", text: $store.bakery.facebook)
                handleRow("YouTube", placeholder: "@yourchannel", text: $store.bakery.youtube)
            }
            SocialLinksView(links: store.bakery.socialLinks)

        case .done:
            VStack(spacing: 16) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 54))
                    .foregroundStyle(Theme.success)
                    .padding(.top, 20)
                Text("Your shop is ready").font(.title.weight(.bold))
                Text("Share this link in your Instagram and Facebook bio, or print the QR code.")
                    .multilineTextAlignment(.center).foregroundStyle(.secondary)
                let url = "https://crumbook.app/" + (store.bakery.slug.isEmpty ? Bakery.slugify(store.bakery.name) : store.bakery.slug)
                Image(uiImage: QRCode.image(for: url))
                    .interpolation(.none).resizable().scaledToFit()
                    .frame(width: 170, height: 170)
                    .padding(10)
                    .background(Color.white, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                Text(url.replacingOccurrences(of: "https://", with: ""))
                    .font(.subheadline.monospaced()).foregroundStyle(Theme.accent)
                HStack(spacing: 10) {
                    Button { UIPasteboard.general.string = url } label: { Label("Copy link", systemImage: "doc.on.doc") }
                        .buttonStyle(SecondaryButtonStyle())
                    ShareLink(item: URL(string: url) ?? URL(fileURLWithPath: "/")) { Label("Share", systemImage: "square.and.arrow.up") }
                        .buttonStyle(SecondaryButtonStyle())
                }
            }
            .frame(maxWidth: .infinity)
        }
    }

    // MARK: Helpers

    private func go(_ delta: Int) {
        if step == .bakery && delta > 0 {
            let source = store.bakery.slug.trimmingCharacters(in: .whitespaces).isEmpty ? store.bakery.name : store.bakery.slug
            store.bakery.slug = Bakery.slugify(source)
        }
        if step == .schedule && delta > 0 { writeSchedule() }
        if step == .done {
            store.finishSetup()
            return
        }
        let next = step.rawValue + delta
        if let newStep = Step(rawValue: next) {
            withAnimation(.easeInOut(duration: 0.2)) { step = newStep }
        }
    }

    private func writeSchedule() {
        store.pickupWindows = pickupDays.sorted().map { day in
            PickupWindow(weekday: day, startHour: startHour, endHour: endHour, slotMinutes: slotMinutes, slotLimit: slotLimit)
        }
    }

    @MainActor
    private func loadImage(_ item: PhotosPickerItem?, isLogo: Bool) async {
        guard let data = try? await item?.loadTransferable(type: Data.self) else { return }
        if isLogo { store.bakery.logoData = data } else { store.bakery.coverData = data }
    }

    private func hourLabel(_ hour: Int) -> String {
        (Calendar.current.date(bySettingHour: hour, minute: 0, second: 0, of: .now) ?? .now).timeOnly
    }

    private func welcomeRow(_ symbol: String, _ text: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol).foregroundStyle(Theme.accent).frame(width: 24)
            Text(text).font(.subheadline)
        }
    }

    private func formCard<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) { content() }.card()
    }

    private func fieldRow(_ title: String, text: Binding<String>, placeholder: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.caption).foregroundStyle(.secondary)
            TextField(placeholder, text: text)
        }
    }

    private func handleRow(_ title: String, placeholder: String, text: Binding<String>) -> some View {
        LabeledContent(title) {
            TextField(placeholder, text: text)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .multilineTextAlignment(.trailing)
        }
    }

    private func policyCard(_ title: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.caption).foregroundStyle(.secondary)
            TextField(title, text: text, axis: .vertical).lineLimit(2...6).font(.subheadline)
        }
        .card()
    }
}

#Preview {
    let store = BakeryStore()
    store.startNewBakery(email: "new@baker.com")
    return BakerSetupView().environment(store)
}
