import Foundation
import ObjectiveC
import MachO
import Darwin
enum Swzl {
    @discardableResult
    static func sw(_ cls: AnyClass, _ orig: Selector, _ repl: Selector, cm: Bool = false) -> Bool {
        guard let target: AnyClass = cm ? hmcl(cls) : cls else { return false }
        guard let om = class_getInstanceMethod(target, orig),
              let sm = class_getInstanceMethod(target, repl) else { return false }
        let add = class_addMethod(target, orig, method_getImplementation(sm), method_getTypeEncoding(sm))
        if add {
            class_replaceMethod(target, repl, method_getImplementation(om), method_getTypeEncoding(om))
        } else {
            method_exchangeImplementations(om, sm)
        }
        return true
    }
    @discardableResult
    static func hk(_ cls: AnyClass, _ sel: Selector, meta: Bool = false, _ mk: (IMP) -> Any) -> Bool {
        guard let tgt: AnyClass = meta ? hmcl(cls) : cls else { return false }
        guard let m = class_getInstanceMethod(tgt, sel) else { return false }
        let orig = method_getImplementation(m)
        let imp = imp_implementationWithBlock(mk(orig))
        let ty = method_getTypeEncoding(m)
        if !class_addMethod(tgt, sel, imp, ty) { method_setImplementation(m, imp) }
        return true
    }
}
private final class Anc {}
enum Ut {
    static let me: String = class_getImageName(Anc.self).map { String(cString: $0) } ?? ""
    static func isMe(_ p: String) -> Bool { p == me || p.hasSuffix("/Hexiar.dylib") }
    static func norm(_ p: String) -> String { p.hasPrefix("/private/") ? String(p.dropFirst(8)) : p }
    static func hex(_ v: UInt) -> String { "0x" + String(v, radix: 16) }
    static func iso(_ d: Date) -> String {
        let t = d.timeIntervalSince1970
        guard t.isFinite, t > -62135596800, t < 253402300799 else { return "" }
        var sec = time_t(t.rounded(.down))
        var tmv = tm()
        guard gmtime_r(&sec, &tmv) != nil else { return "" }
        let ms = max(0, min(999, Int((t - t.rounded(.down)) * 1000)))
        return String(format: "%04d-%02d-%02dT%02d:%02d:%02d.%03dZ", Int(tmv.tm_year) + 1900, Int(tmv.tm_mon) + 1, Int(tmv.tm_mday), Int(tmv.tm_hour), Int(tmv.tm_min), Int(tmv.tm_sec), ms)
    }
    static func stp(_ d: Date = Date()) -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyyMMdd_HHmmss"
        f.locale = Locale(identifier: "en_US_POSIX")
        return f.string(from: d)
    }
    @discardableResult
    static func gd<T>(_ d: T, _ f: () -> T) -> T {
        var r = d
        _ = sgd_blk { r = f() }
        return r
    }
    static func mp(_ n: Notification.Name) {
        if Thread.isMainThread { NotificationCenter.default.post(name: n, object: nil) }
        else { DispatchQueue.main.async { NotificationCenter.default.post(name: n, object: nil) } }
    }
    static func onM<T>(_ f: () -> T) -> T {
        Thread.isMainThread ? f() : DispatchQueue.main.sync(execute: f)
    }
    static func rect(_ r: CGRect) -> String {
        String(format: "{%.1f,%.1f,%.1f,%.1f}", r.origin.x, r.origin.y, r.size.width, r.size.height)
    }
    static func bstr(_ data: Data?, lim: Int = 256 * 1024) -> String? {
        guard let data = data, !data.isEmpty else { return nil }
        let slc = data.count > lim ? data.prefix(lim) : data
        if let s = String(data: slc, encoding: .utf8) {
            return data.count > lim ? s + "\n...[truncated, \(data.count) bytes total]" : s
        }
        let b64 = data.prefix(64 * 1024).base64EncodedString()
        return "<binary \(data.count) bytes, base64 of first \(min(data.count, 64 * 1024)) bytes>\n" + b64
    }
    static func mem() -> UInt64 {
        var info = mach_task_basic_info()
        var cnt = mach_msg_type_number_t(MemoryLayout<mach_task_basic_info>.size / MemoryLayout<integer_t>.size)
        let kr = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(cnt)) {
                task_info(mach_task_self_, task_flavor_t(MACH_TASK_BASIC_INFO), $0, &cnt)
            }
        }
        return kr == KERN_SUCCESS ? UInt64(info.resident_size) : 0
    }
}
@_silgen_name("swift_demangle")
private func sdm(_ m: UnsafePointer<CChar>?, _ n: Int, _ o: UnsafeMutablePointer<CChar>?, _ l: UnsafeMutablePointer<Int>?, _ f: UInt32) -> UnsafeMutablePointer<CChar>?
extension Ut {
    static func jobj(_ s: String?) -> Any? {
        guard let s = s, s.count < 1_000_000, let f = s.first, f == "{" || f == "[",
              let d = s.data(using: .utf8) else { return nil }
        return try? JSONSerialization.jsonObject(with: d, options: [])
    }
    static func dem(_ s: String) -> String? {
        guard s.hasPrefix("_Tt") || s.hasPrefix("$s") || s.hasPrefix("_$s") else { return nil }
        return s.withCString { p in
            guard let r = sdm(p, strlen(p), nil, nil, 0) else { return nil }
            defer { free(r) }
            let o = String(cString: r)
            return o == s ? nil : o
        }
    }
    static func ptr(_ o: AnyObject) -> String {
        hex(UInt(bitPattern: Unmanaged.passUnretained(o).toOpaque()))
    }
}
extension Notification.Name {
    static let ntu = Notification.Name("Hexiar.netUp")
    static let rcc = Notification.Name("Hexiar.recCh")
    static let fxc = Notification.Name("Hexiar.flxCh")
}
enum Grd {
    private static let key: pthread_key_t = {
        var k = pthread_key_t()
        pthread_key_create(&k, nil)
        return k
    }()
    static func ent() -> Bool {
        if pthread_getspecific(key) != nil { return false }
        pthread_setspecific(key, UnsafeRawPointer(bitPattern: 1))
        return true
    }
    static func lv() { pthread_setspecific(key, nil) }
}
extension Ut {
    static func est(_ v: Any, _ lim: Int = 3000) -> Int {
        var n = 0
        func w(_ x: Any, _ dp: Int) -> Int {
            n += 1
            if n > lim || dp > 6 { return 64 }
            switch x {
            case let s as String: return s.utf8.count + 32
            case let a as [String]: n += a.count; return a.reduce(48) { $0 + $1.utf8.count + 32 }
            case let a as [[String: Any]]:
                n += a.count
                if n > lim { return a.count * 400 }
                return a.reduce(48) { $0 + w($1, dp + 1) }
            case let a as [Any]:
                n += a.count
                if n > lim { return a.count * 120 }
                return a.reduce(48) { $0 + w($1, dp + 1) }
            case let m as [String: Any]:
                n += m.count
                return m.reduce(64) { $0 + $1.key.utf8.count + 32 + w($1.value, dp + 1) }
            default: return 24
            }
        }
        return w(v, 0)
    }
    static func sdc(_ v: Any) -> String {
        switch v {
        case let s as String: return String(s.prefix(120))
        case let n as NSNumber: return n.stringValue
        case let d as Data: return "<Data \(d.count)>"
        case let u as URL: return String(u.absoluteString.prefix(120))
        case let a as NSArray: return "<Array \(a.count)>"
        case let a as NSDictionary: return "<Dictionary \(a.count)>"
        case let a as NSSet: return "<Set \(a.count)>"
        case let o as NSObject: return "<\(NSStringFromClass(type(of: o))) \(ptr(o))>"
        default: return "<\(type(of: v))>"
        }
    }
}

