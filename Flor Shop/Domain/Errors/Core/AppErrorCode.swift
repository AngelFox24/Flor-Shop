import Foundation

nonisolated protocol AppErrorCode: Sendable, RawRepresentable, CaseIterable
where RawValue == Int {
    static var category: ErrorCategory { get }
    var descriptor: ErrorDescriptor { get }
}
