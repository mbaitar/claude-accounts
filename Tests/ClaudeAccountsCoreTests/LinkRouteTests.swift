import Testing
@testable import ClaudeAccountsCore

@Test func linkGoesToLastUsedWindow() {
    #expect(LinkRoute(lastUsedPID: 4001, standardPID: 1001).target(for: "claude://claude.ai/login/callback?x=1") == 4001)
}

@Test func withoutLastUsedLinkGoesToStandard() {
    #expect(LinkRoute(lastUsedPID: nil, standardPID: 1001).target(for: "claude://claude.ai/new") == 1001)
}

@Test func nothingRunningMeansNoTarget() {
    #expect(LinkRoute(lastUsedPID: nil, standardPID: nil).target(for: "claude://x") == nil)
}

@Test func onlyClaudeLinksAreRouted() {
    #expect(LinkRoute(lastUsedPID: 4001, standardPID: 1001).target(for: "https://evil.example") == nil)
}
