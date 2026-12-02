import Testing
@testable import ClaudeAccountsCore

@Test func loginLinkGoesToArmedAccount() {
    let route = LoginRoute(armedPID: 4001, standardPID: 1001)
    #expect(route.target(for: "claude://claude.ai/login/callback?x=1") == 4001)
}

@Test func otherLinksGoToStandard() {
    #expect(LoginRoute(armedPID: nil, standardPID: 1001).target(for: "claude://claude.ai/new") == 1001)
}

@Test func nothingRunningMeansNoTarget() {
    #expect(LoginRoute(armedPID: nil, standardPID: nil).target(for: "claude://x") == nil)
}

@Test func onlyClaudeLinksAreRouted() {
    #expect(LoginRoute(armedPID: 4001, standardPID: 1001).target(for: "https://evil.example") == nil)
}
