import SwiftUI

struct StartView: View {
    let bestScore: Int
    let onStart: () -> Void

    @State private var birdY:      CGFloat = 0
    @State private var tapOpacity: Double  = 1

    var body: some View {
        ZStack {
            Color(red: 0.44, green: 0.77, blue: 0.81).ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                // Title
                VStack(spacing: -6) {
                    Text("FLAPPY")
                        .font(.system(size: 56, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                        .shadow(color: Color(red: 0.23, green: 0.47, blue: 0.51),
                                radius: 0, x: 0, y: 4)
                    Text("BIRD")
                        .font(.system(size: 42, weight: .black, design: .rounded))
                        .foregroundColor(Color(red: 0.96, green: 0.77, blue: 0.09))
                        .shadow(color: Color(red: 0.60, green: 0.47, blue: 0),
                                radius: 0, x: 0, y: 3)
                }

                Spacer().frame(height: 44)

                // Animated bird image
                Image("bird")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 72, height: 72)
                    .clipShape(Circle())
                    .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)
                    .offset(y: birdY)
                    .onAppear {
                        withAnimation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true)) {
                            birdY = -14
                        }
                    }

                Spacer().frame(height: 52)

                Text("TAP TO START")
                    .font(.system(size: 22, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                    .tracking(3)
                    .opacity(tapOpacity)
                    .onAppear {
                        withAnimation(.easeInOut(duration: 0.7).repeatForever(autoreverses: true)) {
                            tapOpacity = 0.25
                        }
                    }

                Spacer().frame(height: 30)

                if bestScore > 0 {
                    VStack(spacing: 4) {
                        Text("BEST").font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white.opacity(0.75)).tracking(2)
                        Text("\(bestScore)")
                            .font(.system(size: 36, weight: .black, design: .rounded))
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal, 28).padding(.vertical, 12)
                    .background(Color.black.opacity(0.18))
                    .cornerRadius(14)
                }

                Spacer()
            }

            // Ground strip
            VStack {
                Spacer()
                ZStack(alignment: .top) {
                    Rectangle()
                        .fill(Color(red: 0.87, green: 0.72, blue: 0.53))
                        .frame(height: 80)
                    Rectangle()
                        .fill(Color(red: 0.47, green: 0.72, blue: 0.23))
                        .frame(height: 14)
                }
            }.ignoresSafeArea()
        }
        .contentShape(Rectangle())
        .onTapGesture { onStart() }
    }
}
