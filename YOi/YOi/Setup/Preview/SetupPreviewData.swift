#if DEBUG
import UIKit

enum SetupPreviewData {
    static let pages = (1...2).map { _ in
        PhotoPage(
            id: UUID(),
            jpeg: Data(),
            preview: notebook
        )
    }

    static let services = [
        ImportedService(name: "Стрижка", price: 120),
        ImportedService(name: "Фарбування", price: 340),
        ImportedService(name: "Укладка", price: 90),
        ImportedService(name: "Тонування"),
        ImportedService(name: "Зачіска", price: 150)
    ]

    static let professions = professionNames.enumerated().map { index, name in
        Profession(
            id: String(index),
            emoji: "✨",
            name: name,
            services: usualServices[name] ?? [],
            preselected: 4
        )
    }

    private static let professionNames = [
        "Нігті",
        "Волосся",
        "Барбер",
        "Брови",
        "Вії",
        "Масаж",
        "Косметолог",
        "Депіляція",
        "Візажист",
        "Колорист",
        "Тренер",
        "Психолог",
        "Репетитор",
        "Викладач мов",
        "Тату",
        "Перманентний макіяж",
        "Лазерна епіляція",
        "Фотограф",
        "Грумер",
        "Подолог",
        "Лікар-косметолог",
        "Фізіотерапевт",
        "Відновлення волосся",
        "Зачіски й коси",
        "Інструктор з водіння"
    ]

    private static let usualServices = [
        "Нігті": [
            "Манікюр з гель-лаком", "Манікюр", "Педикюр з гель-лаком",
            "Педикюр", "Нарощування нігтів", "Корекція нарощування"
        ],
        "Волосся": [
            "Жіноча стрижка", "Фарбування коренів", "Чоловіча стрижка",
            "Укладка", "Фарбування в один тон", "Тонування"
        ]
    ]

    private static let notebook = UIGraphicsImageRenderer(size: CGSize(width: 600, height: 840)).image { context in
        UIColor(red: 0.96, green: 0.91, blue: 0.92, alpha: 1).setFill()
        context.fill(CGRect(x: 0, y: 0, width: 600, height: 840))

        let notes = "вт 5\n10 Оля стрижка 120\n14 Марта фарб 340\n\nср 6\n12 Іра укладка 90"
        notes.draw(
            in: CGRect(x: 50, y: 60, width: 520, height: 740),
            withAttributes: [
                .font: UIFont.italicSystemFont(ofSize: 44),
                .foregroundColor: UIColor(red: 0.18, green: 0.11, blue: 0.39, alpha: 1)
            ]
        )
    }
}

extension ImportViewModel {
    static var sample: ImportViewModel {
        let model = sampleWithoutPages
        model.addPages(SetupPreviewData.pages)
        return model
    }

    static var sampleWithoutPages: ImportViewModel {
        ImportViewModel(calendars: CalendarsPreviewData.calendars) { _ in
            try? await Task.sleep(for: .seconds(1))
            return 5
        }
    }
}
#endif
