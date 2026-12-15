import SwiftUI

struct ContentView: View {
    @StateObject private var speechService = SpeechService()
    @State private var selectedTab: Int = 0
    @State private var selectedLevel: SpeakingLevel = .intermediate
    @State private var selectedPrompt: SpeakingPrompt = SampleCurriculum.prompts.first!

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView(
                selectedLevel: $selectedLevel,
                speechService: speechService,
                onStartPractice: { prompt in
                    selectedPrompt = prompt
                    selectedTab = 1
                }
            )
            .tabItem {
                Label("Trang chủ", systemImage: "house.fill")
            }
            .tag(0)

            PracticeView(
                selectedPrompt: $selectedPrompt,
                speechService: speechService
            )
            .tabItem {
                Label("Luyện nói", systemImage: "mic.fill")
            }
            .tag(1)

            CoursesView(
                onSelectPrompt: { prompt in
                    selectedPrompt = prompt
                    selectedTab = 1
                }
            )
            .tabItem {
                Label("Khóa học", systemImage: "books.vertical.fill")
            }
            .tag(2)

            SettingsView(speechService: speechService)
                .tabItem {
                    Label("Cài đặt", systemImage: "gearshape.fill")
                }
                .tag(3)
        }
        .tint(Color("AccentColor"))
    }
}

#Preview {
    ContentView()
}
