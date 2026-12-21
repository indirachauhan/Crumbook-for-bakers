import SwiftUI

/// Home screen: today's pickups, new requests, money summary and quick actions.
struct DashboardView: View {
    @Environment(BakeryStore.self) private var store
    @State private var showNewOrder = false
    @State private var showShare = false
    @State private var showAnnouncement = false

    private var todays: [Order] { store.schedule(on: .now).filter { $0.status.isActive } }
    private var viewedQuotes: [Order] { store.orders.filter { $0.status == .quoted && $0.quote?.viewedAt != nil } }
    private var awaitingDesign: [Order] { store.orders.filter { $0.status == .booked && $0.designSignOffRequested } }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    header

                    // Money and requests at a glance: one compact row of four.
                    HStack(spacing: 8) {
                        CompactMetric(title: "Paid", value: store.revenueThisMonth.money,
                                      symbol: "chart.line.uptrend.xyaxis", tint: Theme.success,
                                      accessibilityTitle: "Paid this month")
                        CompactMetric(title: "Due", value: store.balancesOutstanding.money,
                                      symbol: "clock.badge.exclamationmark", tint: Theme.warning,
                                      accessibilityTitle: "Balances due")
                        CompactMetric(title: "Deposits", value: store.depositsHeld.money,
                                      symbol: "lock", tint: Theme.info,
                                      accessibilityTitle: "Deposits held")
                        CompactMetric(title: "Requests", value: "\(store.newRequests.count)",
                                      symbol: "tray.and.arrow.down", tint: Theme.accent,
                                      accessibilityTitle: "New requests")
                    }

                    quickActions

                    if store.checklistRemaining > 0 { checklistCard }

                    VStack(alignment: .leading, spacing: 12) {
                        SectionTitle(title: "Today", trailing: Date.now.shortDay)
                        if todays.isEmpty {
                            Text("No pickups or deliveries today.")
                                .font(.subheadline).foregroundStyle(.secondary)
                                .card()
                        } else {
                            VStack(spacing: 0) {
                                ForEach(todays) { order in
                                    NavigationLink(value: order.id) {
                                        OrderRow(order: order).contentShape(Rectangle())
                                    }
                                    .buttonStyle(.plain)
                                    if order.id != todays.last?.id { Divider().padding(.leading, 52) }
                                }
                            }
                            .card()
                        }
                    }

