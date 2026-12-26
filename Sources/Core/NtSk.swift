import Foundation
import Darwin
private typealias MSH = @convention(c) (UnsafeMutableRawPointer, UnsafeMutableRawPointer, UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Void
private typealias GAI = @convention(c) (UnsafePointer<CChar>?, UnsafePointer<CChar>?, UnsafePointer<addrinfo>?, UnsafeMutablePointer<UnsafeMutablePointer<addrinfo>?>?) -> Int32
private typealias CON = @convention(c) (Int32, UnsafePointer<sockaddr>?, socklen_t) -> Int32
private var rGai: UnsafeMutableRawPointer?
private var rCon: UnsafeMutableRawPointer?
private let kBsy = "HxSkBusy"
private let hGai: GAI = { h, s, hi, r in
    let f = unsafeBitCast(rGai, to: GAI.self)
    let t0 = DispatchTime.now().uptimeNanoseconds
    let rc = f(h, s, hi, r)
    let td = Thread.current.threadDictionary
    if td[kBsy] == nil, let h = h {
        td[kBsy] = true
        let ms = Double(DispatchTime.now().uptimeNanoseconds - t0) / 1_000_000
        NtSk.dns(String(cString: h), rc, r?.pointee, ms)
        td.removeObject(forKey: kBsy)
    }
    return rc
}
private let hCon: CON = { fd, sa, ln in
    let f = unsafeBitCast(rCon, to: CON.self)
    let td = Thread.current.threadDictionary
    guard td[kBsy] == nil, let sa = sa, sa.pointee.sa_family == sa_family_t(AF_INET) || sa.pointee.sa_family == sa_family_t(AF_INET6) else {
        return f(fd, sa, ln)
    }
    td[kBsy] = true
    let t0 = DispatchTime.now().uptimeNanoseconds
    var ty: Int32 = 0
    var tl = socklen_t(MemoryLayout<Int32>.size)
    getsockopt(fd, SOL_SOCKET, SO_TYPE, &ty, &tl)
    let id = NtSk.beg(sa, ty)
    td.removeObject(forKey: kBsy)
    let rc = f(fd, sa, ln)
    let er = errno
    if id != 0 {
        td[kBsy] = true
        NtSk.end(id, rc, er, Double(DispatchTime.now().uptimeNanoseconds - t0) / 1_000_000)
        td.removeObject(forKey: kBsy)
    }
    errno = er
    return rc
}
enum NtSk {
    private static let lk = NSLock()
    private static var seen = [String: Date]()
    private static var sk = 0
    static func ip(_ sa: UnsafePointer<sockaddr>) -> (String, Int)? {
        var buf = [CChar](repeating: 0, count: Int(INET6_ADDRSTRLEN) + 1)
        if sa.pointee.sa_family == sa_family_t(AF_INET) {
            return sa.withMemoryRebound(to: sockaddr_in.self, capacity: 1) { p in
                var a = p.pointee.sin_addr
                guard inet_ntop(AF_INET, &a, &buf, socklen_t(buf.count)) != nil else { return nil }
                return (String(cString: buf), Int(UInt16(bigEndian: p.pointee.sin_port)))
            }
        }
        return sa.withMemoryRebound(to: sockaddr_in6.self, capacity: 1) { p in
            var a = p.pointee.sin6_addr
            guard inet_ntop(AF_INET6, &a, &buf, socklen_t(buf.count)) != nil else { return nil }
            return (String(cString: buf), Int(UInt16(bigEndian: p.pointee.sin6_port)))
        }
    }
    static func dns(_ h: String, _ rc: Int32, _ r: UnsafeMutablePointer<addrinfo>?, _ ms: Double) {
        var ips = [String]()
        var p = r
        while let x = p, ips.count < 8 {
            if let sa = x.pointee.ai_addr, let (a, _) = ip(sa), !ips.contains(a) { ips.append(a) }
            p = x.pointee.ai_next
        }
        for a in ips { NtU.dns(h, a, ms) }
        if ips.isEmpty { NtU.dns(h, nil, ms, ok: rc == 0) }
        NtIn.sh.cnt("gai")
    }
    static func beg(_ sa: UnsafePointer<sockaddr>, _ ty: Int32) -> Int {
        guard NtIn.sh.on, let (a, p) = ip(sa), p > 0, a != "127.0.0.1", a != "::1", !a.hasPrefix("fe80") else { return 0 }
        let pr = ty == SOCK_DGRAM ? "udp" : (ty == SOCK_STREAM ? "tcp" : "sock")
        let k = "\(pr)\(a):\(p)"
        let now = Date()
        lk.lock()
        if let t = seen[k], now.timeIntervalSince(t) < 3 { lk.unlock(); return 0 }
        if seen.count > 600 { seen.removeAll() }
        seen[k] = now
        lk.unlock()
        let h = NtU.hst(a) ?? a
        lk.lock()
        sk += 1
        let sy = sk <= 40
        lk.unlock()
        let st = sy ? Thread.callStackSymbols.dropFirst(2).prefix(8).map { $0 } : []
        NtIn.sh.cnt("connect")
        return NLog.sh.add(url: "\(pr)://\(h):\(p)", mtd: pr == "udp" ? "UDP" : "CONNECT", hdr: ["ip": a, "port": "\(p)", "hostname": h],
                           body: nil, kind: "socket", cll: st)
    }
    static func end(_ id: Int, _ rc: Int32, _ er: Int32, _ ms: Double) {
        let pend = rc != 0 && (er == EINPROGRESS || er == EAGAIN)
        NLog.sh.upd(id) { e in
            e.fin = true
            e.dur = ms / 1000
            e.tm["connectMs"] = ms
            e.tm["nonBlocking"] = pend
            if rc != 0 && !pend {
                e.error = String(cString: strerror(er))
                e.ecod = Int(er)
                e.ecat = NtU.ecat(NSError(domain: NSPOSIXErrorDomain, code: Int(er)))
            }
        }
    }
    static func ini() {
        guard Cfg.sh.skt, !Gate.ig, Gate.rdy, Eng.sh.once("sock") else { return }
        guard let m = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "MSHookFunction") else {
            NtIn.sh.log("socket capture off, MSHookFunction missing")
            return
        }
        let msh = unsafeBitCast(m, to: MSH.self)
        if let g = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "getaddrinfo") {
            msh(g, unsafeBitCast(hGai, to: UnsafeMutableRawPointer.self), &rGai)
        }
        if let c = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "connect") {
            msh(c, unsafeBitCast(hCon, to: UnsafeMutableRawPointer.self), &rCon)
        }
        NtIn.sh.log("socket capture on gai=\(rGai != nil) connect=\(rCon != nil)")
    }
    static func pkt() -> [[String: Any]] {
        var o = [[String: Any]]()
        for i in 0..<Int(trk_cnt()) {
            var fd: Int32 = 0, pt: UInt32 = 0, ns: UInt32 = 0
            var ip = [CChar](repeating: 0, count: 48)
            var v = [UInt64](repeating: 0, count: 6)
            guard trk_get(Int32(i), &fd, &ip, &pt, &v, &ns) != 0 else { continue }
            var sm = [[String: Any]]()
            for j in 0..<16 {
                var t: UInt64 = 0
                var ln: UInt32 = 0, dr: UInt32 = 0, n: UInt32 = 0
                var b = [UInt8](repeating: 0, count: 40)
                if trk_smp(Int32(i), UInt32(j), &t, &ln, &dr, &b, &n) != 0 {
                    sm.append(["t": TrIn.sh.tm(t), "dir": dr == 0 ? "send" : "recv", "length": ln, "hex": b.prefix(Int(n)).map { String(format: "%02x", $0) }.joined()])
                }
            }
            o.append(["fd": fd, "peer": "\(String(cString: ip)):\(pt)", "sentPackets": v[0], "sentBytes": v[1], "recvPackets": v[2], "recvBytes": v[3],
                      "firstSeen": TrIn.sh.tm(v[4]), "lastSeen": TrIn.sh.tm(v[5]), "totalSamples": ns, "samples": sm])
        }
        return o
    }
}
