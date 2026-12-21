import SwiftUI
import UIKit
import CoreImage.CIFilterBuiltins

// MARK: - Cards and layout

struct CardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(Theme.spacing)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: Theme.corner, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: Theme.corner, style: .continuous)
                    .strokeBorder(Theme.hairline, lineWidth: 0.5)
            )
    }
}

extension View {
    func card() -> some View { modifier(CardModifier()) }
}

struct SectionTitle: View {
    let title: String
    var trailing: String?

    var body: some View {
        HStack {
            Text(title).font(.headline)
            Spacer()
            if let trailing {
                Text(trailing).font(.subheadline).foregroundStyle(.secondary)
            }
        }
    }
}

// MARK: - Badges and avatars

struct StatusBadge: View {
    let status: OrderStatus

    var body: some View {
        Text(status.rawValue)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .foregroundStyle(status.color)
            .background(status.color.opacity(0.12), in: Capsule())
    }
}

struct Pill: View {
    let text: String
    var symbol: String?
    var tint: Color = Theme.neutral

    var body: some View {
        HStack(spacing: 4) {
            if let symbol { Image(systemName: symbol) }
            Text(text)
        }
        .font(.caption.weight(.medium))
        .padding(.horizontal, 8)
        .padding(.vertical, 3)
        .foregroundStyle(tint)
        .background(tint.opacity(0.10), in: Capsule())
    }
}

struct InitialsAvatar: View {
    let name: String
    var size: CGFloat = 40

    private var initials: String {
        name.split(separator: " ").prefix(2).compactMap { $0.first.map(String.init) }.joined()
    }

    var body: some View {
        Text(initials.isEmpty ? "?" : initials)
            .font(.system(size: size * 0.38, weight: .semibold))
            .foregroundStyle(Theme.accent)
            .frame(width: size, height: size)
            .background(Theme.accentSoft, in: Circle())
    }
}

// MARK: - Metrics

struct MetricTile: View {
    let title: String
    let value: String
    var symbol: String
    var tint: Color = Theme.accent

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: symbol)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(tint)
                .frame(width: 30, height: 30)
                .background(tint.opacity(0.10), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            Text(value).font(.title3.weight(.semibold)).monospacedDigit()
            Text(title).font(.caption).foregroundStyle(.secondary)
        }
        .card()
    }
}

struct KeyValueRow: View {
    let key: String
    let value: String
    var emphasize = false

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(key).foregroundStyle(.secondary)
            Spacer(minLength: 12)
            Text(value)
                .fontWeight(emphasize ? .semibold : .regular)
                .multilineTextAlignment(.trailing)
                .monospacedDigit()
        }
        .font(.subheadline)
    }
}

// MARK: - Photos

struct PhotoTile: View {
    var data: Data?
    var hue: Double = 0.9
    var symbol: String = "photo"

