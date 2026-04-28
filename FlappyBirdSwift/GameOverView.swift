import SwiftUI

struct GameOverView: View {
    let score:     Int
    let bestScore: Int
    let onRestart: () -> Void

    @State private var slideY:  CGFloat = -220
    @State private var opacity: Double  = 0

    var isNewBest: Bool { score >= bestScore && score > 0 }

    var body: some View {
        ZStack {
            Color.black.opacity(0.52).ignoresSafeArea()

            VStack(spacing: 0) {
                Text("GAME OVER")
                    .font(.system(size: 28, weight: .black, design: .rounded))
                    .foregroundColor(Color(red: 0.90, green: 0.22, blue: 0.21))
                    .tracking(3)
                    .padding(.bottom, 24)

                HStack(spacing: 0) {
                    VStack(spacing: 4) {
                        Text("SCORE").font(.system(size: 12, weight: .bold))
                            .foregroundColor(.gray).tracking(2)
                        Text("\(score)")
                            .font(.system(size: 40, weight: .black, design: .rounded))
                            .foregroundColor(.black)
                    }.frame(maxWidth: .infinity)

                    Divider().frame(height: 52)

                    VStack(spacing: 4) {
                        Text("BEST").font(.system(size: 12, weight: .bold))
                            .foregroundColor(.gray).tracking(2)
                        Text("\(bestScore)")
                            .font(.system(size: 40, weight: .black, design: .rounded))
                            .foregroundColor(isNewBest
                                ? Color(red: 0.96, green: 0.77, blue: 0.09) : .black)
                        if isNewBest {
                            Text("NEW!")
                                .font(.system(size: 11, weight: .heavy))
                                .foregroundColor(.white)
                                .padding(.horizontal, 7).padding(.vertical, 2)
                                .background(Color(red: 0.96, green: 0.77, blue: 0.09))
                                .cornerRadius(8)
                        }
                    }.frame(maxWidth: .infinity)
                }
                .padding(.bottom, 28)

                Button(action: onRestart) {
                    Text("PLAY AGAIN")
                        .font(.system(size: 18, weight: .black, design: .rounded))
                        .foregroundColor(.white).tracking(2)
                        .padding(.vertical, 14).padding(.horizontal, 48)
                        .background(Color(red: 0.30, green: 0.69, blue: 0.31))
                        .cornerRadius(50)
                        .shadow(color: Color(red: 0.18, green: 0.49, blue: 0.20).opacity(0.4),
                                radius: 8, x: 0, y: 4)
                }
            }
            .padding(.vertical, 32).padding(.horizontal, 36)
            .background(Color.white)
            .cornerRadius(20)
            .shadow(color: .black.opacity(0.3), radius: 16, x: 0, y: 8)
            .padding(.horizontal, 40)
            .offset(y: slideY)
            .opacity(opacity)
            .onAppear {
                withAnimation(.spring(response: 0.45, dampingFraction: 0.7)) {
                    slideY = 0; opacity = 1
                }
            }
        }
    }
}
