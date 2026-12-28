import UIKit
enum Xp {
    private static let lk = NSLock()
    private static var lt = 0.0
    private static var lv = 0.0
    private static var ls = ""
    static func beg(_ s: String) {
        lk.lock(); lv = 0; ls = s; lt = 0; lk.unlock()
        DispatchQueue.main.async { OvMg.sh.root?.pgs(s, 0.02) }
    }
    static func set(_ f: Double, _ s: String? = nil) {
        let n = ProcessInfo.processInfo.systemUptime
        lk.lock()
        if let s = s { ls = s }
        lv = max(lv, min(1, f))
        let v = lv, t = ls
        if n - lt < 0.08 && v < 1 { lk.unlock(); return }
        lt = n
        lk.unlock()
        DispatchQueue.main.async { OvMg.sh.root?.pgs(t, v) }
    }
    static func end(_ s: String, _ ok: Bool = true) {
        lk.lock(); lv = 0; ls = ""; lk.unlock()
        DispatchQueue.main.async { OvMg.sh.root?.pge(s, ok) }
    }
}
