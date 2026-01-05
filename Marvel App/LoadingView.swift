import SwiftUI

struct LoadingView: View {
    let message: String
    @State private var loadingProgress = 0.0
    @State private var isAnimating = false
    @State private var pulseScale = 1.0

    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                gradient: Gradient(colors: [
                    Color.black,
                    Color(red: 0.1, green: 0.1, blue: 0.1)
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            .edgesIgnoringSafeArea(.all)

            VStack(spacing: 40) {
                // Marvel Logo
                Text("MARVEL")
                    .font(.system(size: 42, weight: .black))
                    .foregroundColor(.white)
                    .tracking(5) // Letter spacing
                    .shadow(color: .red.opacity(0.3), radius: 15)

                // Loading Animation
                ZStack {
                    // Pulse effect
                    Circle()
                        .stroke(Color.red.opacity(0.15), lineWidth: 2)
                        .frame(width: 120, height: 120)
                        .scaleEffect(pulseScale)

                    // Progress ring
                    Circle()
                        .trim(from: 0, to: loadingProgress)
                        .stroke(
                            LinearGradient(
                                gradient: Gradient(colors: [.red, .red.opacity(0.5)]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            style: StrokeStyle(lineWidth: 3, lineCap: .round)
                        )
                        .frame(width: 120, height: 120)
                        .rotationEffect(Angle(degrees: -90))

                    // Center content
                    VStack(spacing: 8) {
                        Image(systemName: "shield.fill")
                            .font(.system(size: 30))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.red, .red.opacity(0.7)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .rotationEffect(.degrees(isAnimating ? 360 : 0))

                        Text("\(Int(loadingProgress * 100))%")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.white.opacity(0.9))
                            .monospacedDigit()
                    }
                }

                // Loading Message
                Text(message)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
        }
        .onAppear {
            startAnimations()
        }
    }

    private func startAnimations() {
        // Continuous rotation animation
        withAnimation(.linear(duration: 4).repeatForever(autoreverses: false)) {
            isAnimating = true
        }

        // Continuous pulse animation
        withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
            pulseScale = 1.2
        }

        // Smooth progress animation
        let totalDuration = 2.0
        let steps = 100
        let stepDuration = totalDuration / Double(steps)

        for step in 1...steps {
            DispatchQueue.main.asyncAfter(deadline: .now() + (Double(step) * stepDuration)) {
                withAnimation(.easeInOut(duration: stepDuration)) {
                    loadingProgress = Double(step) / Double(steps)
                }
            }
        }
    }
}

// Preview with dark background
#Preview {
    LoadingView(message: "Assembling Heroes")
        .preferredColorScheme(.dark)
}