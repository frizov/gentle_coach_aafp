//
//  CoachBannerView.swift
//  gentle_coach_app
//
//  Created by Filip Rizov on 10/12/2026.
//

import SwiftUI

struct CoachBannerView: View {
    
    var message: String? = nil

    @State private var activeMessage: String = ""

    static let defaultMessages: [String] = [
        "“Take it easy today, champ.”",
        "“Nourish your body with calm, steady meals — no rush, no guilt.”",
        "“Ten gentle minutes of movement still counts as showing up for yourself.”",
        "“Hydrate first, breathe deep, and let consistency do the heavy lifting.”",
        "“Eat until satisfied, move until energized, rest when your body asks.”",
        "“Progress is built on kind habits repeated quietly every single day.”",
        "“Strong meals and mindful steps — your future self is already thanking you.”",
        "“Listen to your hunger, honor your recovery, and keep your pace gentle.”"
    ]

    var body: some View {
        VStack(spacing: 10) {
            Rectangle()
                .fill(Color.accentLavender.opacity(0.65))
                .frame(height: 1.5)

            HStack(spacing: 16) {
                BrandIconView(size: 28)
                    .shadow(color: .black.opacity(0.35), radius: 3, y: 2)

                MarqueeQuoteText(text: activeMessage)
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 6)
        .padding(.bottom, 10)
        .background {
            LinearGradient(
                colors: [
                    Color.black.opacity(0.28),
                    Color.black.opacity(0.12),
                    .clear
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea(edges: .top)
        }
        .onAppear {
            if let message {
                activeMessage = message
            } else if activeMessage.isEmpty {
                activeMessage = Self.defaultMessages.randomElement() ?? Self.defaultMessages[0]
            }
        }
        .onTapGesture {
            guard message == nil else { return }
            let candidates = Self.defaultMessages.filter { $0 != activeMessage }
            withAnimation(.easeInOut(duration: 0.25)) {
                activeMessage = candidates.randomElement() ?? activeMessage
            }
        }
    }
}

private struct MarqueeQuoteText: View {
    let text: String

    @State private var containerWidth: CGFloat = 0
    @State private var textWidth: CGFloat = 0
    @State private var offset: CGFloat = 0

    private var needsScroll: Bool {
        textWidth > containerWidth && containerWidth > 0
    }

    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width

            ZStack(alignment: needsScroll ? .leading : .trailing) {
                quoteLabel
                    .fixedSize(horizontal: true, vertical: false)
                    .background(
                        GeometryReader { textGeo in
                            Color.clear
                                .onAppear {
                                    textWidth = textGeo.size.width
                                    containerWidth = width
                                }
                                .onChange(of: text) { _, _ in
                                    textWidth = textGeo.size.width
                                }
                                .onChange(of: width) { _, newWidth in
                                    containerWidth = newWidth
                                }
                        }
                    )
                    .offset(x: needsScroll ? offset : 0)
            }
            .frame(width: width, height: geo.size.height, alignment: needsScroll ? .leading : .trailing)
            .clipped()
            .mask {
                if needsScroll {
                    HStack(spacing: 0) {
                        LinearGradient(colors: [.clear, .black], startPoint: .leading, endPoint: .trailing)
                            .frame(width: 12)
                        Color.black
                        LinearGradient(colors: [.black, .clear], startPoint: .leading, endPoint: .trailing)
                            .frame(width: 12)
                    }
                } else {
                    Color.black
                }
            }
            .task(id: "\(text)-\(Int(containerWidth))-\(Int(textWidth))") {
                offset = 0
                guard needsScroll else { return }

                let overflow = textWidth - containerWidth + 12
                let duration = max(3.5, Double(overflow) / 32.0)

                while !Task.isCancelled {
                    // Pause at start so the opening words are readable
                    try? await Task.sleep(for: .seconds(1.6))
                    guard !Task.isCancelled else { return }

                    // Scroll smoothly to reveal the end of the message
                    withAnimation(.linear(duration: duration)) {
                        offset = -overflow
                    }
                    try? await Task.sleep(for: .seconds(duration + 1.4))
                    guard !Task.isCancelled else { return }

                    // Gently glide back to the beginning
                    withAnimation(.easeInOut(duration: 0.9)) {
                        offset = 0
                    }
                    try? await Task.sleep(for: .seconds(1.0))
                }
            }
        }
        .frame(height: 24)
    }

    private var quoteLabel: some View {
        Text(text)
            .font(.subheadline.weight(.regular))
            .tracking(2.2)
            .foregroundStyle(Color.primaryText.opacity(0.92))
            .lineLimit(1)
    }
}


extension View {
    func coachTopBanner(message: String? = nil) -> some View {
        self.safeAreaInset(edge: .top, spacing: 0) {
            CoachBannerView(message: message)
        }
    }
}

#Preview {
    VStack {
        CoachBannerView()
        Spacer()
    }
    .bhutaneseOcherBackground()
    .preferredColorScheme(.dark)
}
