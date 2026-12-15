import SwiftUI

struct CoursesView: View {
    let onSelectPrompt: (SpeakingPrompt) -> Void

    var body: some View {
        NavigationStack {
            List {
                Section("Lộ trình & Giáo trình Offline") {
                    ForEach(SampleCurriculum.courses) { course in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(course.title)
                                    .font(.headline)
                                Spacer()
                                Text("\(course.trackCount) bài")
                                    .font(.caption.weight(.semibold))
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background(Color("AccentColor").opacity(0.14))
                                    .foregroundColor(Color("AccentColor"))
                                    .clipShape(Capsule())
                            }

                            Text(course.subtitle)
                                .font(.subheadline)
                                .foregroundColor(.secondary)

                            Text("Trình độ: \(course.levelHint)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .padding(.vertical, 4)
                    }
                }

                Section("Mẫu câu thực hành nhanh theo chủ đề") {
                    ForEach(SampleCurriculum.prompts) { prompt in
                        Button {
                            onSelectPrompt(prompt)
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(prompt.category)
                                        .font(.caption.weight(.semibold))
                                        .foregroundColor(Color("AccentColor"))
                                    Spacer()
                                    Text(prompt.level.shortTitle)
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                }
                                Text(prompt.english)
                                    .font(.subheadline.weight(.medium))
                                    .foregroundColor(.primary)
                                Text(prompt.vietnamese)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            .padding(.vertical, 2)
                        }
                    }
                }
            }
            .navigationTitle("Khóa học")
        }
    }
}
