import Foundation
import IOKit.pwr_mgt

/// Holds a power assertion that keeps the Mac from idle-sleeping, like `caffeinate -i`.
/// The display may still sleep and the screen may lock; closing the lid still sleeps the Mac.
/// macOS drops the assertion when the process exits.
public final class SleepGuard {
    public static let reason = "Salter: uyku engelleme"

    private var assertionID: IOPMAssertionID?

    public init() {}

    deinit {
        if let assertionID { IOPMAssertionRelease(assertionID) }
    }

    public var isActive: Bool { assertionID != nil }

    /// Turns the assertion on or off; repeated calls with the same value do nothing.
    /// Returns false when macOS refuses to create the assertion.
    @discardableResult
    public func setActive(_ active: Bool) -> Bool {
        if active {
            guard assertionID == nil else { return true }
            var id = IOPMAssertionID(0)
            let result = IOPMAssertionCreateWithName(
                kIOPMAssertionTypePreventUserIdleSystemSleep as CFString,
                IOPMAssertionLevel(kIOPMAssertionLevelOn),
                Self.reason as CFString,
                &id
            )
            guard result == kIOReturnSuccess else { return false }
            assertionID = id
        } else if let assertionID {
            IOPMAssertionRelease(assertionID)
            self.assertionID = nil
        }
        return true
    }
}
