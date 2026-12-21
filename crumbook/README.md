# Crumbook MVP UI

This package has two parts:

| Folder | What it is | Open with |
| --- | --- | --- |
| `Crumbook/` | **Baker iOS app** — SwiftUI Xcode project with every MVP baker screen, working navigation and sample data | Xcode 16 or later |
| `CustomerWebPrototype/index.html` | **Customer web screens** — clickable prototype of everything customers do from the baker's link (no app in the MVP) | Any web browser |
| `BakerAppScreens/index.html` | **Baker app screen preview** — picture of all 31 iOS screens (12 new-baker setup, 19 daily use), so you can review the design without Xcode | Any web browser |

The customer side is web-only in the MVP, so it isn't an Xcode project. Use the prototype as the design spec when building the Next.js web pages.

## Open the baker app in Xcode

1. Unzip the download.
2. Double-click `Crumbook/Crumbook.xcodeproj` (requires **Xcode 16+**; the project uses folder-synced groups).
3. Select the **Crumbook** target › **Signing & Capabilities** › choose your **Team** (your Apple Developer account).
4. Pick an iPhone simulator (iOS 17 or later) and press **Run** (⌘R).
5. On the sign-in screen, enter any email address, tap **Send code**, enter any 6 digits, then **Verify**. This opens the sample bakery with orders.
6. To try the **new baker setup**, sign out (Settings › Sign out), turn on **I'm new to Crumbook** on the sign-in screen, and verify again. You'll go through the guided setup with an empty bakery.

Each screen file also has a `#Preview`, so you can view it in the Xcode canvas without running the app.

**If the project doesn't open** (older Xcode): create a new iOS App project named `Crumbook` (SwiftUI, Swift), delete its generated `ContentView.swift` and `CrumbookApp.swift`, then drag the contents of `Crumbook/Crumbook/` into the project navigator with "Copy items if needed" checked. Set the deployment target to iOS 17.

Bundle ID is set to `app.crumbook.baker`. Change it in Build Settings if you choose a different domain.

## Look and feel

- One plum accent (`#7A3E5D`) on native iOS grouped backgrounds; muted status colors.
- System typography (SF Pro), Dynamic Type friendly, light and dark mode.
- All colors live in `Theme/Theme.swift` and `Assets.xcassets/AccentColor` — change the brand in one place.
- The app icon in `Assets.xcassets/AppIcon` is a placeholder; replace it with your final logo.

## Project structure

```
Crumbook/Crumbook/
  CrumbookApp.swift          App entry, sign-in gate, tab bar
  Theme/Theme.swift           Colors, spacing, formatting helpers
  Components/Components.swift Cards, badges, order row, progress, buttons, QR code
  Models/Models.swift         Data types (matches the requirements data model)
  Models/BakeryStore.swift    In-memory store and actions (replace with Supabase/Stripe calls)
  Models/SampleData.swift     Sample bakery, products and orders
  Views/Auth                  Sign-in with one-time code
  Views/Onboarding            Guided setup for new bakers (B-40)
  Views/Home                  Today dashboard
  Views/Requests              Request inbox and request detail
  Views/Quote                 Quote builder and branded quote document
  Views/Orders                Orders list, order detail, design board, chat, payments, receipts, new order
  Views/Customers             Customer search, customer page (orders, allergies, notes, opt-in), edit customer
  Views/Calendar              Month calendar, capacity, availability settings
  Views/Products              Products, option groups, custom questions
  Views/Shop                  Shop link, QR code, quick replies
  Views/Settings              Branding, policies, payments, tips, delivery, tax, reminders, announcements, export, Pro
```

## Requirement → screen map

### Baker app (iOS)

