import SwiftUI

// MARK: - Pay View

struct PayView: View {
    let state: DemoState

    @State private var cents: Int = 0
    @State private var recipient: CAContact? = nil
    @State private var searchText: String = ""
    @State private var showSearch: Bool = false

    private var displayAmount: String {
        "$\(cents / 100).\(String(format: "%02d", cents % 100))"
    }

    private var canPay: Bool { cents > 0 && recipient != nil }

    private var filtered: [CAContact] {
        searchText.isEmpty ? state.contacts :
        state.contacts.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.username.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                HStack {
                    Spacer()
                    Text("Pay")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(.white)
                    Spacer()
                }
                .padding(.top, 18)
                .padding(.bottom, 24)

                recipientRow

                Spacer()

                // Amount
                Text(displayAmount)
                    .font(.system(size: cents == 0 ? 62 : 72, weight: .bold))
                    .foregroundStyle(cents == 0 ? CashAppRootView.grey : .white)
                    .tracking(-2)
                    .animation(.easeInOut(duration: 0.1), value: cents)

                Spacer()

                numpad
                    .padding(.horizontal, 24)
                    .padding(.bottom, 20)

                payButton
                    .padding(.horizontal, 24)
                    .padding(.bottom, 110)
            }

            if showSearch {
                searchSheet
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .zIndex(10)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: showSearch)
    }

    // MARK: - Recipient Row

    private var recipientRow: some View {
        Button { withAnimation { showSearch = true } } label: {
            HStack(spacing: 12) {
                if let r = recipient {
                    AvatarCircle(contact: r, size: 36)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(r.name).font(.system(size: 15, weight: .semibold)).foregroundStyle(.white)
                        Text(r.username).font(.system(size: 12)).foregroundStyle(CashAppRootView.grey)
                    }
                    Spacer()
                    Button {
                        recipient = nil
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 18))
                            .foregroundStyle(CashAppRootView.grey)
                    }
                } else {
                    ZStack {
                        Circle().fill(CashAppRootView.green.opacity(0.12)).frame(width: 36, height: 36)
                        Image(systemName: "person.badge.plus")
                            .font(.system(size: 16)).foregroundStyle(CashAppRootView.green)
                    }
                    Text("Add recipient")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(CashAppRootView.grey)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13)).foregroundStyle(CashAppRootView.grey)
                }
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
            .background(CashAppRootView.surface)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .padding(.horizontal, 22)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Numpad

    private let keys: [[String]] = [["1","2","3"],["4","5","6"],["7","8","9"],[".","0","⌫"]]

    private var numpad: some View {
        VStack(spacing: 4) {
            ForEach(keys, id: \.self) { row in
                HStack(spacing: 4) {
                    ForEach(row, id: \.self) { k in
                        Button { tap(k) } label: {
                            ZStack {
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(k == "⌫" ? Color.clear : Color.white.opacity(0.06))
                                    .frame(height: 70)
                                if k == "⌫" {
                                    Image(systemName: "delete.left")
                                        .font(.system(size: 22, weight: .medium)).foregroundStyle(.white)
                                } else {
                                    Text(k).font(.system(size: 28, weight: .medium)).foregroundStyle(.white)
                                }
                            }
                            .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(PadStyle())
                    }
                }
            }
        }
    }

    private func tap(_ k: String) {
        if k == "⌫" { cents = cents > 0 ? cents / 10 : 0; return }
        guard let d = Int(k) else { return }
        let next = cents * 10 + d
        if next <= 9_999_999 { cents = next }
    }

    // MARK: - Pay Button

    private var payButton: some View {
        Button {
            guard canPay else { return }
            state.lastAmount = Double(cents) / 100.0
            state.lastRecipient = recipient
            withAnimation(.easeInOut(duration: 0.3)) { state.showSuccess = true }
            cents = 0; recipient = nil
        } label: {
            Text("Pay")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(canPay ? .black : Color(red: 0.4, green: 0.4, blue: 0.4))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .background(canPay ? CashAppRootView.green : Color(red: 0.15, green: 0.15, blue: 0.15))
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .shadow(color: canPay ? CashAppRootView.green.opacity(0.3) : .clear, radius: 12, y: 4)
        }
        .disabled(!canPay)
        .animation(.easeInOut(duration: 0.2), value: canPay)
    }

    // MARK: - Search Sheet

    private var searchSheet: some View {
        ZStack {
            Color.black.opacity(0.55).ignoresSafeArea()
                .onTapGesture { withAnimation { showSearch = false } }

            VStack(spacing: 0) {
                Spacer()
                VStack(spacing: 0) {
                    Capsule().fill(Color.white.opacity(0.3)).frame(width: 40, height: 4)
                        .padding(.top, 14).padding(.bottom, 18)

                    HStack(spacing: 10) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 16)).foregroundStyle(CashAppRootView.grey)
                        TextField("Name or $cashtag", text: $searchText)
                            .font(.system(size: 16)).foregroundStyle(.white)
                            .tint(CashAppRootView.green)
                    }
                    .padding(.horizontal, 16).padding(.vertical, 14)
                    .background(Color.white.opacity(0.07))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .padding(.horizontal, 20).padding(.bottom, 16)

                    HStack {
                        Text(searchText.isEmpty ? "Suggested" : "Results")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(CashAppRootView.grey)
                        Spacer()
                    }
                    .padding(.horizontal, 20).padding(.bottom, 10)

                    VStack(spacing: 0) {
                        if filtered.isEmpty {
                            Text("No results").font(.system(size: 15)).foregroundStyle(CashAppRootView.grey)
                                .padding(.vertical, 24)
                        } else {
                            ForEach(filtered) { c in
                                Button {
                                    recipient = c; searchText = ""
                                    withAnimation { showSearch = false }
                                } label: {
                                    HStack(spacing: 14) {
                                        AvatarCircle(contact: c, size: 44)
                                        VStack(alignment: .leading, spacing: 3) {
                                            Text(c.name).font(.system(size: 15, weight: .semibold)).foregroundStyle(.white)
                                            Text(c.username).font(.system(size: 13)).foregroundStyle(CashAppRootView.grey)
                                        }
                                        Spacer()
                                        if recipient?.id == c.id {
                                            Image(systemName: "checkmark.circle.fill")
                                                .font(.system(size: 20)).foregroundStyle(CashAppRootView.green)
                                        }
                                    }
                                    .padding(.horizontal, 20).padding(.vertical, 12)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    Spacer().frame(height: 40)
                }
                .background(CashAppRootView.surface2)
                .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            }
            .ignoresSafeArea(edges: .bottom)
        }
    }
}

// MARK: - Numpad Button Style

private struct PadStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.87 : 1.0)
            .animation(.easeInOut(duration: 0.07), value: configuration.isPressed)
    }
}
