import Foundation
enum Fmt: String {
    case json, text
    var ext: String { self == .json ? "json" : "txt" }
}
final class Cfg {
    static let sh = Cfg()
    private let d = UserDefaults.standard
    private func k(_ s: String) -> String { "Hexiar." + s }
    var aRec: Bool {
        get { d.bool(forKey: k("autoStart")) }
        set { d.set(newValue, forKey: k("autoStart")) }
    }
    var ivl: Double {
        get { let v = d.double(forKey: k("interval")); return v > 0 ? v : 0.1 }
        set { d.set(max(0.02, newValue), forKey: k("interval")) }
    }
    var cFil: String {
        get { d.string(forKey: k("filter")) ?? "" }
        set { d.set(newValue, forKey: k("filter")) }
    }
    var fPfx: [String] {
        cFil.split(whereSeparator: { $0 == "," || $0 == " " }).map(String.init).filter { !$0.isEmpty }
    }
    var non: Bool {
        get { (d.object(forKey: k("network")) as? Bool) ?? true }
        set { d.set(newValue, forKey: k("network")) }
    }
    var prx: Bool {
        get { d.bool(forKey: k("proxy")) }
        set { d.set(newValue, forKey: k("proxy")) }
    }
    var sysC: Bool {
        get { d.bool(forKey: k("system")) }
        set { d.set(newValue, forKey: k("system")) }
    }
    var fmt: Fmt {
        get { Fmt(rawValue: d.string(forKey: k("format")) ?? "") ?? .json }
        set { d.set(newValue.rawValue, forKey: k("format")) }
    }
    var hook: Bool {
        get { (d.object(forKey: k("hook")) as? Bool) ?? true }
        set { d.set(newValue, forKey: k("hook")) }
    }
    var deep: Bool {
        get { (d.object(forKey: k("deep")) as? Bool) ?? true }
        set { d.set(newValue, forKey: k("deep")) }
    }
    var hCap: Int {
        get { let v = d.integer(forKey: k("hookCap")); return v > 0 ? v : 4000 }
        set { d.set(max(0, newValue), forKey: k("hookCap")) }
    }
    var full: Bool {
        get { d.bool(forKey: k("full")) }
        set { d.set(newValue, forKey: k("full")) }
    }
    var jhk: Bool {
        get { (d.object(forKey: k("jsHook")) as? Bool) ?? true }
        set { d.set(newValue, forKey: k("jsHook")) }
    }
    var bRt: Bool {
        get { (d.object(forKey: k("btnRight")) as? Bool) ?? true }
        set { d.set(newValue, forKey: k("btnRight")) }
    }
    var bY: Double {
        get { (d.object(forKey: k("btnY")) as? Double) ?? -1 }
        set { d.set(newValue, forKey: k("btnY")) }
    }
}
