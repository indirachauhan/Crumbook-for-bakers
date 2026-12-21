# Custom Cake Order Book — Market Analysis & MVP Requirements

Nov 30, 2026 · @indirachauhan

## Executive summary

Build a two-sided order book for home bakers of custom cakes, cake pops and cupcakes: the baker runs quotes, deposits and the pickup calendar; the customer requests, approves the design, pays and tracks the order. Today's leaders are baker-only tools (Bakesy says outright its app is not needed by customers) or drop-style storefronts (Hotplate), so the customer side of a custom order still runs on DMs, Jotform links and Venmo screenshots.

**Product vision:** one shared order record, from inspiration photo to pickup, that both the baker and the customer see and act on.

**MVP promise, in one line:** "Request, quote, deposit, design sign-off, pickup reminder — all in one thread, no DMs."

**MVP scope:** three product types only — custom cakes (single and tiered), cake pops, cupcakes. Cookies, breads, weekly drops, wholesale, delivery routing and inventory are out of scope.

**Why now:** Castiron, a funded competitor, wound down in 2025 and displaced its vendors; bakers in cottage-food groups still ask every week which tool to use; and the top-rated incumbent (Bakesy, 4.9 stars on iOS) has no customer app or live order page for customers.

## Market and competitor analysis

The category splits three ways: baker-only order managers (Bakesy, MyCustomBakes, CakeBoss), drop-style storefronts (Hotplate), and generic form builders bakers wire together themselves (Jotform, Typeform, Google Forms). None gives the customer a live view of their own custom order.

