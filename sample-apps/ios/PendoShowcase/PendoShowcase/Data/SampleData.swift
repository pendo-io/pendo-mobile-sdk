import Foundation

/// Static catalogue content. Everything is local so the app works offline and without a backend.
enum SampleData {
    static let products: [Product] = [
        Product(id: "p-aurora-buds", name: "Aurora Buds", tagline: "Noise-cancelling wireless earbuds",
                details: "Adaptive noise cancellation, 30-hour battery with the case, and spatial audio tuned for calls and music.",
                category: .audio, price: 149, originalPrice: 199, rating: 4.7, reviewCount: 2381,
                symbol: "airpods", colorHex: "#6C5CE7", stock: 42, isNew: false),
        Product(id: "p-studio-max", name: "Studio Max", tagline: "Over-ear studio headphones",
                details: "Hi-res drivers, memory-foam cushions and a detachable braided cable for studio sessions.",
                category: .audio, price: 299, originalPrice: nil, rating: 4.8, reviewCount: 912,
                symbol: "headphones", colorHex: "#0984E3", stock: 12, isNew: true),
        Product(id: "p-boom-mini", name: "Boom Mini", tagline: "Pocket Bluetooth speaker",
                details: "Waterproof, 12-hour playback and stereo pairing with a second speaker.",
                category: .audio, price: 59, originalPrice: 79, rating: 4.4, reviewCount: 5120,
                symbol: "hifispeaker", colorHex: "#00B894", stock: 120, isNew: false),
        Product(id: "p-pulse-watch", name: "Pulse Watch", tagline: "Fitness & health smartwatch",
                details: "Heart-rate, sleep and SpO2 tracking with a 7-day battery and always-on display.",
                category: .wearables, price: 229, originalPrice: nil, rating: 4.6, reviewCount: 3302,
                symbol: "applewatch", colorHex: "#E84393", stock: 33, isNew: true),
        Product(id: "p-stride-band", name: "Stride Band", tagline: "Slim activity tracker",
                details: "Step, workout and stress tracking in a featherweight band with 14-day battery.",
                category: .wearables, price: 79, originalPrice: 99, rating: 4.3, reviewCount: 1874,
                symbol: "figure.run", colorHex: "#FD79A8", stock: 0, isNew: false),
        Product(id: "p-glow-lamp", name: "Glow Lamp", tagline: "Smart desk lamp",
                details: "Circadian lighting that shifts colour temperature through the day, with a built-in wireless charger.",
                category: .home, price: 89, originalPrice: nil, rating: 4.5, reviewCount: 640,
                symbol: "lamp.desk", colorHex: "#FDCB6E", stock: 58, isNew: false),
        Product(id: "p-air-sense", name: "Air Sense", tagline: "Indoor air-quality monitor",
                details: "Tracks CO2, humidity and particulates, and nudges you to open a window.",
                category: .home, price: 129, originalPrice: 149, rating: 4.2, reviewCount: 418,
                symbol: "aqi.medium", colorHex: "#55EFC4", stock: 21, isNew: true),
        Product(id: "p-thermo-mug", name: "Thermo Mug", tagline: "Temperature-control mug",
                details: "Keeps coffee at your exact temperature for 90 minutes. App-controlled.",
                category: .home, price: 99, originalPrice: nil, rating: 4.1, reviewCount: 2210,
                symbol: "cup.and.saucer", colorHex: "#E17055", stock: 75, isNew: false),
        Product(id: "p-flow-keys", name: "Flow Keys", tagline: "Low-profile mechanical keyboard",
                details: "Hot-swappable switches, multi-device Bluetooth and per-key backlight.",
                category: .workspace, price: 139, originalPrice: nil, rating: 4.7, reviewCount: 1520,
                symbol: "keyboard", colorHex: "#2D3436", stock: 18, isNew: false),
        Product(id: "p-glide-mouse", name: "Glide Mouse", tagline: "Ergonomic wireless mouse",
                details: "Vertical grip, silent clicks and a 70-day battery.",
                category: .workspace, price: 69, originalPrice: 89, rating: 4.5, reviewCount: 980,
                symbol: "computermouse", colorHex: "#636E72", stock: 64, isNew: false),
        Product(id: "p-dock-pro", name: "Dock Pro", tagline: "12-in-1 USB-C dock",
                details: "Dual 4K displays, 100 W pass-through charging and gigabit ethernet.",
                category: .workspace, price: 179, originalPrice: nil, rating: 4.6, reviewCount: 702,
                symbol: "cable.connector", colorHex: "#74B9FF", stock: 9, isNew: true),
        Product(id: "p-trail-pack", name: "Trail Pack", tagline: "Weatherproof 24 L daypack",
                details: "Roll-top closure, padded laptop sleeve and recycled ripstop fabric.",
                category: .outdoor, price: 119, originalPrice: nil, rating: 4.8, reviewCount: 1105,
                symbol: "backpack", colorHex: "#00CEC9", stock: 40, isNew: false),
        Product(id: "p-solar-bank", name: "Solar Bank", tagline: "20,000 mAh solar power bank",
                details: "Rugged, IP67 and charges three devices at once — sun or socket.",
                category: .outdoor, price: 65, originalPrice: 85, rating: 4.0, reviewCount: 760,
                symbol: "sun.max", colorHex: "#FAB1A0", stock: 55, isNew: false),
    ]

