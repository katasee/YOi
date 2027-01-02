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

    static let professions = (try? ProfessionCatalog(language: "uk"))?.professions ?? []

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
