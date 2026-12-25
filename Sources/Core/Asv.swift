import UIKit
import Darwin
final class Asv {
    static let sh = Asv()
    private let q = DispatchQueue(label: "hexiar.asv", qos: .userInitiated)
    private let wq = DispatchQueue(label: "hexiar.wdg", qos: .userInitiated)
    private let lk = NSLock()
    private var act = false
    private var tmr: DispatchSourceTimer?
    private var wdg: DispatchSourceTimer?
    private var bsy = false
    private var lst: TimeInterval = 0
    private var pong: TimeInterval = 0
    private var pnd = false
    private var frz = false
    private var cur = [URL]()
    private var chk = Data()
    private var ncn = 0
    private var trn = false
    private var seq = 0
    private var obs = false
    var ack = false
    let dir = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("HexiarAuto", isDirectory: true)
    private static func now() -> TimeInterval { ProcessInfo.processInfo.systemUptime }
    var ago: TimeInterval? {
        lk.lock(); defer { lk.unlock() }
        return act && lst > 0 ? Asv.now() - lst : nil
    }
    var on: Bool { lk.lock(); defer { lk.unlock() }; return act }
    func ini() {
        q.async { [self] in
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            for u in (try? FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil)) ?? [] where u.pathExtension == "tmp" {
                try? FileManager.default.removeItem(at: u)
            }
        }
    }
    func beg() {
        guard Cfg.sh.asv else { return }
        let iv = Double(Cfg.sh.asi)
        lk.lock()
        act = true; lst = 0; pong = Asv.now(); pnd = false; frz = false; bsy = false; cur = []
        lk.unlock()
        q.async { [self] in
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            chk = Data(); ncn = 0; trn = false; seq = 0
        }
        let t = DispatchSource.makeTimerSource(queue: q)
        t.schedule(deadline: .now() + iv, repeating: iv, leeway: .milliseconds(200))
        t.setEventHandler { [weak self] in self?.sav("timer") }
        let w = DispatchSource.makeTimerSource(queue: wq)
        w.schedule(deadline: .now() + 0.5, repeating: 0.5, leeway: .milliseconds(100))
        w.setEventHandler { [weak self] in self?.wtk() }
        lk.lock()
        tmr?.cancel(); wdg?.cancel()
        tmr = t; wdg = w
        let o = obs
        obs = true
        lk.unlock()
        t.resume(); w.resume()
        if !o {
            NotificationCenter.default.addObserver(forName: UIApplication.didEnterBackgroundNotification, object: nil, queue: nil) { _ in
                Asv.sh.q.async { Asv.sh.sav("background") }
            }
        }
    }
    func end() {
        lk.lock()
        act = false
        tmr?.cancel(); wdg?.cancel()
        tmr = nil; wdg = nil
        lk.unlock()
    }
    func clr() {
        q.async { [self] in
            lk.lock()
            let l = cur
            cur = []
            lk.unlock()
            for u in l { try? FileManager.default.removeItem(at: u) }
            chk = Data(); ncn = 0; trn = false
        }
    }
    private func wtk() {
        let n = Asv.now()
        lk.lock()
        guard act else { lk.unlock(); return }
        let gap = n - pong
        let snd = !pnd
        if snd { pnd = true }
        var fl = false
        if gap > 3 && !frz { frz = true; fl = true } else if gap < 1.5 { frz = false }
        lk.unlock()
        if snd {
            DispatchQueue.main.async { [self] in
                lk.lock(); pong = Asv.now(); pnd = false; lk.unlock()
            }
        }
        if fl {
            NSLog("[Hexiar] main thread unresponsive for %.1fs, flushing recording to autosave", gap)
            q.async { [self] in sav("freeze") }
        }
    }
    private func ser(_ o: Any) -> Data? {
        guard JSONSerialization.isValidJSONObject(o) else { return nil }
        return try? JSONSerialization.data(withJSONObject: o)
    }
    private func net(_ since: Date) -> [[String: Any]] {
        guard let l = NLog.sh.snp(since, 0.3) else { return [] }
        return l.suffix(400).map { e in
            var d: [String: Any] = ["id": e.id, "kind": e.kind, "timestamp": Ut.iso(e.beg), "method": e.mtd, "url": String(e.url.prefix(500)),
                                    "requestSize": e.rqSz, "responseSize": e.rsSz, "finished": e.fin]
            if let c = e.code { d["statusCode"] = c }
            if let t = e.dur { d["durationMs"] = Int(t * 1000) }
            if let r = e.error { d["error"] = r }
            return d
        }
    }
    private func sav(_ rsn: String) {
        lk.lock()
        guard act, !bsy else { lk.unlock(); return }
        bsy = true
        lk.unlock()
        defer { lk.lock(); bsy = false; lk.unlock() }
        guard let s = DyRc.sh.snp(ncn, 0.5) else {
            NSLog("[Hexiar] autosave skipped, recorder lock busy")
            return
        }
        if s.evs.isEmpty, seq > 0, rsn == "timer" {
            lk.lock(); lst = Asv.now(); lk.unlock()
            return
        }
        if !s.evs.isEmpty {
            if chk.count < 96_000_000 {
                var a = s.evs
                if !JSONSerialization.isValidJSONObject(a) { a = a.filter { JSONSerialization.isValidJSONObject($0) } }
                if let d = try? JSONSerialization.data(withJSONObject: a), d.count > 2 {
                    if !chk.isEmpty { chk.append(0x2C) }
                    chk.append(d.subdata(in: 1..<(d.count - 1)))
                }
            } else { trn = true }
            ncn = s.tot
        }
        let meta: [String: Any] = [
            "tool": "Hexiar", "type": "dynamic", "partial": true, "reason": rsn, "version": Cfg.ver,
            "startedAt": Ut.iso(s.beg), "savedAt": Ut.iso(Date()), "elapsedSeconds": s.el,
            "interval": s.iv, "ticks": s.tks, "lite": s.lt, "eventCount": s.tot, "droppedEvents": s.drp,
            "truncated": trn, "sequence": seq
        ]
        var top: [String: Any] = ["meta": meta, "app": s.app, "initialViewHierarchy": s.tree, "network": net(s.beg)]
        if Aut.sh.isOn { top["auto"] = Aut.sh.brf() }
        var hd = ser(top)
        if hd == nil { top["auto"] = nil; hd = ser(top) }
        if hd == nil { top = ["meta": meta]; hd = ser(top) }
        guard var h = hd, h.last == 0x7D else { return }
        h.removeLast()
        let nm = "autosave_\(Ut.stp()).json"
        let dst = dir.appendingPathComponent(nm)
        let tmp = dir.appendingPathComponent(nm + ".tmp")
        let fm = FileManager.default
        try? fm.createDirectory(at: dir, withIntermediateDirectories: true)
        fm.createFile(atPath: tmp.path, contents: nil)
        guard let fh = try? FileHandle(forWritingTo: tmp) else { return }
        do {
            try fh.write(contentsOf: h)
            try fh.write(contentsOf: Data(",\"events\":[".utf8))
            try fh.write(contentsOf: chk)
            try fh.write(contentsOf: Data("]}".utf8))
            try fh.close()
        } catch {
            try? fh.close()
            try? fm.removeItem(at: tmp)
            return
        }
        lk.lock()
        guard act else { lk.unlock(); try? fm.removeItem(at: tmp); return }
        let ok = rename(tmp.path, dst.path) == 0
        if ok {
            if !cur.contains(dst) { cur.append(dst) }
            seq += 1
            lst = Asv.now()
        }
        var old = [URL]()
        while ok, cur.count > 3 { old.append(cur.removeFirst()) }
        lk.unlock()
        if !ok { try? fm.removeItem(at: tmp) }
        for u in old { try? fm.removeItem(at: u) }
    }
    func list() -> [DFil] {
        let keys: [URLResourceKey] = [.fileSizeKey, .contentModificationDateKey]
        let us = (try? FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: keys)) ?? []
        return us.filter { $0.lastPathComponent.hasPrefix("autosave_") && $0.pathExtension == "json" }.compactMap { u in
            let v = try? u.resourceValues(forKeys: Set(keys))
            return DFil(url: u, size: Int64(v?.fileSize ?? 0), date: v?.contentModificationDate ?? .distantPast)
        }.sorted { $0.date > $1.date }
    }
    func rcv() -> [DFil] {
        lk.lock(); let c = cur; lk.unlock()
        return list().filter { !c.contains($0.url) }
    }
    func dlt(_ u: URL) {
        try? FileManager.default.removeItem(at: u)
        lk.lock(); cur.removeAll { $0 == u }; lk.unlock()
    }
}
