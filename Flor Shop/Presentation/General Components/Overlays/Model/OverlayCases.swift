import FlorShopDTOs

enum OverlayCases: Equatable {
    case loading
    case alert(title: String, message: String, primaryAction: ConfirmAction)
    case editAmount(imageUrl: String?, confirm: EditAction, type: UnitType, initialAmount: Int)
}
