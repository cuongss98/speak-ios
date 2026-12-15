import Foundation

enum SpeakingLevel: String, CaseIterable, Identifiable {
    case foundation = "Foundation (TOEIC 350-450)"
    case elementary = "Elementary (TOEIC 451-550)"
    case preIntermediate = "Pre-Intermediate (TOEIC 551-650)"
    case intermediate = "Intermediate (TOEIC 651-750)"
    case upperIntermediate = "Upper-Intermediate (TOEIC 751-850)"
    case advanced = "Advanced (TOEIC 851-920)"
    case proficient = "Proficient (TOEIC 921-990)"

    var id: String { rawValue }

    var shortTitle: String {
        switch self {
        case .foundation: return "Foundation"
        case .elementary: return "Elementary"
        case .preIntermediate: return "Pre-Int"
        case .intermediate: return "Intermediate"
        case .upperIntermediate: return "Upper-Int"
        case .advanced: return "Advanced"
        case .proficient: return "Proficient"
        }
    }

    var goalDescription: String {
        switch self {
        case .foundation: return "Câu giao tiếp cơ bản hằng ngày"
        case .elementary: return "Tình huống quen thuộc ở đời sống & văn phòng"
        case .preIntermediate: return "Hội thoại hằng ngày tự tin hơn"
        case .intermediate: return "Giao tiếp công việc, báo cáo tiến độ"
        case .upperIntermediate: return "Trao đổi linh hoạt trong cuộc họp & dự án"
        case .advanced: return "Thuyết trình, đàm phán chuyên nghiệp"
        case .proficient: return "Diễn đạt tự nhiên, chuyên sâu như người bản xứ"
        }
    }
}

struct SpeakingPrompt: Identifiable, Hashable {
    let id: String
    let english: String
    let vietnamese: String
    let context: String
    let category: String
    let level: SpeakingLevel
}

struct WordMatch: Identifiable, Equatable {
    let id: Int
    let word: String
    let matched: Bool
}

struct PronunciationResult: Equatable {
    let accuracyScore: Int
    let fluencyScore: Int
    let overallScore: Int
    let wordsPerMinute: Int
    let wordMatches: [WordMatch]
    let feedbackVi: String
}

struct CourseSummary: Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let trackCount: Int
    let levelHint: String
}

enum SampleCurriculum {
    static let prompts: [SpeakingPrompt] = [
        SpeakingPrompt(
            id: "daily-intro-01",
            english: "Hi everyone, I'm Minh and I work as a software developer.",
            vietnamese: "Chào mọi người, mình là Minh và hiện đang làm lập trình viên phần mềm.",
            context: "Giới thiệu bản thân nhanh trong buổi gặp mặt nhóm mới.",
            category: "Giao tiếp công sở",
            level: .foundation
        ),
        SpeakingPrompt(
            id: "daily-coffee-02",
            english: "Could I get an iced latte with less sugar, please?",
            vietnamese: "Cho mình một ly latte đá ít đường được không ạ?",
            context: "Gọi đồ uống lịch sự tại quán cà phê.",
            category: "Đời sống hằng ngày",
            level: .elementary
        ),
        SpeakingPrompt(
            id: "work-standup-03",
            english: "Yesterday I finished the login screen, and today I'll work on API testing.",
            vietnamese: "Hôm qua tôi đã làm xong màn hình đăng nhập, hôm nay tôi sẽ kiểm thử API.",
            context: "Cập nhật tiến độ nhanh trong buổi họp daily standup.",
            category: "Công nghệ thông tin",
            level: .preIntermediate
        ),
        SpeakingPrompt(
            id: "work-help-04",
            english: "Sorry to bother you, could you take a quick look at this deployment error?",
            vietnamese: "Xin lỗi đã làm phiền, bạn xem giúp mình lỗi triển khai này một chút được không?",
            context: "Nhờ đồng nghiệp hỗ trợ xử lý sự cố kỹ thuật.",
            category: "Công nghệ thông tin",
            level: .intermediate
        ),
        SpeakingPrompt(
            id: "procure-quote-05",
            english: "Could you send us an updated quotation with your best lead time by Friday?",
            vietnamese: "Bạn có thể gửi lại báo giá mới kèm thời gian giao hàng tốt nhất trước thứ Sáu không?",
            context: "Trao đổi với nhà cung cấp trong quy trình thu mua.",
            category: "Thu mua & Cung ứng",
            level: .intermediate
        ),
        SpeakingPrompt(
            id: "procure-moq-06",
            english: "If we increase the order volume, would you consider lowering the unit price?",
            vietnamese: "Nếu chúng tôi tăng số lượng đặt hàng, bên bạn có cân nhắc giảm đơn giá không?",
            context: "Đàm phán giá và số lượng tối thiểu (MOQ) với đối tác.",
            category: "Thu mua & Cung ứng",
            level: .upperIntermediate
        ),
        SpeakingPrompt(
            id: "meeting-priority-07",
            english: "Let's align on the top three priorities before we commit to next week's deadline.",
            vietnamese: "Hãy thống nhất ba ưu tiên hàng đầu trước khi chốt hạn chót cho tuần tới.",
            context: "Điều phối cuộc họp dự án để tránh quá tải tiến độ.",
            category: "Họp & Điều phối",
            level: .advanced
        ),
        SpeakingPrompt(
            id: "exec-tradeoff-08",
            english: "While the short-term cost is slightly higher, this architecture significantly reduces maintenance risk.",
            vietnamese: "Tuy chi phí ngắn hạn có nhỉnh hơn một chút, kiến trúc này giúp giảm đáng kể rủi ro bảo trì.",
            context: "Bảo vệ phương án kỹ thuật trước ban lãnh đạo.",
            category: "Giao tiếp chuyên sâu",
            level: .proficient
        )
    ]

