import SwiftUI

struct ActivityView: View {
    @AppStorage("ludonova_total_taps") private var totalTaps = 0
    @AppStorage("ludonova_sessions") private var sessions = 0

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                row("إجمالي الأحداث التجريبية", "\(totalTaps)", "hand.tap")
                row("الجلسات المكتملة", "\(sessions)", "checkmark.circle")
                Text("إحصاءات محلية محفوظة على هذا الجهاز.")
                    .font(.footnote).foregroundStyle(.secondary)
                Spacer()
            }
            .padding()
            .navigationTitle("سجل النشاط")
        }
    }

    private func row(_ title: String, _ value: String, _ icon: String) -> some View {
        HStack {
            Image(systemName: icon).font(.title2).foregroundStyle(.cyan)
            Text(title)
            Spacer()
            Text(value).font(.title3.bold()).monospacedDigit()
        }
        .padding()
        .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 16))
    }
}
