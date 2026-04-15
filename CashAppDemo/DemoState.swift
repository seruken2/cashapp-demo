import SwiftUI

// MARK: - Models

struct CAContact: Identifiable {
    let id: String
    let name: String
    let username: String
    let avatarColor: Color
}

struct CATransaction: Identifiable {
    let id: String
    let contact: CAContact
    let amount: Double
    let note: String
    let date: Date
    let isCredit: Bool
}

// MARK: - Shared State

@Observable
final class DemoState {
    var selectedTab: Int = 0
    var showSuccess: Bool = false
    var lastAmount: Double = 0
    var lastRecipient: CAContact? = nil

    let contacts: [CAContact] = [
        CAContact(id: "c1", name: "Marcus Webb",    username: "$marcuswebb",  avatarColor: Color(red: 0.31, green: 0.58, blue: 1.0)),
        CAContact(id: "c2", name: "Sofia Reyes",   username: "$sofiareyes",  avatarColor: Color(red: 0.95, green: 0.35, blue: 0.45)),
        CAContact(id: "c3", name: "Jordan Kim",    username: "$jordankim",   avatarColor: Color(red: 0.58, green: 0.44, blue: 0.96)),
        CAContact(id: "c4", name: "Taylor Brooks", username: "$tbrooks",     avatarColor: Color(red: 0.98, green: 0.60, blue: 0.10)),
        CAContact(id: "c5", name: "Alex Rivera",   username: "$arivera",     avatarColor: Color(red: 0.20, green: 0.78, blue: 0.55)),
    ]

    var transactions: [CATransaction] {
        let now = Date()
        return [
            CATransaction(id: "t1", contact: contacts[0], amount: 45.00,  note: "Dinner last night",  date: now.addingTimeInterval(-3600),   isCredit: true),
            CATransaction(id: "t2", contact: contacts[1], amount: 20.00,  note: "Coffee ☕️",           date: now.addingTimeInterval(-86400),  isCredit: false),
            CATransaction(id: "t3", contact: contacts[2], amount: 120.00, note: "Rent split",           date: now.addingTimeInterval(-172800), isCredit: false),
            CATransaction(id: "t4", contact: contacts[3], amount: 8.50,   note: "Uber pool",            date: now.addingTimeInterval(-259200), isCredit: true),
            CATransaction(id: "t5", contact: contacts[4], amount: 55.00,  note: "Groceries",            date: now.addingTimeInterval(-345600), isCredit: true),
        ]
    }
}
