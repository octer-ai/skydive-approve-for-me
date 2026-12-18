import Foundation
import SQLite3

// Only query whether this preset was recorded after the start of this attempt.
// Do not retrieve, export or modify the user's other messages.
func receiptTime(since:TimeInterval) -> TimeInterval? {
    let fm = FileManager.default
    let folder = fm.homeDirectoryForCurrentUser.appendingPathComponent("Library/Application Support/com.openai.sky.dive/Tasks")
    guard let dirs = try? fm.contentsOfDirectory(at:folder,includingPropertiesForKeys:nil) else { return nil }
    let paths = dirs.map { $0.appendingPathComponent("primary.sqlite3").path }.filter { fm.fileExists(atPath:$0) }
    guard paths.count == 1 else { return nil }
    var db:OpaquePointer?
    defer { sqlite3_close(db) }
    guard sqlite3_open_v2(paths[0],&db,SQLITE_OPEN_READONLY,nil) == SQLITE_OK else { return nil }
    var stmt:OpaquePointer?
    defer { sqlite3_finalize(stmt) }
    let query = "SELECT created FROM history_items WHERE kind='user_text' AND created >= ? AND created < ? AND instr(record,CAST(? AS BLOB))>0 ORDER BY created LIMIT 1"
    guard sqlite3_prepare_v2(db,query,-1,&stmt,nil) == SQLITE_OK else { return nil }
    sqlite3_bind_double(stmt,1,since)
    sqlite3_bind_double(stmt,2,since+10)
    return draftPrompt.withCString { text in
        sqlite3_bind_text(stmt,3,text,-1,nil)
        return sqlite3_step(stmt) == SQLITE_ROW ? sqlite3_column_double(stmt,0) : nil
    }
}
