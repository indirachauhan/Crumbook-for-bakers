import SwiftUI

/// B-08: month calendar with order dots, per-day list and capacity used by product type.
struct CalendarScreen: View {
    @Environment(BakeryStore.self) private var store
    @State private var month = Calendar.current.date(from: Calendar.current.dateComponents([.year, .month], from: .now)) ?? .now
    @State private var selected = Calendar.current.startOfDay(for: .now)

    private let cal = Calendar.current
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)

    private var days: [Date?] {
        guard let range = cal.range(of: .day, in: .month, for: month) else { return [] }
        let firstWeekday = cal.component(.weekday, from: month)
        let leading = (firstWeekday - cal.firstWeekday + 7) % 7
        let dates = range.compactMap { cal.date(byAdding: .day, value: $0 - 1, to: month) }
        return Array(repeating: nil, count: leading) + dates.map { Optional($0) }
    }

    private func isBlocked(_ date: Date) -> Bool {
        let comps = cal.dateComponents([.calendar, .era, .year, .month, .day], from: date)
        return store.blockedDates.contains { $0.year == comps.year && $0.month == comps.month && $0.day == comps.day }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    monthCard
                    dayCard
                }
                .padding()
            }
            .background(Theme.background)
            .navigationTitle("Calendar")
            .navigationDestination(for: Order.ID.self) { OrderDetailView(orderID: $0) }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink { AvailabilityView() } label: {
                        Label("Availability", systemImage: "clock.badge.checkmark")
                    }
                }
            }
        }
    }

    private var monthCard: some View {
        VStack(spacing: 12) {
            HStack {
                Text(month.formatted(.dateTime.month(.wide).year())).font(.headline)
                Spacer()
                Button { shiftMonth(-1) } label: { Image(systemName: "chevron.left") }
                    .accessibilityLabel("Previous month")
                Button { shiftMonth(1) } label: { Image(systemName: "chevron.right") }
                    .padding(.leading, 16)
                    .accessibilityLabel("Next month")
            }
            LazyVGrid(columns: columns, spacing: 6) {
                ForEach(Array(cal.veryShortStandaloneWeekdaySymbols.enumerated()), id: \.offset) { _, symbol in
                    Text(symbol).font(.caption2.weight(.semibold)).foregroundStyle(.secondary)
                }
                ForEach(Array(days.enumerated()), id: \.offset) { _, day in
                    if let day {
                        dayCell(day)
                    } else {
                        Color.clear.frame(height: 44)
                    }
                }
            }
            HStack(spacing: 14) {
                legend(color: Theme.accent, text: "Orders")
                legend(color: Theme.danger.opacity(0.5), text: "Blocked")
                Spacer()
            }
            .font(.caption2).foregroundStyle(.secondary)
        }
        .card()
    }

    private func dayCell(_ day: Date) -> some View {
        let count = store.schedule(on: day).filter { $0.status.isActive }.count
        let isSelected = cal.isDate(day, inSameDayAs: selected)
        let isToday = cal.isDateInToday(day)
        let blocked = isBlocked(day)
        return Button {
            selected = day
        } label: {
            VStack(spacing: 3) {
                Text("\(cal.component(.day, from: day))")
                    .font(.subheadline.weight(isToday ? .bold : .regular))
                    .foregroundStyle(isSelected ? Color.white : (blocked ? Color.secondary : Color.primary))
                    .strikethrough(blocked)
                HStack(spacing: 2) {
                    ForEach(0..<min(count, 3), id: \.self) { _ in
                        Circle().fill(isSelected ? Color.white : Theme.accent).frame(width: 4, height: 4)
                    }
                }
                .frame(height: 4)
            }
            .frame(maxWidth: .infinity, minHeight: 44)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(isSelected ? Theme.accent : (blocked ? Theme.danger.opacity(0.08) : Color.clear))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .strokeBorder(isToday && !isSelected ? Theme.accent : Color.clear, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(day.shortDay), \(count) orders\(blocked ? ", blocked" : "")")
    }

    private func legend(color: Color, text: String) -> some View {
        HStack(spacing: 4) {
            Circle().fill(color).frame(width: 6, height: 6)
            Text(text)
        }
    }

    private var dayCard: some View {
        let dayOrders = store.schedule(on: selected)
        return VStack(alignment: .leading, spacing: 12) {
            SectionTitle(title: selected.formatted(.dateTime.weekday(.wide).month(.wide).day()),
                         trailing: isBlocked(selected) ? "Blocked" : nil)

            VStack(spacing: 8) {
                ForEach(ProductType.allCases) { type in
                    let used = store.capacityUsed(type, on: selected)
                    let limit = max(store.dailyCapacity[type] ?? 0, 1)
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Label(type.rawValue, systemImage: type.symbol).font(.caption)
                            Spacer()
                            Text("\(used) of \(store.dailyCapacity[type] ?? 0)").font(.caption.monospacedDigit()).foregroundStyle(.secondary)
                        }
                        ProgressView(value: min(Double(used), Double(limit)), total: Double(limit))
                            .tint(used >= limit ? Theme.warning : Theme.accent)
                    }
                }
            }

            Divider()

            if dayOrders.isEmpty {
                Text("Nothing scheduled.").font(.subheadline).foregroundStyle(.secondary)
            } else {
                ForEach(dayOrders) { order in
                    NavigationLink(value: order.id) { OrderRow(order: order).contentShape(Rectangle()) }
                        .buttonStyle(.plain)
                }
            }
        }
        .card()
    }

    private func shiftMonth(_ value: Int) {
        if let newMonth = cal.date(byAdding: .month, value: value, to: month) { month = newMonth }
    }
}