    static let courses: [CourseSummary] = [
        CourseSummary(
            id: "academy",
            title: "SpeakFlow Academy",
            subtitle: "25 chủ đề thực chiến từ TOEIC 350 đến 990 (299 bài tập)",
            trackCount: 25,
            levelHint: "TOEIC 350-990"
        ),
        CourseSummary(
            id: "speaknow2",
            title: "Speak Now 2",
            subtitle: "Giao tiếp phản xạ đời sống & hội thoại ngắn tự nhiên",
            trackCount: 84,
            levelHint: "Pre-Intermediate"
        ),
        CourseSummary(
            id: "speaknow3",
            title: "Speak Now 3",
            subtitle: "Mở rộng diễn đạt ý kiến, kể chuyện và thảo luận",
            trackCount: 88,
            levelHint: "Intermediate"
        ),
        CourseSummary(
            id: "speakingnaturally",
            title: "Speaking Naturally",
            subtitle: "Cụm từ lịch sự, từ chối khéo và phản hồi như người bản xứ",
            trackCount: 47,
            levelHint: "Upper-Intermediate"
        ),
        CourseSummary(
            id: "workplace1",
            title: "Collins Workplace English 1",
            subtitle: "Tiếng Anh công sở nền tảng: gọi điện, họp nhóm, email",
            trackCount: 64,
            levelHint: "Elementary - Pre-Int"
        ),
        CourseSummary(
            id: "workplace2",
            title: "Collins Workplace English 2",
            subtitle: "Đàm phán, thuyết trình và xử lý tình huống với khách hàng",
            trackCount: 85,
            levelHint: "Intermediate - Advanced"
        ),
        CourseSummary(
            id: "f2felem",
            title: "Cambridge face2face Elementary",
            subtitle: "Nền tảng phát âm, nghe hiểu và mẫu câu sinh hoạt cơ bản",
            trackCount: 54,
            levelHint: "Elementary"
        ),
        CourseSummary(
            id: "f2fint",
            title: "Cambridge face2face Intermediate",
            subtitle: "Luyện phản xạ nghe nói chủ đề công việc và du lịch",
            trackCount: 29,
            levelHint: "Intermediate"
        ),
        CourseSummary(
            id: "f2fupper",
            title: "Cambridge face2face Upper-Intermediate",
            subtitle: "Tranh luận, diễn đạt sắc thái và giao tiếp chuyên nghiệp",
            trackCount: 27,
            levelHint: "Upper-Intermediate"
        )
    ]
}
