import Foundation
enum Fmt: String {
    case json, text
    var ext: String { self == .json ? "json" : "txt" }
}
final class Cfg {
    static let sh = Cfg()
    static let ver = "1.7.1"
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
    var tcf: String {
        get { d.string(forKey: k("trcls")) ?? "" }
        set { d.set(newValue, forKey: k("trcls")) }
    }
    var snc: String {
        get { d.string(forKey: k("snapcls")) ?? "Player_move_c" }
        set { d.set(newValue, forKey: k("snapcls")) }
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
    var skt: Bool {
        get { (d.object(forKey: k("socket")) as? Bool) ?? false }
        set { d.set(newValue, forKey: k("socket")) }
    }
    var asv: Bool {
        get { (d.object(forKey: k("autoSave")) as? Bool) ?? true }
        set { d.set(newValue, forKey: k("autoSave")) }
    }
    var asi: Int {
        get { let v = d.integer(forKey: k("autoSaveSec")); return [5, 10, 15, 30, 60].contains(v) ? v : 10 }
        set { d.set(newValue, forKey: k("autoSaveSec")) }
    }
    var lit: Bool {
        get { (d.object(forKey: k("lite")) as? Bool) ?? true }
        set { d.set(newValue, forKey: k("lite")) }
    }
    var atr: Bool {
        get { (d.object(forKey: k("autoTrace")) as? Bool) ?? true }
        set { d.set(newValue, forKey: k("autoTrace")) }
    }
    var ast: Bool {
        get { (d.object(forKey: k("autoStatic")) as? Bool) ?? true }
        set { d.set(newValue, forKey: k("autoStatic")) }
    }
    var ahk: Bool {
        get { (d.object(forKey: k("autoHook")) as? Bool) ?? true }
        set { d.set(newValue, forKey: k("autoHook")) }
    }
    var lcp: String {
        get { d.string(forKey: k("localPath")) ?? "WeaponManager.myPlayerMoveC" }
        set { d.set(newValue, forKey: k("localPath")) }
    }
    var ila: Bool {
        get { d.bool(forKey: k("trackAll")) }
        set { d.set(newValue, forKey: k("trackAll")) }
    }
    var tcm: String {
        get { d.string(forKey: k("methCls")) ?? "Player_move_c,WeaponSounds,WeaponManager,PlayerDamageable" }
        set { d.set(newValue, forKey: k("methCls")) }
    }
    var tmx: Int {
        get { let v = d.integer(forKey: k("methMax")); return v > 0 ? v : 120 }
        set { d.set(max(1, min(190, newValue)), forKey: k("methMax")) }
    }
    var tcp: Int {
        get { let v = d.integer(forKey: k("methRate")); return v > 0 ? v : 400 }
        set { d.set(max(10, newValue), forKey: k("methRate")) }
    }
    var rin: Bool {
        get { d.bool(forKey: k("hookInvoke")) }
        set { d.set(newValue, forKey: k("hookInvoke")) }
    }
    var tga: Bool {
        get { d.bool(forKey: k("accessors")) }
        set { d.set(newValue, forKey: k("accessors")) }
    }
    var bkm: [String] {
        get { d.stringArray(forKey: k("bookmarks")) ?? [] }
        set { d.set(newValue, forKey: k("bookmarks")) }
    }
    private func fg(_ n: String, _ df: Bool) -> Bool { (d.object(forKey: k(n)) as? Bool) ?? df }
    var dMt: Bool { get { fg("dMt", true) } set { d.set(newValue, forKey: k("dMt")) } }
    var dFw: Bool { get { fg("dFw", true) } set { d.set(newValue, forKey: k("dFw")) } }
    var dPw: Bool { get { fg("dPw", true) } set { d.set(newValue, forKey: k("dPw")) } }
    var dRp: Bool { get { fg("dRp", true) } set { d.set(newValue, forKey: k("dRp")) } }
    var dLr: Bool { get { fg("dLr", true) } set { d.set(newValue, forKey: k("dLr")) } }
    var dDo: Bool { get { fg("dDo", true) } set { d.set(newValue, forKey: k("dDo")) } }
    var dCg: Bool { get { fg("dCg", true) } set { d.set(newValue, forKey: k("dCg")) } }
    var dFa: Bool { get { fg("dFa", false) } set { d.set(newValue, forKey: k("dFa")) } }
    var dXt: Bool { get { fg("dXt", true) } set { d.set(newValue, forKey: k("dXt")) } }
    var dHg: Bool { get { fg("dHg", false) } set { d.set(newValue, forKey: k("dHg")) } }
    var dRd: Bool { get { fg("dRd", true) } set { d.set(newValue, forKey: k("dRd")) } }
    func rst() {
        for x in ["autoStart", "interval", "filter", "network", "proxy", "system", "format", "hook", "deep", "hookCap", "full", "jsHook", "socket", "autoSave", "autoSaveSec", "lite", "autoTrace", "autoStatic", "autoHook", "hideRec", "pnlW", "pnlH", "localPath", "trackAll", "methCls", "methMax", "methRate", "hookInvoke", "accessors", "bookmarks", "dMt", "dFw", "dPw", "dRp", "dLr", "dDo", "dCg", "dHg", "dRd", "dFa", "dXt"] { d.removeObject(forKey: k(x)) }
    }
    var hrc: Bool {
        get { d.bool(forKey: k("hideRec")) }
        set { d.set(newValue, forKey: k("hideRec")) }
    }
    var pnW: Double {
        get { let v = d.double(forKey: k("pnlW")); return v > 0 ? v : 0 }
        set { d.set(newValue, forKey: k("pnlW")) }
    }
    var pnH: Double {
        get { let v = d.double(forKey: k("pnlH")); return v > 0 ? v : 0 }
        set { d.set(newValue, forKey: k("pnlH")) }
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
