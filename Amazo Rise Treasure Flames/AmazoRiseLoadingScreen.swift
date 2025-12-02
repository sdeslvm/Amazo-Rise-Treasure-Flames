import SwiftUI

// MARK: - Протоколы для улучшения расширяемости

protocol ProgressDisplayable {
    var progressPercentage: Int { get }
}

protocol BackgroundProviding {
    associatedtype BackgroundContent: View
    func makeBackground() -> BackgroundContent
}

// MARK: - Расширенная структура загрузки

struct AmazoRiseLoadingOverlay: View, ProgressDisplayable {
    let progress: Double
    @State private var phase: Double = 0
    var progressPercentage: Int { Int(progress * 100) }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Modern animated background (mesh-like, no images)
                LinearGradient(
                    colors: [
                        Color(hex: "#0EA5E9"), // sky
                        Color(hex: "#7C3AED"), // violet
                        Color(hex: "#F472B6"), // pink
                        Color(hex: "#22D3EE"), // cyan
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .hueRotation(.degrees(phase * 360))
                .saturation(1.2)
                .ignoresSafeArea()
                .overlay(
                    // Soft moving glow layers
                    ZStack {
                        Circle()
                            .fill(Color.white.opacity(0.10))
                            .blur(radius: 80)
                            .offset(x: sin(phase * 2 * .pi) * geo.size.width * 0.25,
                                    y: cos(phase * 2 * .pi) * geo.size.height * 0.20)
                        Circle()
                            .fill(Color.white.opacity(0.08))
                            .blur(radius: 100)
                            .offset(x: cos(phase * 2 * .pi) * geo.size.width * -0.2,
                                    y: sin(phase * 2 * .pi) * geo.size.height * -0.25)
                    }
                )
                .animation(.linear(duration: 10).repeatForever(autoreverses: false), value: phase)
                .onAppear { phase = 1 }

                VStack(spacing: 28) {
                    // New loader: flowing progress pill with shimmering highlight
                    AmazoRiseFlowLoader(progress: progress)
                        .frame(width: min(geo.size.width * 0.72, 420), height: 20)
                        .padding(.horizontal, 24)

                    // English text only
                    VStack(spacing: 6) {
                        Text("Loading resources")
                            .font(.system(.title3, design: .rounded).weight(.semibold))
                            .foregroundColor(.white)
                            .shadow(radius: 1)

                        Text("\(progressPercentage)%")
                            .font(.system(size: 18, weight: .regular, design: .rounded))
                            .foregroundColor(.white.opacity(0.9))
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 12)
                    .background(Color.black.opacity(0.18))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .strokeBorder(Color.white.opacity(0.22), lineWidth: 1)
                    )
                    .cornerRadius(12)
                }
            }
        }
    }
}

// MARK: - Фоновые представления

struct AmazoRiseBackground: View, BackgroundProviding {
    func makeBackground() -> some View {
        LinearGradient(
            gradient: Gradient(colors: [
                Color(hex: "#0B0F1A"),
                Color(hex: "#0F172A"),
                Color(hex: "#111827"),
            ]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        ).ignoresSafeArea()
    }

    var body: some View {
        makeBackground()
    }
}

// MARK: - Flowing progress loader

private struct AmazoRiseFlowLoader: View {
    let progress: Double
    @State private var shimmer: CGFloat = -1

    var body: some View {
        GeometryReader { geo in
            let width = max(0, min(1, progress)) * geo.size.width

            ZStack(alignment: .leading) {
                // Track
                RoundedRectangle(cornerRadius: geo.size.height / 2, style: .continuous)
                    .fill(Color.white.opacity(0.12))

                // Progress fill
                RoundedRectangle(cornerRadius: geo.size.height / 2, style: .continuous)
                    .fill(LinearGradient(
                        colors: [Color(hex: "#22D3EE"), Color(hex: "#6366F1"), Color(hex: "#A855F7")],
                        startPoint: .leading, endPoint: .trailing
                    ))
                    .frame(width: width)

                // Shimmer highlight sweeping across
                RoundedRectangle(cornerRadius: geo.size.height / 2, style: .continuous)
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color.white.opacity(0.0),
                                Color.white.opacity(0.55),
                                Color.white.opacity(0.0),
                            ]),
                            startPoint: .leading, endPoint: .trailing
                        )
                    )
                    .frame(width: geo.size.width * 0.25, height: geo.size.height)
                    .offset(x: shimmer * geo.size.width)
                    .blendMode(.screen)
            }
            .onAppear {
                withAnimation(.linear(duration: 1.6).repeatForever(autoreverses: false)) {
                    shimmer = 1.2
                }
            }
        }
    }
}

// MARK: - Previews

#if canImport(SwiftUI)
import SwiftUI
#endif

// Use availability to keep using the modern #Preview API on iOS 17+ and provide a fallback for older versions
@available(iOS 17.0, *)
#Preview("Vertical") {
    AmazoRiseLoadingOverlay(progress: 0.2)
}

@available(iOS 17.0, *)
#Preview("Horizontal", traits: .landscapeRight) {
    AmazoRiseLoadingOverlay(progress: 0.2)
}

// Fallback previews for iOS < 17
struct AmazoRiseLoadingOverlay_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            AmazoRiseLoadingOverlay(progress: 0.2)
                .previewDisplayName("Vertical (Legacy)")

            AmazoRiseLoadingOverlay(progress: 0.2)
                .previewDisplayName("Horizontal (Legacy)")
                .previewLayout(.fixed(width: 812, height: 375)) // Simulate landscape on older previews
        }
    }
}

