
import SwiftUI
import AVKit

struct TjafiOverlay: View {
    @State private var isRunning = false
    @State private var player: AVPlayer?

    private let videoURL = URL(
        string: "https://github.com/syloc2004-tech/LudoNova/raw/refs/heads/main/1403595797385417632.mp4"
    )!

    var body: some View {
        VStack(spacing: 14) {
            Text("⎊ تجافي")
                .font(.title.bold())

            ZStack {
                if let player {
                    VideoPlayer(player: player)
                        .disabled(true)
                }

                Text("بغياب أخوي حر")
                    .font(.title2.bold())
                    .foregroundColor(.white)
                    .shadow(color: .purple, radius: 8)
            }
            .frame(height: 200)
            .clipShape(RoundedRectangle(cornerRadius: 16))

            HStack {
                Button("بدء التشغيل") {
                    isRunning = true
                }

                Button("إيقاف") {
                    isRunning = false
                }
            }
            .buttonStyle(.borderedProminent)

            Text(isRunning ? "الحالة: يعمل" : "الحالة: متوقف")

            Text("© Tjafi | تجافي")
                .font(.caption)
        }
        .padding()
        .background(.black)
        .foregroundColor(.white)
        .onAppear {
            let video = AVPlayer(url: videoURL)
            player = video
            video.play()
        }
        .onDisappear {
            player?.pause()
        }
    }
}