    static let promoCodes: [String: Double] = ["WELCOME10": 0.10, "PENDO20": 0.20, "HOLIDAY25": 0.25]

    static let articles: [Article] = [
        Article(id: "a-welcome", title: "Welcome to Pendo Showcase",
                summary: "A quick tour of everything this sample app can do.",
                body: [
                    "Pendo Showcase is a reference iOS app built to exercise the Pendo Mobile SDK across realistic flows: shopping, task management, content and settings.",
                    "Every tab contains screens, buttons and forms you can tag as Pages and Features in Pendo's mobile designer, then target with guides.",
                    "Open Profile > Pendo Console at any time to see each call the app makes to the SDK."
                ],
                category: .gettingStarted, author: "Showcase Team", readMinutes: 2,
                publishedAt: Date(timeIntervalSinceNow: -86400 * 2), isFeatured: true),
        Article(id: "a-pairing", title: "Pair your device for tagging",
                summary: "Connect this app to Pendo's designer to tag pages and test guides.",
                body: [
                    "In Pendo, open your mobile app, choose Tag Pages or Test Guide, and scan the QR code with the iPhone camera.",
                    "The pairing link opens Pendo Showcase through the pendo-… URL scheme configured in Config/Pendo.xcconfig.",
                    "Once paired, navigate through the app; the designer will capture each screen for tagging."
                ],
                category: .gettingStarted, author: "Showcase Team", readMinutes: 3,
                publishedAt: Date(timeIntervalSinceNow: -86400 * 5), isFeatured: true),
        Article(id: "a-track-events", title: "Designing great track events",
                summary: "Name events like a product manager, not like a log file.",
                body: [
                    "Use 'Object Action' names in Title Case, such as Order Placed or Task Completed.",
                    "Send properties that help segment the event: plan, category, value. Avoid personal data.",
                    "This app centralises every event in AnalyticsEvent.swift so names never drift."
                ],
                category: .analytics, author: "Analytics Guild", readMinutes: 4,
                publishedAt: Date(timeIntervalSinceNow: -86400 * 9), isFeatured: false),
        Article(id: "a-metadata", title: "Visitor and account metadata",
                summary: "Segment guides by role, plan and more.",
                body: [
                    "Visitor and account metadata are sent with startSession and can be updated later with setVisitorData and setAccountData.",
                    "Try switching personas on the sign-in screen: an Admin on Enterprise and a Member on Free make great test segments."
                ],
                category: .analytics, author: "Analytics Guild", readMinutes: 3,
                publishedAt: Date(timeIntervalSinceNow: -86400 * 14), isFeatured: false),
        Article(id: "a-tooltips", title: "Tooltips that people actually read",
                summary: "Anchor guides to stable, uniquely tagged elements.",
                body: [
                    "Tooltips need a stable anchor. In SwiftUI, use .pendoTag(\"unique-id\") on buttons and tappable containers.",
                    "Keep copy under 20 words and always offer a clear dismiss action."
                ],
                category: .guides, author: "Guides Team", readMinutes: 3,
                publishedAt: Date(timeIntervalSinceNow: -86400 * 20), isFeatured: true),
        Article(id: "a-walkthroughs", title: "Building multi-step walkthroughs",
                summary: "Use the checkout flow to practice a 4-step walkthrough.",
                body: [
                    "Walkthroughs work best across a linear flow. The Shop checkout has four steps: Cart, Shipping, Payment and Review.",
                    "Each step is tracked as its own page using .trackPage(pageId:) for reliable targeting."
                ],
                category: .guides, author: "Guides Team", readMinutes: 5,
                publishedAt: Date(timeIntervalSinceNow: -86400 * 25), isFeatured: false),
        Article(id: "a-focus", title: "Get more done with Focus sessions",
                summary: "Pair tasks with a timer to build momentum.",
                body: [
                    "Start a Focus session from the Tasks tab. When the timer ends, the app sends a Focus Session Finished event.",
                    "Use it to trigger a congratulatory guide or an NPS poll."
                ],
                category: .productTips, author: "Productivity Team", readMinutes: 2,
                publishedAt: Date(timeIntervalSinceNow: -86400 * 30), isFeatured: false),
        Article(id: "a-release-2", title: "What's new in version 2.0",
                summary: "Habits, a redesigned checkout and offline mode.",
                body: [
                    "Version 2.0 adds a redesigned four-step checkout, filters for tasks and full offline support for guides via PendoOptions.offlineMode.",
                    "Session Replay privacy rules are applied to payment and profile fields."
                ],
                category: .releaseNotes, author: "Showcase Team", readMinutes: 2,
                publishedAt: Date(timeIntervalSinceNow: -86400 * 1), isFeatured: true),
    ]

