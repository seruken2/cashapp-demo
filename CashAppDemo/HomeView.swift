import SwiftUI

// MARK: - Home

struct HomeView: View {
    let state: DemoState

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 0) {
                navBar
                balanceBlock
                quickActions
                recentBlock
                Spacer().frame(height: 110)
            }
        }
        .background(Color.black.ignoresSafeArea())
    }

    // MARK: - Nav Bar

    private var navBar: some View {
        HStack {
            Button {} label: {
                Image(systemName: "qrcode.viewfinder")
                    .font(.system(size: 22))
                    .foregroundStyle(.white)
            }
            Spacer()
            Text("Cash")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(.white)
            Spacer()
            Button {} label: {
                Image(systemName: "bell.fill")
                    .font(.system(size: 20))
                    .foregroundStyle(.white)
            }
        }
        .padding(.horizontal, 22)
        .padding(.top, 14)
        .padding(.bottom, 8)
    }

    // MARK: - Balance

    private var balanceBlock: some View {
        VStack(spacing: 6) {
            Text("$1,847.23")
                .font(.system(size: 54, weight: .bold))
                .foregroundStyle(.white)
                .tracking(-1.5)
            Text("Cash Balance")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(CashAppRootView.grey)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 28)
        .padding(.bottom, 36)
    }

    // MARK: - Quick Actions

    private var quickActions: some View {
        HStack(spacing: 12) {
            actionChip(label: "Add Cash", icon: "plus")
            actionChip(label: "Cash Out",  icon: "arrow.up")
        }
        .padding(.horizontal, 22)
        .padding(.bottom, 32)
    }

    private func actionChip(label: String, icon: String) -> some View {
        Button {} label: {
            HStack(spacing: 10) {
                ZStack {
                    Circle().fill(Color.white.opacity(0.11)).frame(width: 30, height: 30)
                    Image(systemName: icon)
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(.white)
                }
                Text(label)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background(CashAppRootView.surface)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }

    // MARK: - Recent Activity

    private var recentBlock: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("Recent Activity")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(.white)
                Spacer()
                Button {} label: {
                    Text("See All")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(CashAppRootView.green)
                }
            }
            .padding(.horizontal, 22)
            .padding(.bottom, 14)

            VStack(spacing: 0) {
                ForEach(state.transactions) { txn in
                    TxnRow(txn: txn)
                    if txn.id != state.transactions.last?.id {
                        Divider().background(Color.white.opacity(0.06)).padding(.leading, 72)
                    }
                }
            }
            .background(CashAppRootView.surface)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .padding(.horizontal, 22)
        }
    }
}

// MARK: - Transaction Row (shared)

struct TxnRow: View {
    let txn: CATransaction

    var body: some View {
        HStack(spacing: 14) {
            AvatarCircle(contact: txn.contact, size: 44)

            VStack(alignment: .leading, spacing: 3) {
                Text(txn.contact.name)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)
                Text(txn.note)
                    .font(.system(size: 13))
                    .foregroundStyle(CashAppRootView.grey)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 3) {
                Text("\(txn.isCredit ? "+" : "-")$\(String(format: "%.2f", txn.amount))")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(txn.isCredit ? CashAppRootView.green : .white)
                Text(relativeTime(txn.date))
                    .font(.system(size: 12))
                    .foregroundStyle(CashAppRootView.grey)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }

    private func relativeTime(_ date: Date) -> String {
        let diff = Date().timeIntervalSince(date)
        if diff < 3600   { return "\(Int(diff/60))m ago" }
        if diff < 86400  { return "\(Int(diff/3600))h ago" }
        return "\(Int(diff/86400))d ago"
    }
}

// MARK: - Avatar Circle (shared)

struct AvatarCircle: View {
    let contact: CAContact
    let size: CGFloat

    var body: some View {
        ZStack {
            Circle().fill(contact.avatarColor).frame(width: size, height: size)
            Text(initials(contact.name))
                .font(.system(size: size * 0.33, weight: .bold))
                .foregroundStyle(.white)
        }
    }

    private func initials(_ name: String) -> String {
        name.split(separator: " ").prefix(2).compactMap { $0.first.map(String.init) }.joined()
    }
}

// MARK: - Activity View

struct ActivityView: View {
    let state: DemoState

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 0) {
                HStack {
                    Text("Activity")
                        .font(.system(size: 26, weight: .bold))
                        .foregroundStyle(.white)
                    Spacer()
                }
                .padding(.horizontal, 22)
                .padding(.top, 18)
                .padding(.bottom, 20)

                VStack(spacing: 0) {
                    ForEach(state.transactions) { txn in
                        TxnRow(txn: txn)
                        Divider().background(Color.white.opacity(0.06)).padding(.leading, 72)
                    }
                }
                .background(CashAppRootView.surface)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .padding(.horizontal, 22)

                Spacer().frame(height: 110)
            }
        }
        .background(Color.black.ignoresSafeArea())
    }
}

// MARK: - Banking View

struct BankingView: View {
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack(spacing: 14) {
                Image(systemName: "building.columns.fill")
                    .font(.system(size: 50))
                    .foregroundStyle(CashAppRootView.green)
                Text("Banking")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(.white)
                Text("No account linked")
                    .font(.system(size: 15))
                    .foregroundStyle(CashAppRootView.grey)
            }
        }
        .padding(.bottom, 88)
    }
}

// MARK: - Profile View

struct ProfileView: View {
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack(spacing: 14) {
                ZStack {
                    Circle().fill(Color(red: 0.31, green: 0.58, blue: 1.0)).frame(width: 88, height: 88)
                    Text("KD").font(.system(size: 30, weight: .bold)).foregroundStyle(.white)
                }
                Text("Kenneth D.")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(.white)
                Text("$kennethd")
                    .font(.system(size: 16))
                    .foregroundStyle(CashAppRootView.grey)
            }
        }
        .padding(.bottom, 88)
    }
}
