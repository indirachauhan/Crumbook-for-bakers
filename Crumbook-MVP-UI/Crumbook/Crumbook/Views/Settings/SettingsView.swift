import SwiftUI
import PhotosUI

struct SettingsView: View {
    @Environment(BakeryStore.self) private var store
    @State private var showShare = false
    @State private var showPaywall = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    NavigationLink { BrandingView() } label: {
                        HStack(spacing: 12) {
                            PhotoTile(data: store.bakery.logoData, hue: 0.9, symbol: "birthday.cake").frame(width: 44, height: 44)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(store.bakery.name).font(.headline)
                                Text("Profile and shop branding").font(.caption).foregroundStyle(.secondary)
                            }
                        }
                    }
                    Button { showShare = true } label: { row("Shop link, QR code and quick replies", symbol: "qrcode") }
                        .foregroundStyle(.primary)
                }

                Section("Menu and schedule") {
                    NavigationLink { ProductsView() } label: { row("Products and order form", symbol: "birthday.cake") }
                    NavigationLink { AvailabilityView() } label: { row("Availability and capacity", symbol: "calendar.badge.clock") }
                    NavigationLink { DeliverySettingsView() } label: { row("Delivery", symbol: "car") }
                }

                Section("Money") {
                    NavigationLink { PaymentMethodsView() } label: { row("Payment methods", symbol: "creditcard") }
                    NavigationLink { TipsSettingsView() } label: { row("Tips", symbol: "heart") }
                    NavigationLink { TaxSettingsView() } label: {
                        HStack {
                            row("Sales tax and time zone", symbol: "percent")
                            Spacer()
                            Text(store.bakery.chargesSalesTax ? "\(store.bakery.salesTaxRate.formatted())%" : "Off")
                                .foregroundStyle(.secondary)
                        }
                    }
                    NavigationLink { PoliciesView() } label: { row("Deposits, policies and terms", symbol: "doc.text") }
                }

                Section("Customers") {
                    NavigationLink { RemindersView() } label: { row("Automatic reminders", symbol: "bell") }
                    NavigationLink { AnnouncementsView() } label: { row("Announcements", symbol: "megaphone") }
                }

                Section("Data and plan") {
                    NavigationLink { ExportView() } label: { row("Export data", symbol: "square.and.arrow.up") }
                    Button { showPaywall = true } label: {
                        HStack {
                            row("Crumbook Pro", symbol: "star")
                            Spacer()
                            Text(store.isPro ? "Active" : "Upgrade").foregroundStyle(Theme.accent)
                        }
                    }
                    .foregroundStyle(.primary)
                }

                Section {
                    Button("Sign out", role: .destructive) { store.isSignedIn = false }
                } footer: {
                    Text("Crumbook 1.0 · Help: support@crumbook.app")
                }
            }
            .navigationTitle("Settings")
            .sheet(isPresented: $showShare) { ShareShopView() }
            .sheet(isPresented: $showPaywall) { PaywallView() }
        }
    }

    private func row(_ title: String, symbol: String) -> some View {
        Label {
            Text(title)
        } icon: {
            Image(systemName: symbol).foregroundStyle(Theme.accent)
        }
    }
}

// MARK: - B-01, B-26 Profile and branding

struct BrandingView: View {
    @Environment(BakeryStore.self) private var store
    @State private var logoItem: PhotosPickerItem?
    @State private var coverItem: PhotosPickerItem?

