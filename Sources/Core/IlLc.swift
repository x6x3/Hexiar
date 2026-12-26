import Foundation
final class IlLc {
    static let sh = IlLc()
    private(set) var adr: UInt = 0
    private(set) var cn = ""
    private(set) var rs: Set<UInt> = []
    private var tm: DispatchSourceTimer?
    private var gen = 0
    var gn: Int { gen }
    var on: Bool { tm != nil }
    func beg() {
        guard tm == nil else { return }
        let t = DispatchSource.makeTimerSource(queue: .main)
        t.schedule(deadline: .now(), repeating: 2.5, leeway: .milliseconds(300))
        t.setEventHandler { [weak self] in self?.res() }
        t.resume()
        tm = t
    }
    func end() {
        tm?.cancel(); tm = nil
        adr = 0; rs = []
        var z: UInt64 = 0
        trh_loc(&z, 0)
    }
    func res() {
        guard ixld(), i2dm() != nil else { return }
        let cl = IlSn.tgs().first ?? "Player_move_c"
        let p = IlPf.sh.tm("local") { ixlc(Cfg.sh.lcp, cl) }
        let a = p.map { UInt(bitPattern: $0) } ?? 0
        if a != adr {
            adr = a
            gen += 1
            if IlLv.sh.on { IlLv.sh.rfn() }
            cn = p.flatMap { ixok($0) }.flatMap { ixcn($0) } ?? ""
        }
        guard let q = p else { rs = []; var z: UInt64 = 0; trh_loc(&z, 0); return }
        let w = ixwk(q, 3, 160)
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
}
