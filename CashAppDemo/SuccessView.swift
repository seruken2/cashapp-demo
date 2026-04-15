import SwiftUI

// MARK: - Success View

struct SuccessView: View {
    let amount: Double
    let recipient: CAContact
    let onDone: () -> Void

    @State private var ringScale: CGFloat  = 0.3
    @State private var ringOpacity: Double = 0
    @State private var checkScale: CGFloat = 0
    @State private var checkOpacity: Double = 0
    @State private var contentOpacity: Double = 0
    @State private var contentOffset: CGFloat = 24
    @State private var particles: [Particle] = []

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            // Confetti
            ZStack {
                ForEach(particles) { p in ConfettiView(particle: p) }
            }
            .ignoresSafeArea()
            .allowsHitTesting(false)

            VStack(spacing: 0) {
                Spacer()

                // Animated checkmark
                ZStack {
                    Circle()
                        .stroke(CashAppRootView.green.opacity(0.18), lineWidth: 2)
                        .frame(width: 130, height: 130)
                        .scaleEffect(ringScale)
                        .opacity(ringOpacity)

                    Circle()
                        .fill(CashAppRootView.green)
                        .frame(width: 96, height: 96)
                        .shadow(color: CashAppRootView.green.opacity(0.45), radius: 28, y: 10)
                        .scaleEffect(checkScale)
                        .opacity(checkOpacity)

                    Image(systemName: "checkmark")
                        .font(.system(size: 40, weight: .bold))
                        .foregroundStyle(.black)
                        .scaleEffect(checkScale)
                        .opacity(checkOpacity)
                }
                .padding(.bottom, 40)

                // Amount
                Text("$\(String(format: "%.2f", amount))")
                    .font(.system(size: 52, weight: .bold))
                    .foregroundStyle(.white)
                    .tracking(-1.5)
                    .opacity(contentOpacity)
                    .offset(y: contentOffset)

                Text("Sent to")
                    .font(.system(size: 16))
                    .foregroundStyle(CashAppRootView.grey)
                    .padding(.top, 6)
                    .opacity(contentOpacity)
                    .offset(y: contentOffset)

                HStack(spacing: 12) {
                    AvatarCircle(contact: recipient, size: 42)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(recipient.name)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(.white)
                        Text(recipient.username)
                            .font(.system(size: 13))
                            .foregroundStyle(CashAppRootView.grey)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 14)
                .background(Color.white.opacity(0.07))
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .padding(.top, 18)
                .opacity(contentOpacity)
                .offset(y: contentOffset)

                Spacer()

                Button(action: onDone) {
                    Text("Done")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(CashAppRootView.green)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .shadow(color: CashAppRootView.green.opacity(0.35), radius: 12, y: 4)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 50)
                .opacity(contentOpacity)
                .offset(y: contentOffset)
            }
        }
        .onAppear { startAnimations() }
    }

    private func startAnimations() {
        spawnParticles()

        // Ring pulse
        withAnimation(.easeOut(duration: 0.65).delay(0.05)) {
            ringScale = 1.4; ringOpacity = 1
        }
        withAnimation(.easeIn(duration: 0.35).delay(0.55)) {
            ringOpacity = 0
        }

        // Checkmark pop
        withAnimation(.spring(response: 0.42, dampingFraction: 0.52).delay(0.05)) {
            checkScale = 1; checkOpacity = 1
        }

        // Content slides up
        withAnimation(.easeOut(duration: 0.4).delay(0.28)) {
            contentOpacity = 1; contentOffset = 0
        }
    }

    private func spawnParticles() {
        let colors: [Color] = [
            CashAppRootView.green,
            Color(red: 0.31, green: 0.58, blue: 1.0),
            Color(red: 0.95, green: 0.35, blue: 0.45),
            Color(red: 0.98, green: 0.60, blue: 0.10),
            Color(red: 0.58, green: 0.44, blue: 0.96),
            .white
        ]
        particles = (0..<90).map { i in
            Particle(
                id: UUID().uuidString,
                color: colors[i % colors.count],
                x: CGFloat.random(in: 0.03...0.97),
                delay: Double.random(in: 0...0.45),
                duration: Double.random(in: 2.0...3.8),
                size: CGFloat.random(in: 5...13),
                rotation: Double.random(in: 0...360),
                isSquare: i % 3 == 0
            )
        }
    }
}

// MARK: - Confetti

struct Particle: Identifiable {
    let id: String
    let color: Color
    let x: CGFloat
    let delay: Double
    let duration: Double
    let size: CGFloat
    let rotation: Double
    let isSquare: Bool
}

struct ConfettiView: View {
    let particle: Particle
    @State private var y: CGFloat = -60
    @State private var opacity: Double = 0
    @State private var rot: Double

    init(particle: Particle) {
        self.particle = particle
        _rot = State(initialValue: particle.rotation)
    }

    var body: some View {
        GeometryReader { geo in
            Group {
                if particle.isSquare {
                    Rectangle()
                        .fill(particle.color)
                        .frame(width: particle.size, height: particle.size * 0.45)
                        .rotationEffect(.degrees(rot))
                } else {
                    Circle()
                        .fill(particle.color)
                        .frame(width: particle.size * 0.65, height: particle.size * 0.65)
                }
            }
            .opacity(opacity)
            .position(x: geo.size.width * particle.x, y: geo.size.height * 0.12 + y)
            .onAppear {
                withAnimation(.easeIn(duration: particle.duration).delay(particle.delay)) {
                    y = geo.size.height * 1.1
                    rot += Double.random(in: 200...540)
                }
                withAnimation(.linear(duration: 0.08).delay(particle.delay)) { opacity = 1 }
                withAnimation(.easeIn(duration: 0.5).delay(particle.delay + particle.duration - 0.5)) { opacity = 0 }
            }
        }
    }
}