    static let faqs: [FAQItem] = [
        FAQItem(question: "Where do I put my Pendo API key?",
                answer: "Set PENDO_APP_KEY in Config/Pendo.xcconfig (or Pendo.local.xcconfig), or paste it in Profile > Pendo Console and relaunch."),
        FAQItem(question: "Why don't I see guides?",
                answer: "Guides need an active session. Sign in (or continue as guest), make sure the guide is public or in staging for your device, and check the Console for SDK errors."),
        FAQItem(question: "How do I tag a page?",
                answer: "Pair the device from Pendo's mobile designer using the QR code. Pairing requires PENDO_SCHEME_ID to be set."),
        FAQItem(question: "Is my data masked in Session Replay?",
                answer: "Payment and password fields are always masked. This app also blocks the card preview and masks profile details."),
        FAQItem(question: "Can I use the app offline?",
                answer: "Yes. Turn on Offline mode in the Pendo Console; analytics are queued and sent when the connection returns."),
    ]

    static let announcements: [Announcement] = [
        Announcement(id: "ann-holiday", title: "Holiday Sale", message: "Use HOLIDAY25 for 25% off everything.",
                     symbol: "gift", colorHex: "#E84393"),
        Announcement(id: "ann-focus", title: "New: Focus timer", message: "Turn any task into a focus session.",
                     symbol: "timer", colorHex: "#6C5CE7"),
        Announcement(id: "ann-offline", title: "Works offline", message: "Guides and analytics keep working without a connection.",
                     symbol: "wifi.slash", colorHex: "#00B894"),
    ]

    static var starterTasks: [TaskItem] {
        let cal = Calendar.current
        let today = Date()
        return [
            TaskItem(title: "Pair device with Pendo designer", notes: "Scan the QR code from Pendo > Tag Pages.",
                     priority: .high, category: .work, dueDate: today,
                     subtasks: [.init(title: "Set PENDO_SCHEME_ID"), .init(title: "Scan QR code")]),
            TaskItem(title: "Tag the checkout pages", priority: .medium, category: .work,
                     dueDate: cal.date(byAdding: .day, value: 1, to: today)),
            TaskItem(title: "Publish a welcome guide", priority: .urgent, category: .work,
                     dueDate: cal.date(byAdding: .day, value: -1, to: today)),
            TaskItem(title: "Read: Designing great track events", priority: .low, category: .learning),
            TaskItem(title: "30-minute walk", priority: .medium, category: .health, dueDate: today),
            TaskItem(title: "Book dentist appointment", priority: .low, category: .personal, isCompleted: true, completedAt: today),
        ]
    }
}