    var body: some View {
        @Bindable var store = store
        Form {
            Section {
                shopPreview
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
            } header: {
                Text("Preview of your shop page")
            }

            Section("Images and color") {
                PhotosPicker(selection: $logoItem, matching: .images) { Label("Choose logo", systemImage: "person.crop.square") }
                PhotosPicker(selection: $coverItem, matching: .images) { Label("Choose cover photo", systemImage: "photo") }
                ColorPicker("Brand color", selection: $store.bakery.brandColor, supportsOpacity: false)
            }

            Section("About") {
                TextField("Bakery name", text: $store.bakery.name)
                TextField("Short bio", text: $store.bakery.bio, axis: .vertical).lineLimit(2...4)
                TextField("City", text: $store.bakery.city)
                LabeledContent("Shop link") {
                    TextField("your-bakery", text: $store.bakery.slug)
                        .textInputAutocapitalization(.never)
                        .multilineTextAlignment(.trailing)
                        .foregroundStyle(Theme.accent)
                }
            }

            Section {
                TextField("Pickup address", text: $store.bakery.pickupAddress, axis: .vertical)
                TextField("Pickup instructions, e.g. text when you arrive", text: $store.bakery.pickupInstructions, axis: .vertical)
            } header: {
                Text("Pickup")
            } footer: {
                Text("Only shown to customers after they pay the deposit.")
            }

            Section {
                TextField("Business phone", text: $store.bakery.contactPhone).keyboardType(.phonePad)
                TextField("Business email", text: $store.bakery.contactEmail)
                    .keyboardType(.emailAddress).textInputAutocapitalization(.never)
            } header: {
                Text("Contact details")
            } footer: {
                Text("Shown on your shop page and order pages so customers can reach you.")
            }

            Section {
                socialField("Instagram", symbol: SocialNetwork.instagram.symbol, placeholder: "@yourbakery", text: $store.bakery.instagram)
                socialField("Facebook", symbol: SocialNetwork.facebook.symbol, placeholder: "Page name or link", text: $store.bakery.facebook)
                socialField("YouTube", symbol: SocialNetwork.youtube.symbol, placeholder: "@yourchannel", text: $store.bakery.youtube)
            } header: {
                Text("Recent work on social media")
            } footer: {
                Text("Shown as buttons on your shop page so customers can see your latest cakes. Enter a handle or paste the full link.")
            }
        }
        .navigationTitle("Profile and branding")
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: logoItem) { _, item in
            Task { await loadImage(item, isLogo: true) }
        }
        .onChange(of: coverItem) { _, item in
            Task { await loadImage(item, isLogo: false) }
        }
    }

    private func socialField(_ title: String, symbol: String, placeholder: String, text: Binding<String>) -> some View {
        LabeledContent {
            TextField(placeholder, text: text)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .keyboardType(.URL)
                .multilineTextAlignment(.trailing)
        } label: {
            Label(title, systemImage: symbol)
        }
    }

    @MainActor
    private func loadImage(_ item: PhotosPickerItem?, isLogo: Bool) async {
        guard let data = try? await item?.loadTransferable(type: Data.self) else { return }
        if isLogo { store.bakery.logoData = data } else { store.bakery.coverData = data }
    }

    private var shopPreview: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .bottomLeading) {
                Group {
                    if let data = store.bakery.coverData, let image = UIImage(data: data) {
                        Image(uiImage: image).resizable().scaledToFill()
                    } else {
                        LinearGradient(colors: [store.bakery.brandColor.opacity(0.85), store.bakery.brandColor.opacity(0.55)],
                                       startPoint: .topLeading, endPoint: .bottomTrailing)
                    }
                }
                .frame(height: 120)
                .clipped()
                PhotoTile(data: store.bakery.logoData, hue: 0.9, symbol: "birthday.cake")
                    .frame(width: 64, height: 64)
                    .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(.white, lineWidth: 3))
                    .offset(x: 16, y: 32)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(store.bakery.name).font(.headline)
                Text(store.bakery.bio).font(.caption).foregroundStyle(.secondary)
                SocialLinksView(links: store.bakery.socialLinks).padding(.top, 4)
                Text("Request a cake")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12).padding(.vertical, 6)
                    .background(store.bakery.brandColor, in: Capsule())
                    .padding(.top, 6)
            }
            .padding(.horizontal, 16)
            .padding(.top, 40)
            .padding(.bottom, 16)
        }
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: Theme.corner, style: .continuous))
    }
}

// MARK: - B-30 Policies and terms

struct PoliciesView: View {
    @Environment(BakeryStore.self) private var store

