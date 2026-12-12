import SwiftUI

struct AboutView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Image(systemName: "mic.circle.fill")
                    .font(.system(size: 64)).foregroundStyle(.cyan)
                Text("LudoNova").font(.largeTitle.bold())
                Text("واجهة عربية مستقلة لأدوات المحاكاة وقياس الاستجابة.")
                    .multilineTextAlignment(.center).foregroundStyle(.secondary)
                Divider()
                Text("لا يتصل التطبيق بخوادم Yalla Ludo، ولا ينفّذ ضغطات داخل تطبيقات أخرى. أي تكامل مباشر مع المايك يحتاج واجهة رسمية ودعماً من مطوري اللعبة.")
                    .font(.footnote).multilineTextAlignment(.center)
                Spacer()
            }
            .padding()
            .navigationTitle("حول التطبيق")
        }
    }
}