    var body: some View {
        ZStack {
            if let data, let image = UIImage(data: data) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                LinearGradient(
                    colors: [Color(hue: hue, saturation: 0.18, brightness: 0.96),
                             Color(hue: hue, saturation: 0.30, brightness: 0.86)],
                    startPoint: .topLeading, endPoint: .bottomTrailing)
                Image(systemName: symbol)
                    .font(.title2)
                    .foregroundStyle(Color(hue: hue, saturation: 0.45, brightness: 0.55))
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}

/// The top of the shop page: the cover photo, or a brand-color gradient when there isn't one,
/// with the logo overlapping its bottom-left edge. Used by the shop preview in Settings and by
/// the "Your bakery" setup step, so both match what customers see.
struct ShopCoverHeader: View {
    var coverData: Data?
    var logoData: Data?
    var brandColor: Color
    var coverHeight: CGFloat = 120
    var logoSize: CGFloat = 64
    /// Round the cover's corners when it stands alone (setup); the Settings card clips its own.
    var coverCornerRadius: CGFloat = 0

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            cover
                .frame(maxWidth: .infinity)
                .frame(height: coverHeight)
                .clipShape(RoundedRectangle(cornerRadius: coverCornerRadius, style: .continuous))
            PhotoTile(data: logoData, hue: 0.9, symbol: "birthday.cake")
                .frame(width: logoSize, height: logoSize)
                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(.white, lineWidth: 3))
                .shadow(color: .black.opacity(0.12), radius: 4, y: 2)
                .offset(x: 16, y: logoSize / 2)
        }
        // Leaves room for the half of the logo that hangs below the cover.
        .padding(.bottom, logoSize / 2)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
    }

    @ViewBuilder
    private var cover: some View {
        if let coverData, let image = UIImage(data: coverData) {
            Image(uiImage: image).resizable().scaledToFill()
        } else {
            LinearGradient(colors: [brandColor.opacity(0.85), brandColor.opacity(0.55)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
        }
    }

    private var accessibilityText: String {
        let cover = coverData == nil ? "no cover photo yet" : "cover photo"
        let logo = logoData == nil ? "no logo yet" : "logo"
        return "Shop header preview: \(cover), \(logo)"
    }
}

// MARK: - Order lifecycle progress

struct LifecycleProgress: View {
    let status: OrderStatus

    var body: some View {
        if let current = status.step {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 4) {
                    ForEach(0..<OrderStatus.lifecycle.count, id: \.self) { i in
                        Capsule()
                            .fill(i <= current ? Theme.accent : Theme.hairline)
                            .frame(height: 4)
                    }
                }
                Text("Step \(current + 1) of \(OrderStatus.lifecycle.count): \(status.rawValue)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        } else {
            Label("This order is \(status.rawValue.lowercased())", systemImage: "xmark.circle")
                .font(.caption)
                .foregroundStyle(Theme.danger)
        }
    }
}

// MARK: - Buttons

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .foregroundStyle(.white)
            .background(Theme.accent.opacity(configuration.isPressed ? 0.85 : 1),
                        in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .foregroundStyle(Theme.accent)
            .background(Theme.accentSoft.opacity(configuration.isPressed ? 0.6 : 1),
                        in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

// MARK: - Order row (used in lists)

struct OrderRow: View {
    let order: Order

    var body: some View {
        HStack(spacing: 12) {
            InitialsAvatar(name: order.customer.name, size: 40)
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(order.customer.name).font(.body.weight(.semibold)).lineLimit(1)
                    if order.quote?.viewedAt != nil && order.status == .quoted {
                        Image(systemName: "eye.fill")
                            .font(.caption2)
                            .foregroundStyle(Theme.accent)
                            .accessibilityLabel("Quote viewed")
                    }
                    if order.unreadCount > 0 {
                        Circle().fill(Theme.accent).frame(width: 7, height: 7)
                            .accessibilityLabel("Unread messages")
                    }
                }
                Text(order.title.isEmpty ? "Custom order" : order.title)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                HStack(spacing: 6) {
                    Image(systemName: order.fulfillment == .pickup ? "bag" : "car")
                    Text(order.slotStart.dayAndTime)
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
            Spacer(minLength: 8)
            VStack(alignment: .trailing, spacing: 6) {
                StatusBadge(status: order.status)
                Text("#\(order.number)").font(.caption).foregroundStyle(.tertiary)
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Social links

/// Instagram, Facebook and YouTube buttons that open the bakery's profiles to show recent work.
struct SocialLinksView: View {
    let links: [SocialLink]

    var body: some View {
        if !links.isEmpty {
            HStack(spacing: 8) {
                ForEach(links) { link in
                    if let url = link.url {
                        Link(destination: url) {
                            Label(link.network.rawValue, systemImage: link.network.symbol)
                                .font(.caption.weight(.semibold))
                                .lineLimit(1)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 7)
                                .foregroundStyle(Theme.accent)
                                .background(Theme.accentSoft, in: Capsule())
                        }
                        .accessibilityHint("Opens \(link.network.rawValue) to see recent work")
                    }
                }
            }
        }
    }
}

// MARK: - QR code


enum QRCode {
    static func image(for text: String) -> UIImage {
        let context = CIContext()
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(text.utf8)
        filter.correctionLevel = "M"
        if let output = filter.outputImage?.transformed(by: CGAffineTransform(scaleX: 12, y: 12)),
           let cg = context.createCGImage(output, from: output.extent) {
            return UIImage(cgImage: cg)
        }
        return UIImage(systemName: "qrcode") ?? UIImage()
    }
}
