import UIKit

func pasteFromClipboard() -> String {
    return UIPasteboard.general.string ?? ""
}
