import SwiftUI

/// B-04: request inbox. Accept (build a quote), decline with a reason, or ask a question.
struct RequestsView: View {
    @Environment(BakeryStore.self) private var store

    var body: some View {
        NavigationStack {
            Group {
                if store.newRequests.isEmpty {
                    ContentUnavailableView("No new requests",
                                           systemImage: "tray",
                                           description: Text("Share your shop link so customers can send requests."))
                } else {
                    List {
                        Section {
                            ForEach(store.newRequests) { order in
                                NavigationLink(value: order.id) { OrderRow(order: order) }
                            }
                        } footer: {
                            Text("Requests don't hold a date until the customer pays the deposit.")
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("Requests")
            .navigationDestination(for: Order.ID.self) { id in
                RequestDetailView(orderID: id)
            }
        }
    }
}

struct RequestDetailView: View {
    @Environment(BakeryStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let orderID: Order.ID

    @State private var showDecline = false
    @State private var declineReason = ""
    @State private var showQuote = false
    @State private var showChat = false
    @State private var showText = false

    private var order: Order { store.orders.first { $0.id == orderID } ?? .placeholder }
    private var inspiration: [DesignAsset] { order.design.filter { $0.kind == .inspiration } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                customerCard
                requestCard
                if !order.answers.isEmpty { answersCard }
                if !inspiration.isEmpty { inspirationCard }
                capacityCard
                actions
            }
            .padding()
        }
        .background(Theme.background)
        .navigationTitle("Request #\(order.number)")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showQuote) { QuoteBuilderView(orderID: orderID) }
        .sheet(isPresented: $showChat) { NavigationStack { ChatView(orderID: orderID) } }
        .sheet(isPresented: $showText) { TextCustomerView(orderID: orderID, initialTemplate: .blank) }
        .alert("Decline this request?", isPresented: $showDecline) {
            TextField("Reason (shared with the customer)", text: $declineReason)
            Button("Decline", role: .destructive) {
                store.decline(orderID, reason: declineReason)
                dismiss()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("The customer gets a polite message with your reason.")
        }
    }

    private var customerCard: some View {
        HStack(spacing: 12) {
            InitialsAvatar(name: order.customer.name, size: 48)
            VStack(alignment: .leading, spacing: 3) {
                Text(order.customer.name).font(.headline)
                Text(order.customer.phone).font(.subheadline).foregroundStyle(.secondary)
                Text(order.customer.email).font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer()
            Button { showText = true } label: {
                Image(systemName: "message")
                    .font(.body.weight(.semibold))
                    .frame(width: 40, height: 40)
                    .background(Theme.accentSoft, in: Circle())
            }
            .accessibilityLabel("Text customer")
        }
        .card()
    }

    private var requestCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionTitle(title: "Request")
            ForEach(order.items) { item in
                VStack(alignment: .leading, spacing: 4) {
                    Label("\(item.quantity) × \(item.name)", systemImage: item.productType.symbol)
                        .font(.subheadline.weight(.semibold))
                    if !item.options.isEmpty {
                        Text(item.options.joined(separator: " · "))
                            .font(.subheadline).foregroundStyle(.secondary)
                    }
                }
            }
            Divider()
            KeyValueRow(key: order.fulfillment.rawValue, value: order.slotStart.dayAndTime)
            if order.servings > 0 { KeyValueRow(key: "Guests", value: "\(order.servings)") }
            if !order.inscription.isEmpty { KeyValueRow(key: "Inscription", value: "“\(order.inscription)”") }
            KeyValueRow(key: "Allergies", value: order.allergies.isEmpty ? "None given" : order.allergies)
            if !order.notes.isEmpty {
                Text(order.notes).font(.subheadline).padding(.top, 4)
            }
        }
        .card()
    }

    private var answersCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionTitle(title: "Your questions")
            ForEach(order.answers) { a in
                VStack(alignment: .leading, spacing: 2) {
                    Text(a.question).font(.caption).foregroundStyle(.secondary)
                    Text(a.answer).font(.subheadline)
                }
            }
        }
        .card()
    }

    private var inspirationCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionTitle(title: "Inspiration photos", trailing: "\(inspiration.count)")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(inspiration) { asset in
                        VStack(alignment: .leading, spacing: 4) {
                            PhotoTile(data: asset.imageData, hue: asset.placeholderHue).frame(width: 120)
                            Text(asset.note).font(.caption).foregroundStyle(.secondary).lineLimit(2).frame(width: 120, alignment: .leading)
                        }
                    }
                }
            }
        }
        .card()
    }

    private var capacityCard: some View {
        let type = order.mainType
        let used = store.capacityUsed(type, on: order.slotStart)
        let limit = store.dailyCapacity[type] ?? 0
        return HStack(spacing: 12) {
            Image(systemName: used < limit ? "checkmark.circle" : "exclamationmark.triangle")
                .font(.title3)
                .foregroundStyle(used < limit ? Theme.success : Theme.warning)
            VStack(alignment: .leading, spacing: 2) {
                Text(used < limit ? "You have room that day" : "That day is at capacity")
                    .font(.subheadline.weight(.semibold))
                Text("\(type.rawValue): \(used) of \(limit) booked on \(order.slotStart.shortDay)")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
        .card()
    }

    private var actions: some View {
        VStack(spacing: 10) {
            Button { showQuote = true } label: { Label("Build quote", systemImage: "doc.text") }
                .buttonStyle(PrimaryButtonStyle())
            HStack(spacing: 10) {
                Button { showChat = true } label: { Label("Ask a question", systemImage: "bubble.left") }
                    .buttonStyle(SecondaryButtonStyle())
                Button(role: .destructive) { showDecline = true } label: { Label("Decline", systemImage: "xmark") }
                    .buttonStyle(SecondaryButtonStyle())
            }
        }
        .padding(.top, 4)
    }
}

#Preview {
    let store = BakeryStore()
    return NavigationStack { RequestDetailView(orderID: store.newRequests[0].id) }.environment(store)
}
