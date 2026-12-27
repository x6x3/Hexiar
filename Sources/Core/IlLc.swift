import Foundation
final class IlLc {
    static let sh = IlLc()
    private(set) var adr: UInt = 0
    private(set) var lst: UInt = 0
    private(set) var cn = ""
    private(set) var rs: Set<UInt> = []
    private var tm: DispatchSourceTimer?
    private var gen = 0
    private var tk = 0
    var gn: Int { gen }
    var on: Bool { tm != nil }
    func beg() {
        guard tm == nil else { return }
        tk = 0
        let t = DispatchSource.makeTimerSource(queue: .main)
        t.schedule(deadline: .now(), repeating: 2.5, leeway: .milliseconds(300))
        t.setEventHandler { [weak self] in self?.res() }
        t.resume()
        tm = t
    }
    func end() {
        tm?.cancel(); tm = nil
        if adr != 0 { lst = adr }
        adr = 0; rs = []
        var z: UInt64 = 0
        trh_loc(&z, 0)
    }
    func fin() {
        if !IlLv.sh.on && !IlTc.sh.on { end() }
    }
    private func rfs(_ q: UnsafeMutableRawPointer) {
        let w = Ut.gd([Any]()) { ixwk(q, 3, 160) }
        var s = Set<UInt>()
        var l = [UInt64]()
        for e in w {
            guard let d = e as? [String: Any], let n = d["a"] as? NSNumber else { continue }
            s.insert(UInt(truncating: n))
            if l.count < 64 { l.append(n.uint64Value) }
        }
        rs = s
        trh_loc(&l, UInt32(l.count))
        IlWp.sh.reb()
    }
    func res() {
        guard tm != nil, ixld(), i2dm() != nil else { return }
        tk += 1
        if adr != 0, ixok(UnsafeRawPointer(bitPattern: adr)) != nil, tk % 3 != 0 {
            if let q = UnsafeMutableRawPointer(bitPattern: adr) { rfs(q) }
            return
        }
        let cl = IlSn.tgs().first ?? "Player_move_c"
        let p = IlPf.sh.tm("local") { Ut.gd(nil as UnsafeMutableRawPointer?) { ixlc(Cfg.sh.lcp, cl) } }
        let a = p.map { UInt(bitPattern: $0) } ?? 0
        if a != adr {
            adr = a
            if a != 0 { lst = a }
            gen += 1
            if IlLv.sh.on { IlLv.sh.rfn() }
            cn = p.flatMap { ixok($0) }.flatMap { ixcn($0) } ?? ""
        }
        guard let q = p else { rs = []; var z: UInt64 = 0; trh_loc(&z, 0); return }
        rfs(q)
    }
}