enum Gate {
    static let dly: Double = 8
    private static let st: Double = {
        var mib: [Int32] = [CTL_KERN, KERN_PROC, KERN_PROC_PID, getpid()]
        var ki = kinfo_proc()
        var sz = MemoryLayout<kinfo_proc>.stride
        guard sysctl(&mib, 4, &ki, &sz, nil, 0) == 0 else { return Date().timeIntervalSince1970 }
        let t = ki.kp_proc.p_un.__p_starttime
        return Double(t.tv_sec) + Double(t.tv_usec) / 1_000_000
    }()
    static var age: Double { Date().timeIntervalSince1970 - st }
    static var rdy: Bool { age >= dly }
    static let ig: Bool = {
        for i in 0..<_dyld_image_count() {
            if let n = _dyld_get_image_name(i), strstr(n, "iGameGod") != nil { return true }
        }
        return false
    }()
    static func ok(_ f: @escaping () -> Void) -> Bool {
        if rdy { return true }
        let w = max(0.5, dly - age + 0.5)
        DispatchQueue.main.asyncAfter(deadline: .now() + w) { _ = saf { f() } }
        return false
    }
    static func rd(_ a: UInt, _ n: Int) -> Bool {
        guard n > 0, a >= 0x100000000, a < 0x800000000000 else { return false }
        var buf = [UInt8](repeating: 0, count: min(n, 4096))
        var got: vm_size_t = 0
        let n = buf.count
        return buf.withUnsafeMutableBytes { vm_read_overwrite(mach_task_self_, vm_address_t(a), vm_size_t(n), vm_address_t(UInt(bitPattern: $0.baseAddress)), &got) == KERN_SUCCESS }
    }
}