    var body: some View {
        @Bindable var store = store
        Form {
            Section("Deposits and timing") {
                Stepper("Deposit: \(Int(store.bakery.policies.depositPercent))%", value: $store.bakery.policies.depositPercent, in: 0...100, step: 5)
                LabeledContent("Pay in full under") {
                    TextField("0", value: $store.bakery.policies.fullPayThreshold, format: .currency(code: "USD"))
                        .keyboardType(.decimalPad).multilineTextAlignment(.trailing)
                }
                Stepper("Quotes expire after \(store.bakery.policies.quoteExpiryHours) h", value: $store.bakery.policies.quoteExpiryHours, in: 12...168, step: 12)
                Stepper("Changes lock \(store.bakery.policies.changeCutoffHours) h before pickup", value: $store.bakery.policies.changeCutoffHours, in: 24...336, step: 24)
            }
            termsSection("Cancellation and refunds", text: $store.bakery.policies.cancellation)
            termsSection("General terms", text: $store.bakery.policies.generalTerms)
            termsSection("Pickup terms", text: $store.bakery.policies.pickupTerms)
            termsSection("Delivery terms", text: $store.bakery.policies.deliveryTerms)
            termsSection("Allergen disclaimer", text: $store.bakery.policies.allergen)
            termsSection("Design likeness", text: $store.bakery.policies.designLikeness)
            Section {
                Toggle("Require typed-name signature", isOn: $store.bakery.policies.requireSignature)
            } footer: {
                Text("Customers accept these terms, with their typed name and a timestamp, before paying. The record is kept on the order.")
            }
        }
        .navigationTitle("Policies and terms")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func termsSection(_ title: String, text: Binding<String>) -> some View {
        Section(title) {
            TextField(title, text: text, axis: .vertical).lineLimit(3...8)
        }
    }
}

// MARK: - B-10 Payment methods

struct PaymentMethodsView: View {
    @Environment(BakeryStore.self) private var store

    var body: some View {
        @Bindable var store = store
        Form {
            Section {
                HStack {
                    Label("Card and Apple Pay", systemImage: "creditcard")
                    Spacer()
                    if store.bakery.payments.stripeConnected {
                        Pill(text: "Connected", symbol: "checkmark", tint: Theme.success)
                    }
                }
                Button(store.bakery.payments.stripeConnected ? "Manage Stripe account" : "Connect Stripe") {
                    store.bakery.payments.stripeConnected.toggle()
                }
            } header: {
                Text("Online payments")
            } footer: {
                Text("Customers pay deposits and balances from their order link. Stripe charges about 2.9% + 30¢ per card payment; money goes straight to your bank.")
            }

            Section {
                Toggle("Cash", isOn: $store.bakery.payments.acceptCash)
                handleField("Zelle email or phone", text: $store.bakery.payments.zelle)
                handleField("Venmo @username", text: $store.bakery.payments.venmo)
                handleField("PayPal email or link", text: $store.bakery.payments.paypal)
                handleField("Cash App $cashtag", text: $store.bakery.payments.cashApp)
            } header: {
                Text("Offline payments")
            } footer: {
                Text("Shown on quotes. The customer taps “I've sent it” and you confirm when the money arrives.")
            }

            Section {
                Toggle("Allow pay at pickup", isOn: $store.bakery.payments.allowPayAtPickup)
            }
        }
        .navigationTitle("Payment methods")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func handleField(_ placeholder: String, text: Binding<String>) -> some View {
        TextField(placeholder, text: text).textInputAutocapitalization(.never).autocorrectionDisabled()
    }
}

// MARK: - B-24 Tips

struct TipsSettingsView: View {
    @Environment(BakeryStore.self) private var store