/// B-09: pickup windows with slot limits, daily capacity by product type, blocked dates.
struct AvailabilityView: View {
    @Environment(BakeryStore.self) private var store
    private let weekdays = Calendar.current.weekdaySymbols

    var body: some View {
        @Bindable var store = store
        Form {
            Section {
                ForEach($store.pickupWindows) { $window in
                    VStack(alignment: .leading, spacing: 8) {
                        Picker("Day", selection: $window.weekday) {
                            ForEach(1...7, id: \.self) { Text(weekdays[$0 - 1]).tag($0) }
                        }
                        Stepper("From \(hourLabel(window.startHour))", value: $window.startHour, in: 6...(window.endHour - 1))
                        Stepper("Until \(hourLabel(window.endHour))", value: $window.endHour, in: (window.startHour + 1)...22)
                        Picker("Slot length", selection: $window.slotMinutes) {
                            Text("15 min").tag(15)
                            Text("30 min").tag(30)
                            Text("60 min").tag(60)
                        }
                        Stepper("Up to \(window.slotLimit) orders per slot", value: $window.slotLimit, in: 1...10)
                    }
                    .padding(.vertical, 4)
                }
                .onDelete { store.pickupWindows.remove(atOffsets: $0) }
                Button {
                    store.pickupWindows.append(PickupWindow(weekday: 7, startHour: 9, endHour: 12))
                } label: { Label("Add pickup window", systemImage: "plus.circle") }
            } header: {
                Text("Pickup and delivery windows")
            } footer: {
                Text("Customers pick a time slot inside these windows. Full slots are hidden.")
            }

            Section {
                ForEach(ProductType.allCases) { type in
                    Stepper(value: Binding(
                        get: { store.dailyCapacity[type] ?? 0 },
                        set: { store.dailyCapacity[type] = $0 }),
                            in: 0...500,
                            step: type == .cake ? 1 : 12) {
                        HStack {
                            Label(type.rawValue, systemImage: type.symbol)
                            Spacer()
                            Text("\(store.dailyCapacity[type] ?? 0)\(type == .cake ? " cakes" : " pieces")")
                                .foregroundStyle(.secondary).monospacedDigit()
                        }
                    }
                }
            } header: {
                Text("Daily capacity")
            } footer: {
                Text("When a day reaches capacity it's greyed out for customers. Unpaid quotes don't use capacity.")
            }

            Section {
                MultiDatePicker("Blocked dates", selection: $store.blockedDates, in: Date.now...)
            } header: {
                Text("Blocked dates and vacations")
            } footer: {
                Text("\(store.blockedDates.count) dates blocked. Customers can't request these days.")
            }
        }
        .navigationTitle("Availability")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func hourLabel(_ hour: Int) -> String {
        let date = Calendar.current.date(bySettingHour: hour, minute: 0, second: 0, of: .now) ?? .now
        return date.formatted(date: .omitted, time: .shortened)
    }
}

#Preview {
    CalendarScreen().environment(BakeryStore())
}