| Req | Requirement | Screen / file |
| --- | --- | --- |
| B-01 | Bakery profile: logo, cover photo, brand color, contact phone and email, pickup address and instructions, Instagram, Facebook and YouTube links | Setup step 1; Settings › Profile and branding (`SettingsView.swift` › `BrandingView`); links also on Share shop (`SocialLinksView` in `Components.swift`) |
| B-02 | Product setup | Settings › Products (`ProductsView.swift`) |
| B-03 | Shop link and QR code | Today › Share shop; Settings (`ShareShopView.swift`) |
| B-04 | Request inbox | Requests tab (`RequestsView.swift`) |
| B-05, B-06 | Quote builder, multi-product orders | `QuoteBuilderView.swift` |
| B-07 | Design board | Order › Design board (`DesignBoardView.swift`) |
| B-08 | Calendar with capacity | Calendar tab (`CalendarScreen.swift`) |
| B-09 | Pickup windows, slot limits, blocked dates | Calendar › Availability (`AvailabilityView`) |
| B-10 | Card + offline payments | Order › Record payment; Settings › Payment methods |
| B-11 | Order detail and change log | `OrderDetailView.swift` |
| B-12 | In-order messaging | Order › Messages (`ChatView`) |
| B-13 | Status updates, mark ready with photo | Order › Next step card (`MarkReadyView`) |
| B-14 | Automatic reminders, with timing and quiet hours | Setup step 7; Settings › Automatic reminders |
| B-15 | Manual order sent to customer | Today › New order; Orders › + (`NewOrderView.swift`) |
| B-21 | Export CSV | Settings › Export data |
| B-23 | Delivery settings | Settings › Delivery |
| B-24 | Tips | Settings › Tips |
| B-25 | Sales tax on/off (off by default) and time zone | Setup step 5; Settings › Sales tax and time zone |
| B-26 | Shop branding | Settings › Profile and branding (live preview) |
| B-27 | Custom form questions | Products › product › Custom questions |
| B-28 | Branded quotes, invoices, receipts | Quote preview (`QuoteDocumentView`), `ReceiptView` |
| B-29 | Quote viewed alert | Order rows (eye icon), order summary, Today › "Quotes viewed" |
| B-30 | Terms with signature | Settings › Policies and terms; order Terms card |
| B-36 | Announcements (email) | Today › Announce; Settings › Announcements |
| B-38 | Order search and filters; newest first, Pickup/Delivery label, deposited and due (or Fully paid) on each card | Orders tab (search + filter menu) |
| B-40 | Guided setup for new bakers: 8 steps covering every bakery setting (bakery and branding, products, pickup and capacity, policies, tax/delivery/tips, payments, reminders, social links) | `Onboarding/BakerSetupView.swift` (shown after sign-in when "I'm new" is on); every setting is also editable in Settings |
| B-41 | Finish-setting-up checklist | Today dashboard card |
| B-42 | Today home screen: header (logo, name, city, plan), one row of four compact tiles (Paid, Due, Deposits, Requests), three compact quick actions; Due and Deposits open Unpaid orders | `Home/DashboardView.swift` |
| B-43 | Order due reminders for the baker, 3 days and 1 day before | Settings › Order due reminders |
| B-44 | Unpaid orders page with totals; tap an order to open it | Today › Due or Deposits tile |
| B-02, B-11–13, B-15 | Add/remove products; Edit button with Save and Save & Send; message channel defaults to the last used; Record payment above Mark picked up/delivered; editable delivery fee, Send by Message or Email, quick inquiry (Initiated) | Previews › iOS app updates |
| B-39 | Text customer from the baker's own phone, in the texting app they choose (default in Settings › Texting app) | Order › Text button and ⋯ menu; Request › message button; after New order (`TextCustomerView.swift`) |
| — | Basic sales summary | Today dashboard metrics |
| — | Pro subscription | Settings › Crumbook Pro (`PaywallView`) |
| New (spec pending) | Customers screen with search; each customer shows all orders, allergies, notes and marketing opt-in | Orders › 👥 (`Customers/CustomersView.swift`) |
| New (spec pending) | Suggestions while typing a name, phone or email in New order; picking one fills in the rest and reuses the customer record | `NewOrderView.swift` |
| New (spec pending) | Orders search covers all orders whenever there's search text, and matches email | `OrdersView.swift` |

### Customer web (prototype)

`CustomerWebPrototype/index.html` mirrors the Crumbook-web app (Vite + React on Firebase Hosting, sharing the iOS app's Supabase project). Every web page has the same top bar: Crumbook or "‹ My orders" on the left, and My orders plus the customer's initials (opens My account) on the right.

| Requirement | Screen |
| --- | --- |
| C-01, B-01 | Bakery shop page: Recent work, "What I make" expands in place, Good to know |
| C-02–04, C-16, C-20 | Request form |
| C-05 | Verify by code, Request sent, Sign in to see your order (order link while signed out) |
| C-07, B-30 | Review quote: tick each term, type name to sign |
| C-26, C-07 | Pay deposit to the baker directly (Zelle, Venmo, Cash App, PayPal, cash), "I've sent $X", then waiting for the baker to confirm |
| C-11, C-12 | Request changes / edit request, update contact; cancel a request before booking |
| C-06, C-10 | Order page |
| C-08 | Approve design with pinned comments |
| C-09, C-17 | Pay balance and tip |
| C-19 | Receipts, Print or save PDF, All receipts |
| C-21 | Crumbook home and sign in |
| C-13, C-22 | My orders landing page |
| C-23 | My account |
| C-24 | Edit my details, Confirm new email |
| C-25 | Delete account |
| B-15, B-39 | Text from the baker's phone with the order link |
## What's sample-only (wire up next)

- **Data:** `BakeryStore` keeps everything in memory. Replace its methods with Supabase queries and Realtime subscriptions.
- **Sign-in:** the code screen accepts any 6 digits. Connect Supabase Auth email OTP.
- **Payments:** "Connect Stripe", payment links and card payments are placeholders. Use Stripe Connect (Standard).
- **Pro subscription:** "Start Pro" flips a flag. Connect RevenueCat + App Store in-app purchase.
- **Emails and push:** actions only write to the order's change log. Connect Resend (email) and APNs (push).
- **Texts:** the Text button already opens the real iPhone Messages composer and sends from the baker's own phone. No texting service in the MVP. The Simulator can't send texts, so it offers to copy the message instead.
- **Photo archive export:** button is a placeholder.
- Money uses `Double` for the prototype; use `Decimal` (or integer cents) in production.
