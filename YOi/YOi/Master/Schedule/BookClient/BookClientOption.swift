struct BookClientOption: Identifiable {
    let id: String
    let title: String
    let subtitle: String?
    let initial: String
    let isSelected: Bool
}

extension BookClientOption {
    init(client: Client, isSelected: Bool) {
        let item = ClientItem(client: client)

        self.init(
            id: item.id,
            title: item.title,
            subtitle: item.subtitle,
            initial: item.initial,
            isSelected: isSelected
        )
    }
}
