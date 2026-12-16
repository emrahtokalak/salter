import Foundation
import IOKit.pwr_mgt
import Testing
@testable import SalterCore

@Suite(.serialized) struct SleepGuardTests {
    /// Names of this process's power assertions, as `pmset -g assertions` would list them.
    func ownAssertionNames() -> [String] {
        var unmanaged: Unmanaged<CFDictionary>?
        guard IOPMCopyAssertionsByProcess(&unmanaged) == kIOReturnSuccess,
              let byProcess = unmanaged?.takeRetainedValue() as? [NSNumber: [[String: Any]]],
              let mine = byProcess[NSNumber(value: getpid())] else { return [] }
        return mine.compactMap { $0["AssertName"] as? String }
    }

    @Test func holdsAndReleasesAssertion() {
        let guardian = SleepGuard()
        #expect(!guardian.isActive)
        #expect(guardian.setActive(true))
        #expect(guardian.isActive)
        #expect(ownAssertionNames().filter { $0 == SleepGuard.reason }.count == 1)
        #expect(guardian.setActive(true))
        #expect(ownAssertionNames().filter { $0 == SleepGuard.reason }.count == 1)
        guardian.setActive(false)
        #expect(!guardian.isActive)
        #expect(!ownAssertionNames().contains(SleepGuard.reason))
        guardian.setActive(false)
        #expect(!guardian.isActive)
    }

    @Test func releasesOnDeinit() {
        do {
            let guardian = SleepGuard()
            guardian.setActive(true)
            #expect(ownAssertionNames().contains(SleepGuard.reason))
        }
        #expect(!ownAssertionNames().contains(SleepGuard.reason))
    }
}
