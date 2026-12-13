import SwiftUI
import UIKit

/// B-03: shareable shop link and QR code, plus saved quick replies for Instagram and Facebook DMs.
struct ShareShopView: View {
    @Environment(BakeryStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var copied = false
    @State private var showAddReply = false
    @State private var newTitle = ""
    @State private var newText = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    VStack(spacing: 16) {
                        Image(uiImage: QRCode.image(for: store.bakery.shopURL))
                            .interpolation(.none)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 200, height: 200)
                            .padding(12)
                            .background(Color.white, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .accessibilityLabel("QR code for your shop link")
                        VStack(spacing: 4) {
                            Text(store.bakery.name).font(.headline)
                            Text(store.bakery.shopURL.replacingOccurrences(of: "https://", with: ""))
                                .font(.subheadline.monospaced())
                                .foregroundStyle(Theme.accent)
                        }
                        HStack(spacing: 10) {
                            Button {
                                UIPasteboard.general.string = store.bakery.shopURL
                                copied = true
                            } label: {
                                Label(copied ? "Copied" : "Copy link", systemImage: copied ? "checkmark" : "doc.on.doc")
                            }
                            .buttonStyle(SecondaryButtonStyle())
                            ShareLink(item: URL(string: store.bakery.shopURL) ?? URL(fileURLWithPath: "/")) {
                                Label("Share", systemImage: "square.and.arrow.up")
                            }
                            .buttonStyle(PrimaryButtonStyle())
                        }
                    }
                    .card()

                    if !store.bakery.socialLinks.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            SectionTitle(title: "Recent work links")
                            Text("Shown on your shop page so customers can see your latest cakes.")
                                .font(.caption).foregroundStyle(.secondary)
                            SocialLinksView(links: store.bakery.socialLinks)
                        }
                        .card()
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        SectionTitle(title: "Where to use it")
                        tip("Instagram and Facebook bio", symbol: "link")
                        tip("Print the QR code on cards and market signs", symbol: "printer")
                        tip("Paste a quick reply when someone DMs you", symbol: "bubble.left")
                    }
                    .card()

                    VStack(alignment: .leading, spacing: 12) {
                        SectionTitle(title: "Quick replies")
                        ForEach(store.quickReplies) { reply in
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text(reply.title).font(.subheadline.weight(.semibold))
                                    Spacer()
                                    Button {
                                        UIPasteboard.general.string = reply.text
                                    } label: {
                                        Label("Copy", systemImage: "doc.on.doc").font(.caption.weight(.semibold))
                                    }
                                }
                                Text(reply.text).font(.caption).foregroundStyle(.secondary)
                            }
                            if reply.id != store.quickReplies.last?.id { Divider() }
                        }
                        Button { showAddReply = true } label: {
                            Label("Add quick reply", systemImage: "plus.circle").font(.subheadline)
                        }
                    }
                    .card()
                }
                .padding()
            }
            .background(Theme.background)
            .navigationTitle("Share your shop")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
            .alert("New quick reply", isPresented: $showAddReply) {
                TextField("Title", text: $newTitle)
                TextField("Message", text: $newText)
                Button("Save") {
                    let text = newText.contains(store.bakery.shopURL) ? newText : newText + " " + store.bakery.shopURL
                    store.quickReplies.append(QuickReply(title: newTitle, text: text))
                    newTitle = ""; newText = ""
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Your shop link is added to the end automatically.")
            }
        }
    }

    private func tip(_ text: String, symbol: String) -> some View {
        Label(text, systemImage: symbol).font(.subheadline)
    }
}

#Preview {
    ShareShopView().environment(BakeryStore())
}