    var body: some View {
        @Bindable var store = store
        Form {
            Section {
                Toggle("Offer optional tips", isOn: $store.bakery.tips.enabled)
            } footer: {
                Text("Customers see tip choices only when paying the balance. “No tip” is always an equal choice, and tips go 100% to you.")
            }
            if store.bakery.tips.enabled {
                Section("Suggested amounts") {
                    ForEach(store.bakery.tips.suggestions.indices, id: \.self) { i in
                        Stepper("\(store.bakery.tips.suggestions[i])%", value: $store.bakery.tips.suggestions[i], in: 5...30, step: 5)
                    }
                    Toggle("Allow a custom amount", isOn: $store.bakery.tips.allowCustom)
                }
            }
        }
        .navigationTitle("Tips")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - B-23 Delivery

struct DeliverySettingsView: View {
    @Environment(BakeryStore.self) private var store

    var body: some View {
        @Bindable var store = store
        Form {
            Section {
                Toggle("Offer delivery", isOn: $store.bakery.delivery.enabled)
            } footer: {
                Text("Delivery uses one flat fee and the same time slots and daily capacity as pickup.")
            }
            if store.bakery.delivery.enabled {
                Section("Fee and area") {
                    LabeledContent("Flat fee") {
                        TextField("0", value: $store.bakery.delivery.flatFee, format: .currency(code: "USD"))
                            .keyboardType(.decimalPad).multilineTextAlignment(.trailing)
                    }
                    Stepper("Within \(store.bakery.delivery.radiusMiles) miles", value: $store.bakery.delivery.radiusMiles, in: 1...50)
                    TextField("Or only these ZIP codes (comma separated)", text: $store.bakery.delivery.zipCodes)
                        .keyboardType(.numbersAndPunctuation)
                }
            }
        }
        .navigationTitle("Delivery")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - B-25 Tax and time zone

struct TaxSettingsView: View {
    @Environment(BakeryStore.self) private var store
    private let zones = ["America/New_York", "America/Chicago", "America/Denver", "America/Phoenix",
                         "America/Los_Angeles", "America/Anchorage", "Pacific/Honolulu"]

    var body: some View {
        @Bindable var store = store
        Form {
            Section {
                Toggle("Charge sales tax", isOn: $store.bakery.chargesSalesTax)
                if store.bakery.chargesSalesTax {
                    LabeledContent("Sales tax rate (%)") {
                        TextField("0", value: $store.bakery.salesTaxRate, format: .number)
                            .keyboardType(.decimalPad).multilineTextAlignment(.trailing)
                    }
                }
            } footer: {
                Text(store.bakery.chargesSalesTax
                     ? "Added to every new quote. Use your combined state and local rate."
                     : "Off: quotes show no sales tax. Many states exempt cottage-food bakery sales, such as Texas. Check your state's rules; Crumbook doesn't give tax advice.")
            }
            Section {
                Picker("Time zone", selection: $store.bakery.timeZoneID) {
                    ForEach(zones, id: \.self) { id in
                        Text(TimeZone(identifier: id)?.localizedName(for: .generic, locale: .current) ?? id).tag(id)
                    }
                }
                LabeledContent("Currency", value: "US dollar (USD)")
            } footer: {
                Text("US only for now. Other countries and currencies arrive in a later version.")
            }
        }
        .navigationTitle("Sales tax and time zone")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - B-14 Reminders

struct RemindersView: View {
    @Environment(BakeryStore.self) private var store

    var body: some View {
        @Bindable var store = store
        Form {
            Section {
                Toggle("Quote about to expire", isOn: $store.bakery.reminders.quoteExpiring)
                Toggle("Deposit due", isOn: $store.bakery.reminders.depositDue)
                Toggle("Design approval due", isOn: $store.bakery.reminders.designApprovalDue)
                Toggle("Balance due", isOn: $store.bakery.reminders.balanceDue)
                Toggle("Pickup or delivery tomorrow", isOn: $store.bakery.reminders.pickupTomorrow)
            } header: {
                Text("Send automatically to customers")
            } footer: {
                Text("Sent by email with a link to the order page. You get a push alert when the customer acts. To text a customer, use Text on the order; it sends from your own phone.")
            }
            Section("When to send") {
                Stepper("Quote expiring: \(store.bakery.reminders.quoteExpiringHoursBefore) h before", value: $store.bakery.reminders.quoteExpiringHoursBefore, in: 2...48, step: 2)
                Stepper("Balance due: \(store.bakery.reminders.balanceDueDaysBefore) days before", value: $store.bakery.reminders.balanceDueDaysBefore, in: 0...14)
                Stepper("Pickup: \(store.bakery.reminders.pickupHoursBefore) h before", value: $store.bakery.reminders.pickupHoursBefore, in: 2...72, step: 2)
            }
            Section("Quiet hours") {
                Stepper("No reminders after \(hour(store.bakery.reminders.quietStartHour))", value: $store.bakery.reminders.quietStartHour, in: 18...23)
                Stepper("Resume at \(hour(store.bakery.reminders.quietEndHour))", value: $store.bakery.reminders.quietEndHour, in: 6...11)
            }
        }
        .navigationTitle("Automatic reminders")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func hour(_ h: Int) -> String {
        (Calendar.current.date(bySettingHour: h, minute: 0, second: 0, of: .now) ?? .now).timeOnly
    }
}

// MARK: - B-36 Announcements

struct AnnouncementsView: View {
    @Environment(BakeryStore.self) private var store
    @State private var subject = ""
    @State private var message = ""
    @State private var sent = false

    var body: some View {
        Form {
            Section {
                LabeledContent("Opted-in customers", value: "\(store.optedInCustomers.count)")
            } footer: {
                Text("Only customers who opted in at checkout receive announcements. Sent by email; in-app with push once the customer app launches.")
            }
            Section("New announcement") {
                TextField("Subject, e.g. Holiday dates are open", text: $subject)
                TextField("Message", text: $message, axis: .vertical).lineLimit(4...10)
                Button {
                    store.sendAnnouncement(subject: subject, body: message)
                    subject = ""; message = ""; sent = true
                } label: {
                    Label("Send by email", systemImage: "paperplane")
                }
                .disabled(subject.isEmpty || message.isEmpty || store.optedInCustomers.isEmpty)
            }
            if !store.announcements.isEmpty {
                Section("Sent") {
                    ForEach(store.announcements) { a in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(a.subject).font(.subheadline.weight(.semibold))
                            Text("\(a.sentAt.shortDay) · \(a.recipients) customers").font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
        .navigationTitle("Announcements")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Announcement sent", isPresented: $sent) { Button("OK") {} }
    }
}

// MARK: - B-21 Export

struct ExportView: View {
    @Environment(BakeryStore.self) private var store

    var body: some View {
        Form {
            Section {
                ForEach(ExportKind.allCases) { kind in
                    ShareLink(item: store.exportCSV(kind)) {
                        Label("\(kind.rawValue) (CSV)", systemImage: "tablecells")
                    }
                }
                Button {
                    // Hook: build a zip of design photos from storage and share it.
                } label: {
                    Label("Photo archive (ZIP)", systemImage: "photo.stack")
                }
            } footer: {
                Text("Your data is yours. Export any time, even on the free plan.")
            }
        }
        .navigationTitle("Export data")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Pro subscription (RevenueCat + Apple in-app purchase)

struct PaywallView: View {
    @Environment(BakeryStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var yearly = true

    private let features: [(symbol: String, title: String, detail: String)] = [
        ("infinity", "Unlimited orders", "Free plan includes 5 orders a month"),
        ("creditcard", "Online deposits and balances", "Card and Apple Pay through Stripe"),
        ("photo.on.rectangle.angled", "Design board and sign-off", "Fewer “it didn't look like the photo” moments"),
        ("bell.badge", "Automatic reminders", "Deposits, approvals, balances, pickups"),
        ("calendar.badge.clock", "Capacity rules", "Never double-book a Saturday again")
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Crumbook Pro").font(.largeTitle.weight(.bold))
                        Text("Everything you need to run custom orders.").foregroundStyle(.secondary)
                    }
                    VStack(alignment: .leading, spacing: 14) {
                        ForEach(features, id: \.title) { feature in
                            HStack(alignment: .top, spacing: 12) {
                                Image(systemName: feature.symbol).foregroundStyle(Theme.accent).frame(width: 28)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(feature.title).font(.subheadline.weight(.semibold))
                                    Text(feature.detail).font(.caption).foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                    .card()
                    VStack(spacing: 10) {
                        planOption(title: "Yearly", price: "$119 / year", note: "2 months free", isYearly: true)
                        planOption(title: "Monthly", price: "$12.99 / month", note: nil, isYearly: false)
                    }
                    Button(store.isPro ? "You're on Pro" : "Start Pro") {
                        store.isPro = true
                        dismiss()
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(store.isPro)
                    HStack {
                        Button("Restore purchases") {}
                        Spacer()
                        Button("Terms") {}
                        Button("Privacy") {}.padding(.leading, 12)
                    }
                    .font(.footnote)
                    Text("Billed through your Apple ID. Renews automatically; cancel any time in Settings.")
                        .font(.caption2).foregroundStyle(.secondary)
                }
                .padding(24)
            }
            .background(Theme.background)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Close") { dismiss() } } }
        }
    }

    private func planOption(title: String, price: String, note: String?, isYearly: Bool) -> some View {
        Button { yearly = isYearly } label: {
            HStack {
                Image(systemName: yearly == isYearly ? "largecircle.fill.circle" : "circle")
                    .foregroundStyle(Theme.accent)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.subheadline.weight(.semibold))
                    Text(price).font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                if let note { Pill(text: note, tint: Theme.success) }
            }
            .padding(14)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(yearly == isYearly ? Theme.accent : Theme.hairline, lineWidth: yearly == isYearly ? 1.5 : 0.5))
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    SettingsView().environment(BakeryStore())
}
