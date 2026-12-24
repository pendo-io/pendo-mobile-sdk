import Foundation

struct User: Codable, Equatable, Identifiable {
    enum Role: String, Codable, CaseIterable, Identifiable {
        case admin = "Admin", manager = "Manager", member = "Member", viewer = "Viewer"
        var id: String { rawValue }
    }

    enum Plan: String, Codable, CaseIterable, Identifiable {
        case free = "Free", pro = "Pro", business = "Business", enterprise = "Enterprise"
        var id: String { rawValue }

        var tier: Int {
            switch self {
            case .free: return 0
            case .pro: return 1
            case .business: return 2
            case .enterprise: return 3
            }
        }

        var seats: Int {
            switch self {
            case .free: return 1
            case .pro: return 5
            case .business: return 50
            case .enterprise: return 500
            }
        }
    }

    var id: String
    var name: String
    var email: String
    var accountId: String
    var accountName: String
    var role: Role
    var plan: Plan
    var joinedAt: Date

    var initials: String {
        name.split(separator: " ").prefix(2).compactMap { $0.first }.map(String.init).joined().uppercased()
    }

    var firstName: String { name.split(separator: " ").first.map(String.init) ?? name }

    /// Builds a deterministic visitor from an email, so the same person always maps to the same Pendo visitor.
    static func make(name: String, email: String, company: String, role: Role, plan: Plan) -> User {
        let normalizedEmail = email.trimmingCharacters(in: .whitespaces).lowercased()
        let slug = company.lowercased().filter { $0.isLetter || $0.isNumber }
        return User(
            id: normalizedEmail,
            name: name.trimmingCharacters(in: .whitespaces),
            email: normalizedEmail,
            accountId: slug.isEmpty ? "acme" : slug,
            accountName: company.isEmpty ? "Acme Inc." : company,
            role: role,
            plan: plan,
            joinedAt: Date()
        )
    }

    static let demoPersonas: [User] = [
        User(id: "ava.admin@acme.test", name: "Ava Thompson", email: "ava.admin@acme.test", accountId: "acme",
             accountName: "Acme Inc.", role: .admin, plan: .enterprise, joinedAt: Date(timeIntervalSinceNow: -86400 * 400)),
        User(id: "max.manager@globex.test", name: "Max Rivera", email: "max.manager@globex.test", accountId: "globex",
             accountName: "Globex Corp", role: .manager, plan: .business, joinedAt: Date(timeIntervalSinceNow: -86400 * 120)),
        User(id: "nia.new@initech.test", name: "Nia Patel", email: "nia.new@initech.test", accountId: "initech",
             accountName: "Initech", role: .member, plan: .free, joinedAt: Date()),
    ]
}
