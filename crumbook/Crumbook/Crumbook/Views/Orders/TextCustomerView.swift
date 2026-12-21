import SwiftUI
import MessageUI
import UIKit

/// B-39: text the customer from the baker's own phone and plan.
/// Opens iPhone Messages with the number and a ready-made message; the baker taps Send.
/// No texting service (Twilio) is needed in the MVP. iOS never sends texts without the user tapping Send.
enum TextTemplate: String, CaseIterable, Identifiable {
    case orderLink = "Order link"
    case ready = "Ready"
    case balance = "Balance due"
    case blank = "Blank"
    var id: String { rawValue }
}

struct TextCustomerView: View {
    @Environment(BakeryStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let orderID: Order.ID
    var initialTemplate: TextTemplate = .orderLink

    @State private var template: TextTemplate = .orderLink
    @State private var message = ""
    @State private var loaded = false
    @State private var showComposer = false
    @State private var showUnavailable = false
    @State private var copied = false

    private var order: Order { store.orders.first { $0.id == orderID } ?? .placeholder }
    private var firstName: String { order.customer.name.split(separator: " ").first.map(String.init) ?? "there" }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack(spacing: 12) {
                        InitialsAvatar(name: order.customer.name, size: 40)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(order.customer.name).font(.body.weight(.semibold))
                            Text(order.customer.phone.isEmpty ? "No mobile number on file" : order.customer.phone)
                                .font(.subheadline).foregroundStyle(.secondary)
                        }
                    }
                }

                Section {
                    Picker("Template", selection: $template) {
                        ForEach(TextTemplate.allCases) { Text($0.rawValue).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    TextField("Message", text: $message, axis: .vertical)
                        .lineLimit(4...10)
                } header: {
                    Text("Message")
                } footer: {
                    Text("Sends from your own number and phone plan, like any text. Replies arrive in your Messages app, not in Crumbook.")
                }

                Section {
                    Button {
                        if MFMessageComposeViewController.canSendText() {
                            showComposer = true
                        } else {
                            showUnavailable = true
                        }
                    } label: {
                        Label("Open in Messages", systemImage: "message")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                    .disabled(order.customer.phone.isEmpty || message.isEmpty)
                }
            }
            .navigationTitle("Text \(firstName)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
            }
            .onAppear {
                guard !loaded else { return }
                loaded = true
                template = initialTemplate
                message = text(for: initialTemplate)
            }
            .onChange(of: template) { _, newTemplate in
                message = text(for: newTemplate)
            }
            .sheet(isPresented: $showComposer) {
                MessageComposeView(recipients: [order.customer.phone], body: message) { result in
                    showComposer = false
                    if result == .sent {
                        store.log(orderID, "Texted customer from baker's phone (\(template.rawValue.lowercased()))")
                        dismiss()
                    }
                }
                .ignoresSafeArea()
            }
            .alert("Texting isn't available on this device", isPresented: $showUnavailable) {
                Button("Copy message") {
                    UIPasteboard.general.string = message
                    store.log(orderID, "Text message copied to send from baker's phone")
                }
                Button("OK", role: .cancel) {}
            } message: {
                Text("Copy the message and paste it into Messages. The Simulator and iPads without cellular can't send texts.")
            }
        }
    }

    private func text(for template: TextTemplate) -> String {
        let bakery = store.bakery.name
        let link = order.orderLink
        switch template {
        case .orderLink:
            return "Hi \(firstName), this is \(bakery). Here's your order #\(order.number). You can review the details, ask for changes, or confirm and pay your deposit here: \(link)"
        case .ready:
            let how = order.fulfillment == .pickup ? "pickup" : "delivery"
            return "Hi \(firstName)! Your order #\(order.number) is ready for \(how) on \(order.slotStart.dayAndTime). Details: \(link)"
        case .balance:
            return "Hi \(firstName), a friendly reminder that the balance of \(order.balance.money) for order #\(order.number) is due. You can pay here: \(link)"
        case .blank:
            return ""
        }
    }
}

/// Wraps Apple's Messages compose sheet (MessageUI).
struct MessageComposeView: UIViewControllerRepresentable {
    let recipients: [String]
    let body: String
    var onFinish: (MessageComposeResult) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(onFinish: onFinish) }

    func makeUIViewController(context: Context) -> MFMessageComposeViewController {
        let controller = MFMessageComposeViewController()
        controller.recipients = recipients
        controller.body = body
        controller.messageComposeDelegate = context.coordinator
        return controller
    }

    func updateUIViewController(_ controller: MFMessageComposeViewController, context: Context) {}

    final class Coordinator: NSObject, MFMessageComposeViewControllerDelegate {
        let onFinish: (MessageComposeResult) -> Void

        init(onFinish: @escaping (MessageComposeResult) -> Void) {
            self.onFinish = onFinish
        }

        func messageComposeViewController(_ controller: MFMessageComposeViewController,
                                          didFinishWith result: MessageComposeResult) {
            controller.dismiss(animated: true)
            onFinish(result)
        }
    }
}

#Preview {
    let store = BakeryStore()
    return TextCustomerView(orderID: store.orders[2].id).environment(store)
}