| App | Model | Price | Rating / scale | Customer side | Strengths | Weaknesses |
| --- | --- | --- | --- | --- | --- | --- |
| [Bakesy](https://apps.apple.com/us/app/id1515139393) | Baker app + order-inquiry website | $9.99 or $17.99 / month | 4.9 on iOS (5.5K ratings); 4.6 on Google Play | Web inquiry form only; no customer app | Simple, polished, strong word of mouth; branded shop with custom order questions, auto-filled branded invoices, automatic receipts, invoice-viewed alerts, reviews, and cards (Stripe) plus Venmo, PayPal, Cash App and Zelle | No customer app or live order page; limited product rules (e.g. a minimum of 6 mini cakes across flavors) |
| [Hotplate](https://www.hotplate.com/pricing) | Drop / preorder storefront | $0; customer pays 5% + $0.55, baker pays 2.9% + $0.30 processing | Thousands of chefs and bakers | Storefront, SMS alerts, pickup reminders | Pickup windows, SMS list growth, payments built in | Orders only happen inside drops; not built for one-off custom quotes |
| [MyCustomBakes](https://www.thefoodcorridor.com/blog/the-honest-guide-to-cottage-food-software-what-actually-works-and-how-to-pick-the-right-one/) | Quote-to-order tool for custom bakers | $10 / month or $110 / year, no transaction fee | 1,650+ bakers | Request form, quote | Built around the quote workflow custom bakers use | Smaller, bootstrapped; customer experience is form + email |
| [CakeBoss](https://www.capterra.com/p/127935/CakeBoss/) | Back-office software | From $149 | 4.2 on G2 / Capterra (few reviews) | None | Recipe costing, labor cost, inventory, calendar, reports | Dated interface; weak cloud and multi-user sync |
| [BakeSmart](https://www.joinhomebase.com/blog/bakery-management-software) | Retail bakery suite | From $99 / month per location | Retail bakeries | eCommerce, POS | Custom orders, wholesale portal, POS in one system | Overbuilt and too costly for a home baker |
| [Bakeshop](https://apps.apple.com/us/app/id6760124708) | Newer all-in-one (iOS + web) | Free trial, then subscription | New | Order-request site, invoices | Deposit or full balance, pickup windows with per-slot limits | Young product, small install base |
| Pricing calculators ([Bake Margin](https://apps.apple.com/us/app/bake-margin/id6781448292), [Loafaly](https://apps.apple.com/app/id6761305661)) | Costing + light orders | Free / in-app purchase | New | None | Ingredient, labor, overhead costing; Loafaly reads recipes from a photo | Orders are an add-on, not the core |
| Forms ([Typeform](https://www.typeform.com/templates/custom-cake-order-form), Jotform, Google Forms) | DIY intake | Free to paid | Very widely used | A form, then email or DMs | Flexible fields, inspiration-photo upload | No calendar, no deposit tracking, no status; payment by Venmo note |

**Market signals worth designing for:**

- [Castiron](https://findhomegrown.com/blog/castiron-alternative-food-vendors), which raised $6M, was acquired in November 2024 and wound down in late 2025; its vendors had to migrate or lose their stores. Bakers now weigh platform durability and data export.
- Pricing has polarized between flat subscriptions ($10–$18 / month, no sales cut) and per-order fees paid by the customer (Hotplate). Custom-cake bakers with $75–$400 tickets are sensitive to percentage fees.
- Real baker forms converge on the same rules: 50% deposit to book, full payment under $50–$100, 24–48 hour quote turnaround, a 48-hour window to accept a quote, allergen disclaimers, and "inspiration, not exact copy" design terms.
- Customer complaints about bakeries cluster on cakes not matching the reference photo, missed confirmations, and refund disputes after a deposit — all problems a shared, signed-off order record addresses.

## Gaps and opportunities

The opening is the customer half of a custom order: no top-rated app gives the customer a live order page with the design, the money owed and the pickup slot in one place.

| # | Gap in today's apps | Our answer (differentiator) |
| --- | --- | --- |
| 1 | Customers chase status by DM; bakers retype details | Shared order page both sides see, with a status timeline and in-order chat |
| 2 | Design disputes at pickup ("it didn't look like the photo") | Design board per order: inspiration photos, baker's sketch or mock, customer sign-off with timestamp; finished-cake photo at handoff |
| 3 | Deposits tracked by Venmo screenshots; payment status lives only in the baker's app | Built-in deposit and balance via Stripe, plus "paid offline" logging for cash, Zelle and Venmo |
| 4 | No capacity control; bakers overbook big weekends | Daily capacity by product type (e.g. 2 tiered cakes, 200 cake pops) and blocked dates shown to customers |
| 5 | Fixed product rules can't express real menus | Product templates with sizes, flavors, minimums (cake pops by the dozen, cupcakes by 6 or 12) and add-ons |
| 6 | Platform shutdowns strand bakers | Data export (CSV of orders and customers, photo archive) from day one |
| 7 | Percentage fees eat into $75–$400 tickets | Flat subscription for bakers; no platform cut on orders in the MVP |

**Positioning statement:** For home bakers who sell custom cakes, cake pops and cupcakes, the order book is the one link they send instead of a DM thread — unlike Bakesy, the customer gets a live order page; unlike Hotplate, every order can be one of a kind.

## Competitor feature check

Every useful feature found in competing apps is now covered: of the 28 features checked, 9 were already in the requirements, 15 were added or widened on 5 Dec 2026, Android is planned for Phase 2, and 3 stay out on purpose.

| Feature | Offered by | Status in this doc |
| --- | --- | --- |
| Shop page with photos, products and prices | [Bakesy](https://www.bakesy.app), Bakeshop, Hotplate | Covered (B-01, C-01) |
| Shop branding: logo, colors, cover photo | [Bakesy](https://www.bakesy.app) | Added (B-26) |
| Custom questions on the order form | [Bakesy](https://www.bakesy.app), [BakersTrack](https://bakerstrack.com/features) | Added (B-27) |
| Quote or invoice auto-filled from the request, with inspiration photos | [Bakesy](https://apps.apple.com/app/id1515139393) | Widened (B-05, B-28) |
| Automatic receipt for every payment, including cash | [Bakesy](https://www.bakesy.app) | Added (B-28, C-19) |
| Alert when the customer views a quote or invoice | [Bakesy](https://www.bakesy.app) | Added (B-29) |
| Cards plus Venmo, PayPal, Cash App, Zelle, cash | [Bakesy](https://www.bakesy.app) | Widened (B-10: PayPal and Cash App added) |
| Block dates and show availability | Bakesy, Bakeshop | Covered (B-09, C-04) |
| Pickup windows with a limit per slot | Hotplate, Bakeshop | Covered (B-09) |
| QR code for the shop | Bakesy | Covered (B-03) |
| Customer reviews and ratings on the shop | Bakesy | Raised to S (C-14) |
| Order tracking by stage; push notifications | Bakesy | Covered (lifecycle, B-13, C-10) |
| Terms the customer must accept, separate pickup and delivery terms, signature | [BakersTrack](https://bakerstrack.com/features) | Widened (B-30) |
| Partial payments | [Bake That Batter](https://www.g2.com/products/bake-that-batter/discuss) | Widened: deposit + balance covered; payment plan added (B-31) |
| Tips | Hotplate | Covered (B-24, C-17) |
| Customer SMS/email list and announcements | Hotplate | Added (B-36) |
| More than one pickup location | [Homegrown](https://findhomegrown.com/blog/best-platform-to-sell-bread-online) | Added (B-32) |
| Recipe, labor and overhead costing | CakeBoss, Bake Margin, Loafaly | Simple cost per order added (B-33); full recipe costing stays Phase 3 |
| Expenses and profit | CakeBoss, BakersHub | Added (B-34) |
| Ingredient and allergen labels | CakeBoss | Added (B-35) |
| Servings and cake-size guide | [Cake Slicer](https://apps.apple.com/app/id687079244) | Added (C-20) |
| Production or prep list | CakeBoss | Covered (B-17) |
| Sales reports | CakeBoss, BakersHub | Covered (B-18) |
| Web dashboard plus phone app | Bakeshop | Covered |
| Android app | Bakesy | Phase 2 |
| Inventory and shopping lists | CakeBoss, BakersHub | Out of MVP (Phase 3) |
| Weekly drops | Hotplate, Bakeshop | Out of scope: not a custom-order feature |
| POS and wholesale portal | BakeSmart | Out of scope: retail bakeries |

Two extras with no single competitor source were also added because bakers rely on them daily: calendar sync (B-37) and order search (B-38).

## Personas and MVP scope

The MVP serves one solo baker and that baker's customers; teams, multiple locations and marketplace discovery come later.

**Personas**

- **Maria, cottage-food baker (primary).** Bakes from home 15–30 orders a month alongside a day job. Takes requests through Instagram and texts. Pain: losing details in DMs, chasing deposits, double-booking Saturdays.
- **Jasmine, full-time cake artist (secondary).** 40–80 orders a month, tiered and wedding cakes up to $800. Pain: design disputes, last-minute changes, no-shows at pickup.
- **Dan, the customer.** Orders 1–3 times a year for a birthday or shower. Wants to know the price, whether the date is free, what the cake will look like, and when to pick it up. Will not create an account just to ask a question.

**Products in scope**

| Product | Ordering unit | Typical options | Typical rules |
| --- | --- | --- | --- |
| Custom cake | Each, by size or servings | Size (6", 8", 10"), tiers (1–3), shape, flavor, filling, frosting, colors, inscription, toppers | Lead time 7–14 days; 50% deposit; design sign-off required |
| Cake pops | Per dozen | Flavor, coating color, decoration level, sticks or bites, individual bagging | 1-dozen minimum; can match a cake's color palette |
| Cupcakes | Per 6, 12 or 24 (regular or mini) | Flavor, frosting, piping style, toppers, colors | 6-piece minimum; flavors limited per dozen |

**In scope for MVP:** guided setup for new bakers, iPhone and iPad layouts, order requests, quotes, deposits and balances, design board, pickup calendar and capacity, reminders, customer order page on the web (no customer app) with email-code sign-in, My orders and My account, payments made directly to the baker and confirmed in the app, optional tips, flat-fee local delivery, shop branding, quote-viewed alerts, customer announcements, servings guide, baker order list, basic sales summary, data export.

**Out of scope for MVP:** cookies, bread and other products; weekly drops; shipping and delivery routing (MVP delivery is a flat fee only); recipe costing and inventory; multi-staff accounts; marketplace or baker discovery; loyalty and promo codes; accounting sync; native customer app (Phase 3; customers use the web link); Android baker app (Phase 2).

## Functional requirements

Every order moves through one shared lifecycle, and each requirement below hangs off a stage of it. Priority: **M** = must have for MVP, **S** = should have, **C** = could have.

**Order lifecycle (both sides see the same status)**

1. **Requested** — customer submits a request with date, product, options and inspiration photos. A baker can also start an inquiry with only the customer’s email and a title; it shows as Initiated until the customer fills in the details, then becomes Requested.
2. **Quoted** — baker sends price, deposit amount and terms; the quote expires after a set window (default 48 hours).
3. **Booked** — customer accepts terms and pays the deposit; the pickup slot is held.
4. **Design approved** — customer signs off the final design on the design board.
5. **In production** — baker is baking; changes are locked after a cutoff (default 72 hours before pickup).
6. **Ready** — baker uploads the finished photo; balance is due if not already paid.
7. **Picked up** — handoff confirmed; the order closes. Delivery orders show Delivered instead, in the status and the change log.

Side exits: **Declined** (baker can't take it), **Expired** (quote not accepted), **Cancelled** (by either side, with the deposit policy applied).

*Diagram: An order is booked only when the deposit is paid (order lifecycle · 7 stages, 3 exits)*

Cancellation can happen at any stage after booking; the baker's deposit policy decides the refund.

### Baker app (iOS first, plus a web dashboard)

| ID | Requirement | Priority |
| --- | --- | --- |
| B-01 | Sign up and create a bakery profile through the guided setup (B-40): name, logo, cover photo, brand color, city, contact phone and email, pickup address (shown only after booking) and pickup instructions, policies, and Instagram, Facebook and YouTube links shown on the shop page so customers can see recent work | M |
| B-02 | Product setup for the three MVP types: sizes, flavors, fillings, frostings, add-ons, starting prices, minimums, lead time. The baker can add a new product in Settings › Products, and remove a product only when it isn’t on any order in progress | M |
| B-03 | Shareable order link and QR code that opens the customer request form; link for an Instagram bio | M |
| B-04 | Request inbox with new-request alerts; accept, decline with a reason, or ask a question | M |
| B-05 | Quote builder: line items, add-ons, discount, sales tax (only when the bakery has it turned on), deposit (percent or fixed), balance due date, quote expiry | M |
| B-06 | Order can hold more than one product (e.g. cake + 2 dozen cake pops + 12 cupcakes) on one pickup | M |
| B-07 | Design board per order: view customer inspiration photos, upload sketch or mock, request sign-off, see version history | M |
| B-08 | Pickup calendar (day, week, month) with order cards, color by status, and per-day capacity by product type | M |
| B-09 | Pickup windows (e.g. Sat 9–12 in 30-minute slots) with a limit per slot; blocked dates and vacations | M |
| B-10 | Payments: collect deposit and balance by card or Apple Pay (Stripe Connect); log offline payments (cash, Zelle, Venmo, PayPal, Cash App) | M |
| B-11 | Order detail with full spec, allergens, notes, payment status, chat thread, and change log. A visible Edit button opens the order for editing (not only the … menu); editing ends with Save, or Save & Send to send the customer the updated order. The change log reads “Status changed to Delivered” for delivery orders and “Picked up” for pickup orders | M |
| B-12 | In-order messaging with photo attachments; replaces DMs for that order; the customer is notified by email. Messages default to the channel used last with that customer (in-app, text or email), and the baker can switch channels before sending | M |
| B-13 | Status updates the customer sees; one tap to mark Ready (with photo) and Picked up or Delivered. While an order is Ready with money still due, a Record payment button sits above Mark picked up / Mark delivered on the order screen | M |
| B-14 | Automated reminders: quote expiring, deposit due, design approval due, balance due, pickup or delivery coming up; the baker sets when each is sent and quiet hours (sent by email; the baker gets a push alert) | M |
| B-15 | Manually add an order taken by phone or in person and send it to the customer to confirm. The delivery fee on a new order starts at the bakery’s flat fee and can be edited. Send asks whether to send by Message (text) or Email. The baker can also start a quick inquiry with just the customer’s email and a title (status Initiated); it becomes Requested once the customer adds the details | M |
| B-16 | Customer list with order history and notes (allergies, favorite flavors) | S |
| B-17 | Daily prep list: what to bake and decorate each day, totals by flavor (e.g. 48 vanilla cupcakes) | S |
| B-18 | Sales summary: orders, revenue, deposits held, balances outstanding, by month | S |
| B-19 | Portfolio gallery of past cakes, shown on the order page | S |
| B-20 | Refund a deposit in full or in part; cancellation policy applied automatically | S |
| B-21 | Export orders, customers and payments to CSV; download photo archive | M |
| B-22 | Order templates ("Smash cake package", "Baby shower set") for repeat requests | C |
| B-23 | Delivery settings: on or off, one flat fee, delivery radius or listed ZIP/postal codes, delivery slots that share daily capacity | M |
| B-24 | Tips: turn optional tipping on or off and set suggested amounts (e.g. 10%, 15%, 20%, custom); tips shown separately in sales | M |
| B-25 | Sales tax on or off per bakery, off by default because many states exempt cottage-food bakery sales (e.g. Texas); when on, the baker enters their rate and it's added to new quotes; time zone (US only for MVP; country and currency fields kept for later) | M |
| B-26 | Shop page branding: cover photo, logo, brand colors and short bio on the customer-facing page and on quotes | M |
| B-27 | Custom questions on the request form per product (text, choice, yes/no, photo), e.g. "Will the cake travel far?" | M |
| B-28 | Branded quotes, invoices and receipts, filled automatically from the request (including inspiration photos); a receipt is sent for every payment, including cash, Zelle and Venmo | M |
| B-29 | Alert when the customer opens a quote or invoice ("Dan viewed your quote") | M |
| B-30 | Terms by fulfillment type (general, pickup, delivery) that the customer must accept, with typed-name signature and timestamp | M |
| B-31 | Payment plan: split a large order (e.g. wedding cake) into up to 3 scheduled payments with automatic reminders | S |
| B-32 | More than one pickup location (e.g. home and a Saturday market), each with its own hours and slots | S |
| B-33 | Simple cost and profit per order: ingredients, packaging and labor entered as amounts; shows margin on the quote screen (baker only) | S |
| B-34 | Expense tracking with receipt photo and category; monthly profit = sales minus expenses | S |
| B-35 | Printable product labels for cottage-food rules: bakery name, ingredients, allergens and the state-required statement, from text the baker enters per product | S |
| B-36 | Announcements to opted-in customers (e.g. "Holiday dates are open"): sent by email in the MVP; once the customer app launches in Phase 3, app users get them in the app with a push alert. No text-message announcements | M |
| B-37 | Calendar sync: subscribe to orders in Apple or Google Calendar | S |
| B-38 | Search and filter orders by customer, date, status or product. The All orders list is sorted newest first. Each order card shows a Pickup or Delivery label, and its payment: the deposited and due amounts with the order status, or “Fully paid” when nothing is due. The payment line appears on every order that’s Booked or later and has a price: “Due $X” and “Deposited $Y” (stacked on two lines when the row is narrow) or “✓ Fully paid”; requests, quotes, declined and cancelled orders show no payment line. Order rows in every list (Orders, Today, Requests, Calendar) show no customer initials circle, so the name and details use the full width | M |
| B-39 | Text customer: one tap opens the baker’s texting app (Messages, WhatsApp, Google Voice or any other texting app on the phone; the default is set in Settings and can be changed each time) with the customer's number and a ready-made message (order link, ready for pickup, balance reminder or blank); the baker reviews and sends from their own phone and plan; logged on the order | M |
| B-40 | Guided setup for a new baker after first sign-in: bakery details, products and prices, pickup times and capacity, deposits and policies, sales tax / delivery / tips / time zone, payment methods, customer reminders, social links, then the shop link and QR code (see New baker setup) | M |
| B-41 | "Finish setting up" checklist on the dashboard until done: logo, pickup address, connect Stripe, social links, share shop link; each item opens the right screen | M |
| B-42 | Today home screen layout, top to bottom: a header with the bakery logo, bakery name, city and plan badge (Free plan or Pro); one row of four compact tiles, each with an icon and short label above the amount: Paid (this month), Due (balances outstanding), Deposits (held) and Requests (new), where the Due and Deposits tiles open the Not fully paid page (B-44); three compact quick-action buttons, each with its icon beside the label: New order, Share shop and Announce; then the "Finish setting up" checklist (B-41) while incomplete, today's pickups and deliveries, and other order groups. Tiles shrink long amounts to fit on one line, and screen readers read each tile's full name and value. | M |
| B-43 | Baker reminder notifications: a push notification 3 days and 1 day before each order’s due date, each turned on or off in Settings | M |
| B-44 | Not fully paid page, opened from the Due or Deposits tile on Today: every order that still owes money (status Booked or later, still active, balance above zero), soonest pickup or delivery first. A summary card at the top shows total deposited and total due. Each order tile shows the order number and customer, pickup or delivery date and time, Deposited (everything paid so far: refunds subtracted, tips not counted), Due (the remaining balance) and the status badge; tapping a tile opens the order. With nothing owed, the page says “All paid up”. Deposited + Due always equals the order total; the Deposits tile on Today still adds up only payments marked as a deposit, so its total can differ from this page’s | M |
| B-45 | Free plan limit: 10 new orders per calendar month in the bakery’s time zone, counting orders the baker enters and requests sent from the shop link; declined and cancelled orders still count. The server is the authority (a database trigger refuses the 11th order) and the app checks the same limit first. The count is stored on the server, so reinstalling or offloading the app doesn’t reset it. New order shows “N free orders left this month” with See Pro when 3 or fewer are left; at the limit it says the month’s free orders are used up, offers Upgrade to Pro and disables Save/Send. If the server refuses an order the app already accepted (e.g. requests that arrived while offline), that order is set aside so everything else keeps saving, the baker sees an alert naming it with See Pro, and after upgrading it’s added back and saved automatically (set-aside orders are kept only until the app is closed) | M |
| B-46 | Crumbook Pro purchase: monthly ($12.99) or yearly ($119) through Apple StoreKit 2, with prices shown from the App Store in the baker’s local currency. Each purchase is tied to the bakery, so one subscription can’t unlock more than one bakery. The app-store Edge Function checks Apple’s signature and records Pro in the server-only bakery\_plans table; renewals, expiries and refunds arrive through App Store Server Notifications v2, so Pro ends on the server even if the app isn’t opened. Restore purchases links an active subscription on the baker’s Apple Account to the bakery. The app reads Pro status from the server when the bakery loads and on every refresh, so it survives restarts, reinstalls and sign-out; a purchase the app couldn’t confirm (offline, or closed first) is confirmed the next time the bakery loads. Testing uses a Sandbox account or TestFlight; Xcode StoreKit configuration purchases can’t be confirmed by the server | M |
| B-47 | Delete order (Pro only): on Pro, the order’s ⋯ menu has Delete order, with a confirmation that it permanently removes the order with its payments, messages, photos and history, can’t be undone, and doesn’t notify the customer. On the free plan the menu shows “Delete order · Pro” with a lock; tapping it explains why and offers See Pro, Cancel order instead (while the order is in progress) and Not now. The server refuses order deletes for bakeries without active Pro, from the app or the API (deleting a whole bakery and admin work with the service key or SQL Editor are still allowed). If the server refuses a delete, the order is put back on the phone. The Requests tab has no Delete option | M |

### New baker setup (B-40)

A new baker signs in with their email, chooses "I'm new to Crumbook", and is walked through eight short steps before reaching the dashboard. Every bakery setting can be set here, with sensible defaults filled in. Every step saves as they go, optional steps can be skipped, and everything can be changed later in Settings.

| Step | Screen | What the baker sets | Required |
| --- | --- | --- | --- |
| 0 | Welcome | Overview of what setup covers (about 5 minutes) | — |
| 1 | Your bakery | Name, city and state, short bio, logo, cover photo, brand color, pickup address (hidden until booking), contact phone and email shown to customers; shop link created from the name and editable | Name and city |
| 2 | What you make | Turn on custom cakes, cake pops and/or cupcakes; starting price, minimum order and lead time for each (starter sizes and flavors included); a Customize link opens sizes, tiers, flavors, frosting and order-form questions | At least one product |
| 3 | Pickup times and capacity | Pickup days, start and end time, slot length, orders per slot, most cakes or pieces per day, pickup instructions, blocked dates and vacations | At least one day |
| 4 | Deposits and policies | Deposit %, pay-in-full threshold, quote expiry, change cutoff, cancellation, general, pickup, delivery, allergen and design-likeness terms (pre-filled); require a typed-name signature on or off | Yes (defaults allowed) |
| 5 | Sales tax, delivery and tips | Charge sales tax on/off (off by default) and rate when on; delivery on/off with flat fee and radius or a list of ZIP codes; optional tips with suggested amounts and a custom amount; time zone | Yes (defaults allowed) |
| 6 | How you get paid | Cash, Zelle, Venmo, PayPal, Cash App, pay at pickup; Connect Stripe for cards (optional) | Can skip |
| 7 | Customer reminders | Turn each email reminder on or off (quote expiring, deposit due, design approval due, balance due, pickup or delivery coming up); when each is sent; quiet hours | Can skip (defaults on) |
| 8 | Show your recent work | Instagram, Facebook and YouTube links | Can skip |
| Done | Your shop is ready | Shop link and QR code with Copy and Share, then Go to my dashboard | — |

After setup, the dashboard shows a "Finish setting up" checklist (B-41) until every item is done. Sales tax defaults to off because many states exempt cottage-food bakery sales, such as Texas; the setup screen says so and notes that Crumbook doesn't give tax advice. Every setting chosen in setup can be changed later in Settings: Branding and contact, Products, Availability, Policies, Payment methods, Tips, Delivery, Sales tax and time zone, Reminders, and Social links.

### iPad experience (I-01 to I-15)

On iPad, Crumbook uses the wider screen to keep the order list, the open order and its design in view together, so a baker can quote, plan and bake without going back and forth. It is the same app, account and Pro subscription as on iPhone. Screens: [Crumbook for iPad](https://claude.ai/artifact/NU2wha4yZFBSMZEspiQ8yG).

**Layout by window width.** The layout follows the width of the Crumbook window, not the device, because iPad windows can be resized.

| Window width | Where it happens | Layout |
| --- | --- | --- |
| 1,000 pt or more | iPad in landscape, full screen | Side menu, list and open order together |
| 700 to 999 pt | iPad in portrait, or a large window | List and open order; the side menu opens from a button |
| Under 700 pt | Small window beside another app | The iPhone layout with the tab bar |

| ID | Requirement | Priority |
| --- | --- | --- |
| I-01 | Three layouts by window width, as above. Turning the iPad or resizing the window keeps the open order, scroll position and any unsaved text. At the largest accessibility text sizes, side-by-side columns stack into one | M |
| I-02 | Side menu replaces the tab bar at 700 pt and wider: Today, Requests (with the new count), Orders, Calendar, Customers, Kitchen view (once I-10 ships), Products, Share shop and Settings, with the bakery logo, name, city and plan at the top. It can be hidden | M |
| I-03 | Today in two columns: the four tiles from B-42 across the top; today’s pickups and deliveries by time, with a design photo and any allergy, and the next 7 days on the left; requests that need a quote and orders waiting on customers on the right. The setup checklist (B-41) sits at the top of the right column until done | M |
| I-04 | Orders beside the open order: tapping an order opens it next to the list, and the list keeps its search, filter and position. At 1,000 pt and wider the order itself has two columns: customer, next step, details and change log; then design, payments and messages | M |
| I-05 | Request beside its quote: photos, answers, allergies and that day’s capacity stay visible while the baker builds the quote. The draft saves as they type and is still there after leaving the screen | M |
| I-06 | Calendar with order names in each day, blocked and full days marked, and a panel for the selected day showing capacity by product, its orders, Block day and Add order | M |
| I-07 | Design board on one screen: inspiration photos on the left, the current design large in the middle, versions and pinned notes on the right | M |
| I-08 | New order, setup, Settings and Pro screens use a centered column no wider than 700 pt, so forms don’t stretch. Setup step 1 shows the shop page preview beside the form at 1,000 pt and wider | M |
| I-09 | Text and Call check what this iPad can do. If it can’t send texts, Text offers Copy message, Email, and a QR code that opens the ready-made message on the baker’s phone. If it can’t call, Call shows the number to copy | M |
| I-10 | Kitchen view for the counter: today’s orders as large cards with time, product, inscription, allergy and prep steps to tick off, plus tomorrow’s prep. Buttons are at least 60 pt tall, the screen stays on, and prices and contact details are hidden. Uses the prep list (B-17) | S |
| I-11 | Draw with Apple Pencil or a finger on the design board, on a blank page or over a photo. Each send saves a new version; earlier versions can’t be changed | S |
| I-12 | Show customer: turns the design board into a full-screen page for in-person visits that hides costs, notes and other orders. The customer can approve by typing their name; the change log records it as approved in person | S |
| I-13 | Drag an order to another day to move it. The app shows that day’s capacity, refuses blocked dates, warns when the day is full, and asks the baker to confirm before it saves and emails the customer | S |
| I-14 | Drag photos in from Photos, Files or Safari onto a design board. Keyboard shortcuts: ⌘N new order, ⌘F search, ⌘1 to ⌘5 for the first five menu items, ⌘Return to send. Pointer hover works with a trackpad | S |
| I-15 | iPhone and iPad signed in together show the same data: a change on one appears on the other within 5 seconds when both are online. If the same field was changed on both, the app shows both values and asks which to keep | M |

**Build notes**

- Use NavigationSplitView with one shared selected-order value, replacing the separate navigation stack inside each tab. It works on iOS 17, the current minimum.
- Choose the layout from the window’s width and size class, never from the device type. Apple now lets [iPhone app windows resize too](https://developer.apple.com/documentation/technotes/tn3192-migrating-your-app-from-the-deprecated-uirequiresfullscreen-key), so the same code covers both.
- Leave out UIRequiresFullScreen, which is deprecated. The Xcode project already allows all four iPad orientations and generates a launch screen.
- Status and grey text need darker shades than the current theme to reach 4.5:1 contrast; the iPad screens use them, and iPhone should match.

**Ready to ship when**

- [ ] Every M screen works on iPad mini, 11-inch and 13-inch, in portrait, landscape and a window under 700 pt
- [ ] A half-written quote survives rotating the iPad and resizing the window
- [ ] Text, Call and photo upload work on a Wi-Fi-only iPad
- [ ] An order edited on iPhone updates on iPad without a manual refresh
- [ ] VoiceOver reads the menu, then the list, then the open order
- [ ] App Store Connect has at least one [13-inch iPad screenshot](https://developer.apple.com/help/app-store-connect/reference/screenshot-specifications) (2064 × 2752 px, or 2752 × 2064 in landscape)

### Customer experience (web link for MVP; customer app in Phase 3)

| ID | Requirement | Priority |
| --- | --- | --- |
| C-01 | Open the baker's link with no account: cover, logo, description and city; a request button named for what the baker sells; Recent work with Instagram, Facebook and YouTube buttons; a "What I make" list that expands in place, where each product shows its starting price, minimum and lead time and opens the request form with that product chosen; and Good to know (pickup area, delivery radius and fee, deposit, allergen note, contact). With no products on, the page says the baker isn't taking new orders | M |
| C-02 | Request form per product: product choice, the product's options with price add-ons, quantity, guests, inscription, pickup or delivery, date, a pickup time from the baker's pickup windows, the baker's own questions, allergies (with the baker's allergen note), other details, and contact (name, mobile, email; signed-in customers see their email with "Not you?"). Shows the starting price and an estimate, and says it's a request, not a booking | M |
| C-03 | Upload up to 10 inspiration photos with notes per photo ("this color", "this topper") | M |
| C-04 | Unavailable or fully booked dates are greyed out before submitting | M |
| C-05 | Verify with a 6-digit code sent by email (no password), with Resend and "Change email or edit my request"; signed-in customers skip it. "Keep me signed in on this device" is on by default. An order link opened while signed out shows "Sign in to see your order", and the short links bakers text resolve to the full order. Customers see an order only when its email matches the one they signed in with | M |
| C-06 | Live order page: status timeline with a button for the next step, pickup or delivery time and address (address shared once booked, Open in Maps), order details with Edit while still a request, payments (total, paid, balance due date), latest message with a new-message count, the baker's contact, and Place another order. The page refreshes when the customer returns to the tab | M |
| C-07 | Review the quote (line items, tax if any, total, deposit, balance due date, days until it expires), tick each term (deposit and cancellation, pickup, delivery, allergens, design likeness), type their full name to sign when the baker requires it, then pay the deposit (C-26) | M |
| C-08 | Approve the design or request changes, with comments pinned to the image | M |
| C-09 | Pay the balance, with an optional tip, the same way as the deposit (C-26), or choose pay at pickup or delivery when the baker allows | M |
| C-10 | Email notifications for each status change and reminder, plus texts the baker sends from their own phone; add pickup to Apple or Google calendar | M |
| C-11 | Request changes to a quote (message, photo, date, quantities, allergies, pickup or delivery); the quote is withdrawn until the baker re-quotes. Before a quote, edit the request directly. Customers can update their own name and mobile on any order | M |
| C-12 | Cancel a request before it's booked, after a confirmation; once booked, cancellation goes through the baker per their policy | M |
| C-13 | My orders across every bakery the customer uses, with a New Order shortcut for each bakery (C-22) | M |
| C-14 | Leave a rating and a photo after pickup, shown on the baker's page with the baker's approval | S |
| C-15 | Native customer app (Phase 3, not MVP): same order page, push notifications, saved bakers, one-tap reorder; the web link stays for one-time buyers | Phase 3 |
| C-16 | Choose pickup or delivery; for delivery, enter an address, see the flat fee and pick a delivery slot | M |
| C-17 | Optional tip at balance payment, with suggested amounts and "no tip" as an equal choice | M |
| C-18 | Prices shown in US dollars, dates and times in the baker's time zone | M |
| C-19 | Receipts for every payment (also emailed) plus the quote or invoice, each printable or saved as PDF; an All receipts page lists every paid order | M |
| C-20 | Servings guide on the request form: suggests a cake size or count from the number of guests | M |
| C-21 | Crumbook home (crumbook.app): returning customers enter their email and a 6-digit code to find all their orders; signed-in customers go straight to My orders. A short "Are you a baker? Get the app" box links to the App Store | M |
| C-22 | My orders landing page (crumbook.app/me): a greeting with how many orders need the customer; Your bakeries, each with New Order; then Needs your action (review a quote, pay a deposit, approve a design, or a new baker message from the last week), Upcoming and Past orders. Each card shows the title; order number and pickup or delivery time, plus the bakery when the customer orders from more than one; what's next; and a status pill | M |
| C-23 | Account on every signed-in page: a top bar with Crumbook or "‹ My orders" on the left and My orders plus the customer's initials on the right. The initials open My account: name, email and phone with Edit; email preferences (order updates always on, news on or off for each bakery); Receipts; and Sign out | M |
| C-24 | Edit my details: name and mobile, saved at every bakery the customer uses (editable after their first order), and sign-in email. A new email is confirmed with a code sent to it; with secure email change on, the current email confirms too. Until then they keep signing in with the old email | M |
| C-25 | Delete my account, after a confirmation step: signs the customer out and removes their email and phone from every bakery; bakers keep the name, orders and payments for their records | M |
| C-26 | Pay the baker directly: choose Zelle, Venmo, Cash App, PayPal or cash (whichever the baker accepts), copy the baker's handle, add an optional note, then tap "I've sent $X" or plan a cash handover. The order shows "waiting for the baker to confirm" until the baker records the payment in the app, which books the order and sends the receipt. Card payments through Stripe follow once connected | M |
| C-27 | When the bakery has used its free plan’s orders for the month (B-45), sending a request shows “This bakery isn’t taking new orders this month. Please contact them directly.” The shop page doesn’t warn ahead of time in the MVP | M |

### Shared business rules

- A slot is held only once the deposit is paid; unpaid quotes do not block capacity.
- Default deposit 50%; orders under a baker-set amount (default $75) require full payment.
- Design changes after approval and any change after the cutoff need the baker's acceptance.
- Allergen disclaimer and "inspiration, not an exact copy" clause are shown and accepted before payment.
- Every money event, status change and approval is timestamped in the change log and visible to both sides.

* Tips are optional, offered only at balance payment, and go 100% to the baker.
* Delivery is a flat fee within the baker's radius; the slot works like a pickup slot and counts against the same capacity.

- Sales tax is added to a quote only when the bakery has it turned on; quotes already sent keep the tax they were sent with.

## Data model (core entities)

| Entity | Key fields | Relations |
| --- | --- | --- |
| Baker | name, logo, cover photo, brand color, city, contact phone and email, pickup address, pickup instructions, Instagram, Facebook and YouTube links, timezone, policies (deposit %, full-pay threshold, cutoff hours, cancellation, delivery fee and radius, tips on or off and suggested amounts), reminder settings (on/off, timing, quiet hours), baker due-date notifications (1 day and 3 days before, each on or off), default texting app, country, currency, charges sales tax (on/off, default off), sales tax rate, setup completed, Stripe account | has Products, Availability, Orders, Customers |
| Product | type (cake, cake pops, cupcakes), name, unit, minimum, lead time days, base price, photos | has OptionGroups |
| OptionGroup / Option | group (size, flavor, filling, frosting, coating, add-on), option name, price delta, required, max picks | belongs to Product |
| Availability | date, slot start/end, slot limit, capacity per product type, blocked flag | belongs to Baker |
| Customer | name, phone, email, notes, allergies | has Orders |
| Order | number, status, event date, pickup slot, servings, inscription, allergies, fulfillment (pickup or delivery), delivery address, delivery fee, tip, total, deposit due, balance due, quote expiry, created at (set by the server, so it can’t be backdated; counts toward the free plan’s monthly limit) | has OrderItems, DesignBoard, Payments, Messages, Events |
| OrderItem | product, chosen options, quantity, line price | belongs to Order |
| DesignBoard / DesignAsset | asset type (inspiration, sketch, final), image, notes, version, approved at, approved by | belongs to Order |
| Payment | kind (deposit, balance, tip, refund), method (card, Apple Pay, cash, Zelle, Venmo, PayPal, Cash App), amount, status, Stripe id | belongs to Order |
| Message | sender, text, attachments, read at | belongs to Order |
| OrderEvent | type (status change, change request, approval, payment), actor, timestamp, before/after | belongs to Order (audit log) |
| User (login) | id, phone, email, role (baker, customer), created at, last login | one Baker profile or one Customer profile; managed by Supabase Auth |
| SavedBakery | customer, baker, added at (when the customer opened that baker's link) | links Customer to Baker; lets one customer account see orders from several bakeries (on the web now, in the app from Phase 3) |
| Subscription | plan (free, pro monthly, pro yearly), source (Apple, Stripe web), status (active, expired, refunded), product id, Apple original transaction id, expires at; stored in the server-only bakery\_plans table, which the baker can read but not change, and updated by the app-store Edge Function and App Store Server Notifications; one subscription unlocks one bakery | belongs to Baker |
| ReferralCode | code (e.g. MARIA10), share link, active flag | one per Baker |
| Referral | referrer baker, referred baker, code used, signed up at, status (signed up, paid first month, rewarded, void), reward type (free month), reward route (Apple offer code, Stripe credit, RevenueCat grant), rewarded at | links two Bakers; reward only after the referred baker's first paid month |
| PaymentMethodSetting | method (card via Stripe, Zelle, Venmo, PayPal, Cash App, cash), handle or instructions shown on quotes, enabled flag | belongs to Baker; offline payments are confirmed by the baker |
| PolicyAcceptance | policy type (deposit, cancellation, allergen, design likeness), policy version text, accepted at, accepted by | belongs to Order; proof in disputes |
| DeviceToken | push token, platform (iOS, later Android), app (baker; customer from Phase 3), last seen | belongs to User; used for push alerts |
| Notification | channel (push to baker, email to customer, text from baker's phone), template (quote sent, deposit due, pickup tomorrow, new message), sent at, delivery status, opt-out flag | belongs to User and Order; log of reminders sent |
| QuickReply | title, text with the baker's order link, for pasting into Instagram or Facebook DMs | belongs to Baker |
| FormQuestion / FormAnswer | product, question text, type (text, choice, yes/no, photo), options, required, order; answer value per order | questions belong to Product; answers belong to Order |
| PickupLocation | name, address (hidden until booking), hours, slot length, slot limit | belongs to Baker; Availability and Order point to it |
| Document (quote, invoice, receipt) | type, number, PDF file, sent at, first viewed at, view count | belongs to Order; a receipt also links to its Payment |
| PaymentPlanItem | sequence (1–3), amount, due date, status (due, paid, late) | belongs to Order; paid by a Payment |
| OrderCost | ingredients, packaging, labor hours and rate, other; computed margin | one per Order; baker only |
| Expense | date, amount, category (ingredients, packaging, equipment, fees, other), vendor, receipt photo, note | belongs to Baker |
| ProductLabel | ingredients, allergens, required statement text, label size | one per Product |
| Review | rating (1–5), text, photo, approved by baker, published at | belongs to Order and Baker |
| Announcement | channel (email in MVP; in-app with push for customer-app users from Phase 3), subject, text, audience (opted-in customers), sent at, count sent | belongs to Baker; Customer gains a marketing opt-in flag and date |
| CalendarFeed | secret feed URL token, created at, revoked flag | one per Baker |

## Non-functional requirements

- **Platforms:** baker app on iOS 17+ (iPhone and iPad; on iPad it runs in every orientation and window size, with its own side-by-side layouts, see iPad experience) plus a responsive web dashboard; customers use a mobile web page with no install for every task in the MVP; a native customer app follows in Phase 3.
- **Performance:** customer order page loads in under 2 seconds on 4G; photo upload of 10 images under 30 seconds with compression to about 2 MB each.
- **Reliability:** 99.5% uptime; offline read of the baker's calendar and today's orders; queued actions sync when back online.
- **Security and privacy:** card data handled only by Stripe (PCI SAQ-A); customer order links use unguessable tokens plus an email code; bakers' home address hidden until booking; data encrypted at rest; account and data deletion on request.
- **Compliance:** cottage-food rules vary by state, so the app stores and shows the baker's own label and disclaimer text rather than giving legal advice; sales tax is off by default, and the baker turns it on with their rate only if their state or city requires it.
- **Accessibility:** WCAG 2.1 AA on the customer web page; Dynamic Type and VoiceOver in the iOS app.
- **Notifications:** push for bakers; email for customers, with opt-out; personal texts go from the baker's own phone; quiet hours respected.
- **Localization:** US only for MVP: English, US dollars, US date and phone formats, sales tax on or off per baker. Strings stay translatable and currency is stored per bakery so other countries can be added in Phase 3.
- **Portability:** full CSV and photo export at any time.

## Tech stack and setup

The MVP runs on a small set of hosted services, most with free tiers until launch; no texting service is needed in the MVP: automatic messages go by email and push, and bakers send personal texts from their own phone and plan. Prices below were checked on 1 Dec 2026 and should be rechecked before purchase.

### Business and legal setup

| Item | Why | Rough cost |
| --- | --- | --- |
| LLC + EIN (tax ID) | Stripe and Apple (as an organization) ask for a legal business | About $50–$500 one-time, by state |
| Business bank account | Receives subscription revenue and Stripe platform payouts | Free to low |
| Apple Developer Program | Already registered; move to the LLC if the company name should show on the App Store | $99 / year |
| Google Play Console (Phase 2) | Android apps | $25 one-time |
| Privacy policy and terms of service | Required by the App Store and Stripe; US state privacy laws apply (e.g. California); GDPR applies once EU markets are added | Template, or about $100–$500 for a lawyer review |

### Online presence

| Item | Choice | Rough cost |
| --- | --- | --- |
| Domain | One short brand domain; baker links as `yourdomain/bakery-name` | About $12–$20 / year |
| Marketing website | Landing page, pricing, FAQ, baker sign-up, waitlist, privacy and terms pages | Free to about $20 / month (Framer, Webflow, or part of the Next.js app) |
| Business email | Support and sender address on the domain | About $6 / user / month (Google Workspace) |

### Application stack

| Layer | Choice | Notes |
| --- | --- | --- |
| Mobile app (baker; customer app in Phase 3) | React Native with Expo | One codebase for the iOS baker app now, Android in Phase 2 and the customer app in Phase 3; Swift/SwiftUI is the alternative if iOS-only |
| Customer web page and baker web dashboard | Vite + React + TypeScript on Firebase Hosting (crumbook.app), using the same Supabase project as the iOS app | Customers order from a link with no install |
| Database, auth, file storage | Supabase (Postgres, phone/email login, storage for design photos) | Free tier to build; Pro $25 / month at launch |
| Payments | Stripe Connect (Express or Standard accounts) | Bakers are paid straight to their own bank; US dollars for MVP, multi-currency ready for later |
| Baker subscription billing | Apple in-app purchase with StoreKit 2 (app.crumbook.baker.pro.monthly and app.crumbook.baker.pro.yearly, one subscription group), verified by the Supabase Edge Function app-store; web checkout via Stripe Billing can come later | See the Apple rule below |
| SMS | Not in MVP: bakers text from their own phone (iOS Messages); add Twilio or Telnyx with US 10DLC registration later if needed | Login codes and reminders go by email in the MVP |
| Email | Resend (or Postmark / SendGrid) with SPF, DKIM and DMARC on the domain | Quotes, receipts, reminders |
| Push notifications | Apple Push Notification service via Expo or Firebase | Free; main channel for app users |
| Images | Supabase Storage with resizing, or Cloudinary | Compress to about 2 MB before upload |
| Errors and analytics | Sentry (crashes), PostHog (funnels, retention) | Free tiers |
| Builds and release | Expo EAS, TestFlight, App Store Connect | Free to $19 / month |
| Localization | i18next plus a translation service (Lokalise or Crowdin) | Strings kept translatable in MVP; translations added in Phase 3 |
| Code, design, support | GitHub, Figma, Crisp or a shared inbox | Free tiers |

### Payments detail (Stripe Connect)

- Card processing is paid on each order (about 2.9% + 30¢ in the US; varies by country).
- Express accounts add $2 per monthly active account plus 0.25% + 25¢ per payout; Standard accounts avoid these Connect fees but bakers manage their own Stripe dashboard.
- Currency conversion fees (1–2%) only apply once non-US markets are added.
- Tips and delivery fees flow through the same order payment to the baker.

**Apple rule to design around:** customers paying bakers for cakes is a physical-goods payment and goes through Stripe. Bakers paying us for the Pro subscription inside the iOS app is a digital service, which Apple generally requires to go through in-app purchase (15–30% commission). Decided: Pro is sold through Apple in-app purchase with StoreKit 2 (B-46). Setup: create both subscriptions in App Store Connect in one subscription group; run the migrations 20261221000000\_free\_plan\_limit.sql then 20261221000001\_pro\_only\_order\_deletes.sql; deploy the app-store function with --no-verify-jwt; set its secrets APP\_BUNDLE\_ID and APP\_APPLE\_ID (until APP\_APPLE\_ID is set, only Sandbox and TestFlight purchases are accepted); point App Store Server Notifications (version 2, Production and Sandbox) at the function’s URL. Full steps are in supabase/functions/app-store/README.md.

### SMS detail (for later; not used in the MVP)

- Twilio US SMS starts at $0.0083 per segment plus carrier fees of about $0.0035–$0.0045 per message; Telnyx starts at $0.0040 outbound with free inbound.
- US 10DLC registration: $4.50 one-time brand fee for sole proprietor or low-volume brands, plus $1.50–$10 / month per campaign. Approval can take weeks, so start early.
- International SMS costs far more (e.g. about $0.04 per message to the UK, $0.075 to Brazil). Outside the US, use push and email first and keep SMS for login codes and pickup or delivery reminders.

### Email detail

Resend's free plan covers 3,000 emails a month (100 a day); paid plans start at $20 / month for 50,000 emails. Verify the sending domain (SPF, DKIM, DMARC) so quotes and receipts don't land in spam.

### Launch budget (estimate)

| Stage | Cost |
| --- | --- |
| One-time setup (LLC, domain, legal templates) | About $200–$800 |
| Monthly while building | About $0–$30 (free tiers) |
| Monthly at about 50 active bakers | About $45–$90 (Supabase $25, hosting up to $20, email up to $20; no texting costs in the MVP), plus Stripe per-baker fees if using Express accounts |

### Setup order

1. Form the LLC and get an EIN; open a business bank account.
2. Register the domain and set up business email.
3. Open Stripe (Connect) early — account verification can take a few days.
4. Create the Supabase project, GitHub repo and Expo / Vercel accounts.
5. Publish the landing page with a waitlist and recruit 5–10 pilot bakers.
6. Build the MVP; beta test through TestFlight and the web link.
7. Submit to the App Store with privacy labels, policies and screenshots ready.

## Monetization

Flat subscription for bakers, no platform cut on orders; the baker pays standard Stripe processing.

| Plan | Price (proposed) | Includes |
| --- | --- | --- |
| Free | $0 | 10 new orders per calendar month (B-45), order link, calendar, offline payment logging |
| Pro | $12.99 / month or $119 / year (“2 months free”) | Unlimited orders, deleting orders, online deposits and balances, design board and sign-off, automatic reminders, capacity rules |
| Studio (phase 2) | $24.99 / month | Staff seats, prep lists, sales reports, custom domain |

This sits between MyCustomBakes ($10) and Bakesy Premium ($17.99) and avoids Hotplate-style per-order fees on high-ticket cakes. Customers never pay to use it. Today only unlimited orders and deleting orders are limited to Pro; the other Pro features on the paywall also work on the free plan.

Subscriptions bought inside the iOS app go through Apple in-app purchase (see Tech stack and setup); the same plans can also be sold on the website.

## Success metrics (first 6 months after launch)

| Metric | Target |
| --- | --- |
| Bakers who send their first quote within 7 days of sign-up | 60% |
| Requests that become booked (deposit paid) | 45% |
| Orders with design sign-off before pickup | 80% |
| Free to Pro conversion within 60 days | 15% |
| Baker retention at month 3 | 70% |
| Customer order page rating (thumbs up after pickup) | 90% |

## Roadmap

| Phase | Window | Scope |
| --- | --- | --- |
| MVP | Months 0–4 | Everything marked M above: iPhone and iPad layouts, request form with custom questions, quotes, branded invoices and receipts, signed terms, order search, shop branding, quote-viewed alerts, customer announcements, servings guide, deposits, design board, calendar and capacity, reminders, customer order page on the web, optional tips, flat-fee delivery, export |
| Phase 2 | Months 5–8 | S items: iPad extras (kitchen view, Apple Pencil, in-person approval, drag to reschedule, keyboard shortcuts), prep list, customer list, sales summary, change requests and re-quotes, portfolio, payment plans, extra pickup locations, cost per order, expenses, labels, calendar sync, Android baker app, automated texts through Twilio if pilot bakers need them |
| Phase 3 | Months 9–12 | Native customer app (iOS, then Android) with push and saved bakers, more products (cookies, cakesicles), delivery zones and distance-based fees, staff seats, recipe costing, promo codes, first non-US countries and languages |

## Risks and mitigations

| Risk | Mitigation |
| --- | --- |
| Bakers won't move customers off Instagram DMs | Order link built for the Instagram bio; manual order entry (B-15) that sends the customer a confirm link |
| Customers abandon at verification | No account to browse or request; verification only at submit, by one email code |
| Disputes over deposits and designs | Signed-off design, accepted terms and the change log are the shared record both sides see |
| Stripe onboarding friction for hobby bakers | Offline payment logging works from day one; Stripe is optional until the baker wants online deposits |
| Bakesy adds a customer app | Win on the design board, capacity rules and multi-product orders; ship fast on the customer page |
| Apple requires in-app purchase for the Pro subscription bought in the iOS app | Decided: StoreKit 2 in-app purchase, priced with the commission in mind (B-46); a web checkout can be added later |
| Customers miss reminder emails | Baker can text any customer from their own phone in one tap (B-39); add automated texts through Twilio in a later phase if pilots need them |

## Decisions

| Question | Decision |
| --- | --- |
| Customer side: web only, or a native app from day one? | Web link only for the MVP: customers do every task (request, pay, approve design, chat, track) on the web page. The native customer app comes in Phase 3, after the baker app is live. |
| Launch market | US only for MVP (English, US dollars, sales tax on or off per baker); other countries come in Phase 3. |
| Tip at balance payment | Yes, optional; the baker can turn it off. |
| Delivery | Included as a flat fee set by the baker, with no routing. |
| Text messages in the MVP | Option A: no texting service. Bakers text customers from their own phone (B-39); sign-in codes, reminders and notifications go by email, with push alerts to the baker. Automated texts (Twilio) can be added later if pilot bakers need them. |
| Sales tax | Off by default, since many states exempt cottage-food bakery sales (e.g. Texas). Each bakery can turn it on in setup or Settings and enter its rate. |
| App name and icon | The app is named Crumbook; the iOS bundle ID is app.crumbook.baker. The app icon is a two-tier birthday cake with a lit candle, with a chocolate letter C on the bottom tier that has a bite out of its top end and crumbs falling, on a butter-yellow background (#F7C948; chocolate #6B3E2E). It has no words, so it stays clear at the smallest sizes (Settings, Spotlight). It ships as a 1024×1024 PNG with no transparency in the Xcode AppIcon set; iOS rounds the corners. The logo uses the same two-tier cake: with "Crumbook" lettered on the cake for square spaces, or with the name beside it for wide spaces. |
| iPad | iPad gets its own layouts in the MVP (I-01 to I-09 and I-15) instead of the iPhone layout. Kitchen view, Apple Pencil, in-person approval, drag to reschedule and keyboard shortcuts (I-10 to I-14) follow in Phase 2. |

## Sources

Research as of 30 Nov 2026: [Bakesy on the App Store](https://apps.apple.com/us/app/id1515139393) · [Bakesy subscription prices (Adapty)](https://adapty.io/paywall-library/bakesy/) · [Bakesy Google Play reviews](https://grand-screen.com/apps/bakesy-home-bakery-biz-app/reviews/) · [Hotplate pricing](https://www.hotplate.com/pricing) · [How Hotplate works](https://help.hotplate.com/en/articles/13730387-how-hotplate-works) · [Cottage food software guide (The Food Corridor)](https://www.thefoodcorridor.com/blog/the-honest-guide-to-cottage-food-software-what-actually-works-and-how-to-pick-the-right-one/) · [Cottage food platform comparison (Homegrown)](https://findhomegrown.com/blog/cottage-food-platform-comparisons) · [Castiron shutdown (Homegrown)](https://findhomegrown.com/blog/castiron-alternative-food-vendors) · [CakeBoss on Capterra](https://www.capterra.com/p/127935/CakeBoss/) · [CakeBoss on G2](https://www.g2.com/products/cakeboss) · [Bakery software roundup (Homebase)](https://www.joinhomebase.com/blog/bakery-management-software) · [Bakeshop on the App Store](https://apps.apple.com/us/app/id6760124708) · [Typeform cake order template](https://www.typeform.com/templates/custom-cake-order-form) · Example baker forms on Jotform and Tally (deposit and quote terms)

Tech stack pricing as of 1 Dec 2026: [Twilio US SMS pricing](https://www.twilio.com/en-us/sms/pricing/us) · [Twilio A2P 10DLC fees](https://support.twilio.com/hc/en-us/articles/1260803965530) · [Twilio vs Telnyx SMS pricing](https://telnyx.com/resources/twilio-telnyx-sms-pricing) · [Stripe Connect pricing](https://stripe.com/connect/pricing) · [Supabase pricing](https://supabase.com/pricing) · [Resend pricing](https://resend.com/pricing)

Competitor feature check as of 5 Dec 2026: [Bakesy features](https://www.bakesy.app) · [BakersTrack features](https://bakerstrack.com/features) · [Bake That Batter on G2](https://www.g2.com/products/bake-that-batter/discuss) · [Homegrown bread platforms guide](https://findhomegrown.com/blog/best-platform-to-sell-bread-online) · [Cake Slicer on the App Store](https://apps.apple.com/app/id687079244)
