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
| B-38 | Order search and filters | Orders tab (search + filter menu) |
| B-40 | Guided setup for new bakers: 8 steps covering every bakery setting (bakery and branding, products, pickup and capacity, policies, tax/delivery/tips, payments, reminders, social links) | `Onboarding/BakerSetupView.swift` (shown after sign-in when "I'm new" is on); every setting is also editable in Settings |
| B-41 | Finish-setting-up checklist | Today dashboard card |
| B-42 | Today home screen: header (logo, name, city, plan), one row of four compact tiles (Paid, Due, Deposits, Requests), three compact quick actions | `Home/DashboardView.swift` |
| B-39 | Text customer from the baker's own phone | Order › Text button and ⋯ menu; Request › message button; after New order (`TextCustomerView.swift`) |
| — | Basic sales summary | Today dashboard metrics |
| — | Pro subscription | Settings › Crumbook Pro (`PaywallView`) |
| New (spec pending) | Customers screen with search; each customer shows all orders, allergies, notes and marketing opt-in | Orders › 👥 (`Customers/CustomersView.swift`) |
| New (spec pending) | Suggestions while typing a name, phone or email in New order; picking one fills in the rest and reuses the customer record | `NewOrderView.swift` |
| New (spec pending) | Orders search covers all orders whenever there's search text, and matches email | `OrdersView.swift` |

### Customer web (prototype)

| Req | Screen |
| --- | --- |
| C-01 | Bakery shop page, with Instagram, Facebook and YouTube buttons |
| C-02, C-03, C-04, C-16, C-20 | Request form (options, photos with notes, availability calendar, pickup/delivery, servings guide) |
| C-05 | Verify by code |
| C-06, C-10 | Order page (timeline, money, add to calendar) |
| C-07, B-30 | Review quote and terms, typed signature, pay deposit |
| C-08 | Approve design with pinned comments |
| C-09, C-17 | Pay balance with optional tip |
| C-11 | Request changes |
| C-19 | Receipts |
| B-15, B-39 | Text from the baker's phone with the order link (baker-started orders) |
| New (spec pending) | Crumbook home: returning customers sign in with an email code to find all their orders |
| New (spec pending) | My orders landing page: your bakeries (New Order), needs your action, upcoming, past orders |
| New (spec pending) | My account: see name, email and phone, edit them, email preferences, sign out, delete account; account button (initials) on every signed-in page |

## What's sample-only (wire up next)

- **Data:** `BakeryStore` keeps everything in memory. Replace its methods with Supabase queries and Realtime subscriptions.
- **Sign-in:** the code screen accepts any 6 digits. Connect Supabase Auth email OTP.
- **Payments:** "Connect Stripe", payment links and card payments are placeholders. Use Stripe Connect (Standard).
- **Pro subscription:** "Start Pro" flips a flag. Connect RevenueCat + App Store in-app purchase.
- **Emails and push:** actions only write to the order's change log. Connect Resend (email) and APNs (push).
- **Texts:** the Text button already opens the real iPhone Messages composer and sends from the baker's own phone. No texting service in the MVP. The Simulator can't send texts, so it offers to copy the message instead.
- **Photo archive export:** button is a placeholder.
- Money uses `Double` for the prototype; use `Decimal` (or integer cents) in production.
