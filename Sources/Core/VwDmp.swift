import UIKit
enum VwDmp {
    private static let maxN = 20_000
    static func wins() -> [UIWindow] {
        Ut.onM {
            UIApplication.shared.connectedScenes
                .compactMap { $0 as? UIWindowScene }
                .flatMap { $0.windows }
                .filter { !($0 is OvWin) }
        }
    }
    static func aWin() -> UIWindow? {
        let w = wins()
        return w.first(where: { $0.isKeyWindow }) ?? w.first
    }
    static func tvc() -> UIViewController? {
        Ut.onM {
            var vc = aWin()?.rootViewController
            while true {
                if let p = vc?.presentedViewController { vc = p }
                else if let n = vc as? UINavigationController, let v = n.visibleViewController, v !== n { vc = v }
                else if let t = vc as? UITabBarController, let s = t.selectedViewController { vc = s }
                else { break }
            }
            return vc
        }
    }
    static func txt(of v: UIView) -> String? {
        if let l = v as? UILabel { return l.text }
        if let b = v as? UIButton { return b.currentTitle ?? b.titleLabel?.text }
        if let t = v as? UITextField { return t.text ?? t.placeholder }
        if let t = v as? UITextView { return t.text }
        return nil
    }
    static func desc(_ v: UIView, dep: Int, cnt: inout Int) -> [String: Any] {
        cnt += 1
        var d: [String: Any] = [
            "class": NSStringFromClass(type(of: v)),
            "address": Ut.hex(UInt(bitPattern: Unmanaged.passUnretained(v).toOpaque())),
            "frame": Ut.rect(v.frame),
            "bounds": Ut.rect(v.bounds),
            "hidden": v.isHidden,
            "alpha": Double(v.alpha),
            "tag": v.tag,
            "userInteraction": v.isUserInteractionEnabled
        ]
        if let id = v.accessibilityIdentifier, !id.isEmpty { d["accessibilityIdentifier"] = id }
        if let t = txt(of: v), !t.isEmpty { d["text"] = String(t.prefix(200)) }
        if let vc = v.next as? UIViewController { d["viewController"] = NSStringFromClass(type(of: vc)) }
        if dep < 60 && cnt < maxN {
            let kids = v.subviews.map { desc($0, dep: dep + 1, cnt: &cnt) }
            if !kids.isEmpty { d["subviews"] = kids }
        }
        return d
    }
    static func tree() -> [[String: Any]] {
        Ut.onM {
            var cnt = 0
            return wins().map { w in
                var d = desc(w, dep: 0, cnt: &cnt)
                d["windowLevel"] = Double(w.windowLevel.rawValue)
                d["isKey"] = w.isKeyWindow
                if let r = w.rootViewController { d["rootViewController"] = NSStringFromClass(type(of: r)) }
                return d
            }
        }
    }
    static func snf() -> [String: String] {
        Ut.onM {
            var out = [String: String]()
            var cnt = 0
            func walk(_ v: UIView, _ path: String) {
                guard cnt < maxN else { return }
                cnt += 1
                var s = "\(Ut.rect(v.frame))|h=\(v.isHidden ? 1 : 0)|a=\(String(format: "%.2f", v.alpha))"
                if let t = txt(of: v), !t.isEmpty { s += "|\"\(t.prefix(60))\"" }
                out[path] = s
                for (i, c) in v.subviews.enumerated() {
                    walk(c, path + "/" + NSStringFromClass(type(of: c)) + "[\(i)]")
                }
            }
            for (i, w) in wins().enumerated() { walk(w, "\(NSStringFromClass(type(of: w)))[\(i)]") }
            return out
        }
    }
}
