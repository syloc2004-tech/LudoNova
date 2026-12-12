import SwiftUI

@MainActor
final class AutoDemoModel: ObservableObject {
    @Published var isRunning = false
    @Published var rate: Double = 10
    @Published var duration: Double = 60
    @Published var elapsed: Double = 0
    @Published var tapCount = 0
    @Published var lastLatencyMs = 0.0

    @AppStorage("ludonova_total_taps") private var totalTaps = 0
    @AppStorage("ludonova_sessions") private var sessions = 0
    private var task: Task<Void, Never>?

    var remaining: Int { max(0, Int(duration - elapsed)) }
    var progress: Double { duration == 0 ? 0 : min(elapsed / duration, 1) }

    func start() {
        guard !isRunning else { return }
        isRunning = true
        elapsed = 0
        tapCount = 0
        task?.cancel()
        task = Task {
            let step = 1.0 / max(rate, 1)
            while !Task.isCancelled && elapsed < duration {
                let started = ContinuousClock.now
                try? await Task.sleep(for: .seconds(step))
                if Task.isCancelled { break }
                let actual = started.duration(to: .now)
                let seconds = Double(actual.components.seconds)
                    + Double(actual.components.attoseconds) / 1e18
                lastLatencyMs = max(0, (seconds - step) * 1000)
                tapCount += 1
                totalTaps += 1
                elapsed = min(elapsed + step, duration)
            }
            if !Task.isCancelled && elapsed >= duration { sessions += 1 }
            isRunning = false
        }
    }

    func stop() {
        task?.cancel()
        task = nil
        isRunning = false
    }

    deinit { task?.cancel() }
}

struct AutoControlView: View {
    @StateObject private var model = AutoDemoModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    NovaVideoView()
                    
                    VStack(spacing: 9) {
                        Image(systemName: "mic.circle.fill")
                            .font(.system(size: 58))
                            .foregroundStyle(.cyan)
                        Text("لوحة تحكم LudoNova")
                            .font(.title2.bold())
                        Text(model.isRunning ? "المحاكاة تعمل داخل التطبيق" : "اضبط الإعدادات ثم ابدأ")
                            .foregroundStyle(.secondary)
                        ProgressView(value: model.progress)
                            .tint(.cyan)
                        HStack {
                            Text("التقدم")
                            Spacer()
                            Text("\(Int(model.progress * 100))٪")
                                .monospacedDigit()
                        }
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 20))

                    VStack(alignment: .leading, spacing: 14) {
                        HStack {
                            Text("سرعة التكرار").fontWeight(.semibold)
                            Spacer()
                            Text("\(Int(model.rate)) حدث/ث")
                                .foregroundStyle(.cyan).monospacedDigit()
                        }
                        Slider(value: $model.rate, in: 1...20, step: 1)
                            .tint(.cyan).disabled(model.isRunning)

                        HStack {
                            Text("مدة التشغيل").fontWeight(.semibold)
                            Spacer()
                            Text("\(Int(model.duration)) ثانية")
                                .foregroundStyle(.cyan).monospacedDigit()
                        }
                        Slider(value: $model.duration, in: 5...300, step: 5)
                            .tint(.cyan).disabled(model.isRunning)
                    }
                    .padding()
                    .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 20))

                    HStack(spacing: 12) {
                        metric("الضغطات التجريبية", "\(model.tapCount)", "hand.tap")
                        metric("الوقت المتبقي", "\(model.remaining) ث", "timer")
                    }
                    HStack(spacing: 12) {
                        metric("تأخير الجدولة", String(format: "%.1f ms", model.lastLatencyMs), "speedometer")
                        metric("الحالة", model.isRunning ? "يعمل" : "متوقف", "circle.fill")
                    }

                    HStack(spacing: 12) {
                        Button(action: model.start) {
                            Label("بدء", systemImage: "play.fill")
                                .frame(maxWidth: .infinity).padding()
                                .background(.green, in: RoundedRectangle(cornerRadius: 14))
                                .foregroundStyle(.white)
                        }
                        .disabled(model.isRunning)
                        Button(action: model.stop) {
                            Label("إيقاف", systemImage: "stop.fill")
                                .frame(maxWidth: .infinity).padding()
                                .background(.red, in: RoundedRectangle(cornerRadius: 14))
                                .foregroundStyle(.white)
                        }
                        .disabled(!model.isRunning)
                    }

                    Text("التكرار هنا محاكاة داخل LudoNova فقط. لا يضغط على Yalla Ludo ولا يرسل طلبات مايك إليها.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding()
            }
            .background(Color(red: 0.035, green: 0.055, blue: 0.09))
            .navigationTitle("LudoNova")
            .onDisappear { model.stop() }
        }
    }

    private func metric(_ title: String, _ value: String, _ icon: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon).foregroundStyle(.cyan)
            Text(title).font(.caption).foregroundStyle(.secondary)
            Text(value).font(.headline).monospacedDigit()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 16))
    }
}

import SwiftUI
import AVKit

struct NovaVideoView: View {
    @State private var player: AVPlayer?

    private let videoURL = URL(
        string: "https://github.com/syloc2004-tech/LudoNova/raw/refs/heads/main/1403595797385417632.mp4"
    )!

    var body: some View {
        ZStack {
            if let player {
                VideoPlayer(player: player)
                    .disabled(true)
            }

            VStack {
                Spacer()

                Text("بغياب أخوي حر")
                    .font(.system(size: 27, weight: .bold))
                    .foregroundColor(.white)
                    .shadow(color: .purple, radius: 8)

                Spacer()

                Text("© Tjafi | تجافي")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white.opacity(0.85))
                    .padding(.bottom, 12)
            }
        }
        .frame(height: 260)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .onAppear {
            let videoPlayer = AVPlayer(url: videoURL)
            player = videoPlayer
            videoPlayer.play()
        }
        .onDisappear {
            player?.pause()
        }
    }
}