                    if !store.newRequests.isEmpty {
                        orderGroup(title: "Needs a quote", orders: store.newRequests)
                    }
                    if !viewedQuotes.isEmpty {
                        orderGroup(title: "Quotes viewed, not yet accepted", orders: viewedQuotes)
                    }
                    if !awaitingDesign.isEmpty {
                        orderGroup(title: "Waiting for design approval", orders: awaitingDesign)
                    }
                }
                .padding()
            }
            .background(Theme.background)
            .navigationTitle("Today")
            .navigationDestination(for: Order.ID.self) { id in
                OrderDetailView(orderID: id)
            }
            .sheet(isPresented: $showNewOrder) { NewOrderView() }
            .sheet(isPresented: $showShare) { ShareShopView() }
            .sheet(isPresented: $showAnnouncement) { NavigationStack { AnnouncementsView() } }
        }
    }

    /// Shop banner, as on the shop page: cover photo (or brand-color gradient) with the logo
    /// overlapping its bottom edge; bakery name and city beside the logo; plan badge on the banner.
    private var header: some View {
        let logoSize: CGFloat = 64
        return VStack(alignment: .leading, spacing: 0) {
            ShopCoverHeader(coverData: store.bakery.coverData,
                            logoData: store.bakery.logoData,
                            brandColor: store.bakery.brandColor,
                            coverHeight: 112,
                            logoSize: logoSize,
                            coverCornerRadius: Theme.corner)
                .overlay(alignment: .topTrailing) { planBadge.padding(10) }
            VStack(alignment: .leading, spacing: 1) {
                Text(store.bakery.name).font(.title3.weight(.bold)).lineLimit(1).minimumScaleFactor(0.75)
                Text(store.bakery.city).font(.subheadline).foregroundStyle(.secondary).lineLimit(1)
            }
            // Sits beside the half of the logo that hangs below the banner.
            .padding(.leading, 16 + logoSize + 12)
            .padding(.top, -(logoSize / 2) + 4)
        }
        .accessibilityElement(children: .combine)
    }

    private var planBadge: some View {
        Label(store.isPro ? "Pro" : "Free plan", systemImage: store.isPro ? "star.fill" : "leaf")
            .labelStyle(.titleAndIcon)
            .font(.caption.weight(.semibold))
            .foregroundStyle(.primary)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(.regularMaterial, in: Capsule())
    }

    /// B-41: finish-setting-up checklist, shown until every item is done.
    private var checklistCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionTitle(title: "Finish setting up",
                         trailing: "\(store.setupChecklist.count - store.checklistRemaining) of \(store.setupChecklist.count)")
            ProgressView(value: Double(store.setupChecklist.count - store.checklistRemaining),
                         total: Double(store.setupChecklist.count))
                .tint(Theme.accent)
            ForEach(store.setupChecklist) { item in
                if item.id == "share" {
                    Button { showShare = true } label: { checklistRow(item) }
                        .buttonStyle(.plain)
                        .disabled(item.done)
                } else {
                    NavigationLink { destination(for: item.id) } label: { checklistRow(item) }
                        .buttonStyle(.plain)
                        .disabled(item.done)
                }
            }
        }
        .card()
    }

    private func checklistRow(_ item: BakeryStore.ChecklistItem) -> some View {
                    HStack(spacing: 10) {
                        Image(systemName: item.done ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(item.done ? Theme.success : Theme.hairline)
                        Text(item.title)
                            .font(.subheadline)
                            .strikethrough(item.done)
                            .foregroundStyle(item.done ? Color.secondary : Color.primary)
                        Spacer()
                        if !item.done {
                            Image(systemName: "chevron.right").font(.caption).foregroundStyle(.tertiary)
                        }
                    }
                    .contentShape(Rectangle())
    }

    @ViewBuilder
    private func destination(for id: String) -> some View {
        switch id {
        case "stripe": PaymentMethodsView()
        default: BrandingView()
        }
    }

    private var quickActions: some View {
        HStack(spacing: 8) {
            actionButton("New order", symbol: "plus") { showNewOrder = true }
            actionButton("Share shop", symbol: "qrcode") { showShare = true }
            actionButton("Announce", symbol: "megaphone") { showAnnouncement = true }
        }
    }

    private func actionButton(_ title: String, symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: symbol).font(.subheadline.weight(.semibold))
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity, minHeight: 44)
            .padding(.horizontal, 6)
            .foregroundStyle(Theme.accent)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Theme.hairline, lineWidth: 0.5))
        }
        .buttonStyle(.plain)
    }

    private func orderGroup(title: String, orders: [Order]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(title: title, trailing: "\(orders.count)")
            VStack(spacing: 0) {
                ForEach(orders) { order in
                    NavigationLink(value: order.id) {
                        OrderRow(order: order).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    if order.id != orders.last?.id { Divider().padding(.leading, 52) }
                }
            }
            .card()
        }
    }
}

#Preview {
    DashboardView().environment(BakeryStore())
}

/// Today's compact money tile: icon and label on one line, value below.
private struct CompactMetric: View {
    let title: String
    let value: String
    let symbol: String
    let tint: Color
    let accessibilityTitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 4) {
                Image(systemName: symbol)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(tint)
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            Text(value)
                .font(.headline.weight(.bold))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 10)
        .padding(.vertical, 10)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Theme.hairline, lineWidth: 0.5))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(accessibilityTitle), \(value)")
    }
}
