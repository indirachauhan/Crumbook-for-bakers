import SwiftUI
import PhotosUI

/// B-07: design board per order — customer inspiration, baker sketches, finished photo,
/// sign-off request and version history.
struct DesignBoardView: View {
    @Environment(BakeryStore.self) private var store
    let orderID: Order.ID

    @State private var item: PhotosPickerItem?
    @State private var note = ""
    @State private var pendingData: Data?
    @State private var showAddNote = false

    private var order: Order { store.orders.first { $0.id == orderID } ?? .placeholder }
    private let columns = [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                statusCard
                ForEach(DesignAssetKind.allCases) { kind in
                    let assets = order.design.filter { $0.kind == kind }.sorted { $0.version > $1.version }
                    VStack(alignment: .leading, spacing: 10) {
                        SectionTitle(title: kind.rawValue, trailing: assets.isEmpty ? nil : "\(assets.count)")
                        if assets.isEmpty {
                            Text(emptyText(kind)).font(.subheadline).foregroundStyle(.secondary)
                        } else {
                            LazyVGrid(columns: columns, spacing: 10) {
                                ForEach(assets) { asset in
                                    VStack(alignment: .leading, spacing: 4) {
                                        PhotoTile(data: asset.imageData, hue: asset.placeholderHue)
                                        Text(asset.note.isEmpty ? "v\(asset.version)" : asset.note)
                                            .font(.caption2).foregroundStyle(.secondary).lineLimit(2)
                                    }
                                }
                            }
                        }
                    }
                    .card()
                }
            }
            .padding()
        }
        .background(Theme.background)
        .navigationTitle("Design board")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            HStack(spacing: 10) {
                PhotosPicker(selection: $item, matching: .images) {
                    Label("Add sketch", systemImage: "plus")
                }
                .buttonStyle(SecondaryButtonStyle())
                Button {
                    store.requestDesignSignOff(orderID)
                } label: {
                    Label(order.designSignOffRequested ? "Sign-off requested" : "Request sign-off", systemImage: "checkmark.seal")
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(order.designSignOffRequested || order.designApprovedAt != nil)
                .opacity(order.designSignOffRequested || order.designApprovedAt != nil ? 0.5 : 1)
            }
            .padding()
            .background(.bar)
        }
        .onChange(of: item) { _, newItem in
            Task {
                pendingData = try? await newItem?.loadTransferable(type: Data.self)
                if pendingData != nil { showAddNote = true }
            }
        }
        .alert("Add a note for this version", isPresented: $showAddNote) {
            TextField("e.g. Sketch v2 – gold leaf added", text: $note)
            Button("Add") {
                store.addDesign(orderID, kind: .sketch, data: pendingData, note: note)
                note = ""; pendingData = nil; item = nil
            }
            Button("Cancel", role: .cancel) { pendingData = nil; item = nil }
        }
    }

    private var statusCard: some View {
        HStack(spacing: 12) {
            Image(systemName: order.designApprovedAt != nil ? "checkmark.seal.fill" : "hourglass")
                .font(.title2)
                .foregroundStyle(order.designApprovedAt != nil ? Theme.success : Theme.warning)
            VStack(alignment: .leading, spacing: 2) {
                if let approved = order.designApprovedAt {
                    Text("Approved by \(order.customer.name)").font(.subheadline.weight(.semibold))
                    Text("Signed off \(approved.dayAndTime). Later changes need your OK.").font(.caption).foregroundStyle(.secondary)
                } else if order.designSignOffRequested {
                    Text("Waiting for the customer").font(.subheadline.weight(.semibold))
                    Text("They can approve or pin comments on the image from their order page.").font(.caption).foregroundStyle(.secondary)
                } else {
                    Text("Not shared for sign-off yet").font(.subheadline.weight(.semibold))
                    Text("Add your sketch, then request sign-off.").font(.caption).foregroundStyle(.secondary)
                }
            }
        }
        .card()
    }

    private func emptyText(_ kind: DesignAssetKind) -> String {
        switch kind {
        case .inspiration: "The customer hasn't added inspiration photos."
        case .sketch: "Add a sketch or mock for the customer to approve."
        case .final: "Added when you mark the order ready."
        }
    }
}

/// B-12: in-order messaging with photo attachments.
struct ChatView: View {
    @Environment(BakeryStore.self) private var store
    let orderID: Order.ID
    @State private var draft = ""
    @State private var photo: PhotosPickerItem?

    private var order: Order { store.orders.first { $0.id == orderID } ?? .placeholder }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 10) {
                    Text("Messages about order #\(order.number) only. \(order.customer.name) gets an email when you reply.")
                        .font(.caption).foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.vertical, 8)
                    ForEach(order.messages) { message in
                        bubble(message).id(message.id)
                    }
                }
                .padding()
            }
            .background(Theme.background)
            .onAppear {
                store.markMessagesRead(orderID)
                if let last = order.messages.last { proxy.scrollTo(last.id, anchor: .bottom) }
            }
            .onChange(of: order.messages.count) { _, _ in
                if let last = order.messages.last { withAnimation { proxy.scrollTo(last.id, anchor: .bottom) } }
            }
        }
        .navigationTitle(order.customer.name)
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            HStack(spacing: 10) {
                PhotosPicker(selection: $photo, matching: .images) {
                    Image(systemName: "photo").font(.title3)
                }
                .accessibilityLabel("Attach photo")
                TextField("Message", text: $draft, axis: .vertical)
                    .lineLimit(1...4)
                    .padding(.horizontal, 12).padding(.vertical, 8)
                    .background(Theme.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                Button {
                    store.sendMessage(orderID, text: draft, hasPhoto: false)
                    draft = ""
                } label: {
                    Image(systemName: "arrow.up.circle.fill").font(.title)
                }
                .disabled(draft.trimmingCharacters(in: .whitespaces).isEmpty)
                .accessibilityLabel("Send")
            }
            .padding(.horizontal).padding(.vertical, 8)
            .background(.bar)
        }
        .onChange(of: photo) { _, newItem in
            if newItem != nil {
                store.sendMessage(orderID, text: "Photo", hasPhoto: true)
                photo = nil
            }
        }
    }

    private func bubble(_ message: Message) -> some View {
        HStack {
            if message.fromBaker { Spacer(minLength: 50) }
            VStack(alignment: message.fromBaker ? .trailing : .leading, spacing: 4) {
                if message.hasPhoto {
                    PhotoTile(hue: 0.9).frame(width: 160)
                }
                if !(message.hasPhoto && message.text == "Photo") {
                    Text(message.text)
                        .padding(.horizontal, 12).padding(.vertical, 9)
                        .foregroundStyle(message.fromBaker ? Color.white : Color.primary)
                        .background(message.fromBaker ? Theme.accent : Theme.card,
                                    in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                Text(message.date.timeOnly).font(.caption2).foregroundStyle(.tertiary)
            }
            if !message.fromBaker { Spacer(minLength: 50) }
        }
    }
}

#Preview {
    let store = BakeryStore()
    return NavigationStack { DesignBoardView(orderID: store.orders[3].id) }.environment(store)
}
