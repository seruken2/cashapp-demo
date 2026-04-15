import SwiftUI

// MARK: - Root

struct CashAppRootView: View {
    @State private var state = DemoState()

    // Cash App brand
    static let green    = Color(red: 0, green: 214/255, blue: 50/255)
    static let surface  = Color(red: 26/255, green: 26/255, blue: 26/255)
    static let surface2 = Color(red: 18/255, green: 18/255, blue: 18/255)
    static let grey     = Color(red: 143/255, green: 143/255, blue: 143/255)
    static let dim      = Color(red: 80/255,  green: 80/255,  blue: 80/255)

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            // Main content
            TabView(selection: $state.selectedTab) {
                HomeView(state: state)
                    .tag(0)
                ActivityView(state: state)
                    .tag(1)
                PayView(state: state)
                    .tag(2)
                BankingView()
                    .tag(3)
                ProfileView()
                    .tag(4)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

            // Custom tab bar
            VStack {
                Spacer()
                BottomBar(selectedTab: $state.selectedTab)
            }
            .ignoresSafeArea(edges: .bottom)

            // Success overlay
            if state.showSuccess, let r = state.lastRecipient {
                SuccessView(amount: state.lastAmount, recipient: r) {
                    withAnimation(.easeInOut(duration: 0.3)) { state.showSuccess = false }
                    state.selectedTab = 0
                }
                .transition(.opacity)
                .zIndex(20)
            }
        }
        .preferredColorScheme(.dark)
        .animation(.easeInOut(duration: 0.2), value: state.showSuccess)
    }
}

// MARK: - Bottom Bar

struct BottomBar: View {
    @Binding var selectedTab: Int

    var body: some View {
        HStack(spacing: 0) {
            barItem(icon: "house.fill",            label: "Home",     index: 0)
            barItem(icon: "clock.fill",             label: "Activity", index: 1)

            // Center pay button
            Button { selectedTab = 2 } label: {
                ZStack {
                    Circle()
                        .fill(CashAppRootView.green)
                        .frame(width: 56, height: 56)
                        .shadow(color: CashAppRootView.green.opacity(0.45), radius: 14, y: 4)
                    Text("$")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundStyle(.black)
                }
            }
            .frame(maxWidth: .infinity)
            .offset(y: -10)

            barItem(icon: "building.columns.fill", label: "Banking",  index: 3)
            barItem(icon: "person.fill",            label: "Profile",  index: 4)
        }
        .padding(.horizontal, 8)
        .padding(.top, 12)
        .padding(.bottom, 30)
        .background(
            CashAppRootView.surface
                .overlay(Rectangle().fill(Color.white.opacity(0.06)).frame(height: 0.5), alignment: .top)
                .ignoresSafeArea(edges: .bottom)
        )
    }

    private func barItem(icon: String, label: String, index: Int) -> some View {
        Button { selectedTab = index } label: {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                Text(label)
                    .font(.system(size: 10, weight: .medium))
            }
            .foregroundStyle(selectedTab == index ? .white : CashAppRootView.dim)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 4)
        }
    }
}
