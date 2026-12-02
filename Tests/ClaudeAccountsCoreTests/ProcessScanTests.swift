import Testing
import Foundation
@testable import ClaudeAccountsCore

private let ps = """
 1001 /Applications/Claude.app/Contents/MacOS/Claude
 1002 /Applications/Claude.app/Contents/Frameworks/Claude Helper.app/Contents/MacOS/Claude Helper --type=renderer
 2001 /Applications/Claude.app/Contents/MacOS/Claude --user-data-dir=/Users/x/Library/Application Support/Claude-Ab
 2002 /Applications/Claude.app/Contents/MacOS/Claude --type=gpu-process --user-data-dir=/Users/x/Library/Application Support/Claude-Ab
 3001 /usr/bin/vim notes.txt
"""

@Test func defaultOpenedByHandCountsAsStandard() {
    let open = openFolders(psOutput: ps, support: support)
    #expect(open["/Users/x/Library/Application Support/Claude"] == 1001)
}

@Test func similarNamesDoNotMatch() {
    let open = openFolders(psOutput: ps, support: support)
    #expect(open["/Users/x/Library/Application Support/Claude-Ab"] == 2001)
    #expect(open["/Users/x/Library/Application Support/Claude-A"] == nil)
    #expect(open.count == 2)
}

@Test func spacedFolderParsed() {
    let line = " 4001 /Applications/Claude.app/Contents/MacOS/Claude --user-data-dir=/Users/x/Library/Application Support/Claude-Klant A"
    #expect(openFolders(psOutput: line, support: support)["/Users/x/Library/Application Support/Claude-Klant A"] == 4001)
}
