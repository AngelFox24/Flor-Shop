import Foundation

struct AlertInfo {
    struct ButtonConfig {
        let text: String
        let action: () -> Void
    }

    let tittle: String
    let message: String
    let mainButton: ButtonConfig
    let secondButton: ButtonConfig?

    init(
        tittle: String,
        message: String,
        mainButton: ButtonConfig,
        secondButton: ButtonConfig? = nil
    ) {
        self.tittle = tittle
        self.message = message
        self.mainButton = mainButton
        self.secondButton = secondButton
    }
}
