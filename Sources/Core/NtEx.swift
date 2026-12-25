import Foundation
import ObjectiveC
enum Pb {
    static func vi(_ d: [UInt8], _ i: inout Int) -> UInt64? {
        var r: UInt64 = 0, s: UInt64 = 0
        while i < d.count, s < 64 {
            let b = d[i]; i += 1
            r |= UInt64(b & 0x7f) << s
            if b & 0x80 == 0 { return r }
            s += 7
        }
        return nil
    }
    static func dec(_ d: [UInt8], _ dp: Int = 0) -> [[String: Any]]? {
        var i = 0, out = [[String: Any]]()
        while i < d.count {
            guard let k = vi(d, &i) else { return nil }
            let f = Int(k >> 3), w = Int(k & 7)
            if f == 0 || f > 536_870_911 || out.count > 500 { return nil }
            var e: [String: Any] = ["f": f]
            switch w {
            case 0:
                guard let v = vi(d, &i) else { return nil }
                e["t"] = "varint"; e["v"] = v
                let z = Int64(bitPattern: (v >> 1) ^ (0 &- (v & 1)))
                if v > 1 { e["zigzag"] = z }
            case 1:
                guard i + 8 <= d.count else { return nil }
                var v: UInt64 = 0
                for j in 0..<8 { v |= UInt64(d[i + j]) << UInt64(8 * j) }
                i += 8
                e["t"] = "fixed64"; e["v"] = v; e["double"] = Double(bitPattern: v).isFinite ? Double(bitPattern: v) : 0
            case 2:
                guard let l = vi(d, &i), l <= UInt64(d.count - i) else { return nil }
                let b = Array(d[i..<(i + Int(l))]); i += Int(l)
                e["t"] = "bytes"; e["len"] = b.count
                if let n = b.isEmpty || dp > 5 ? nil : dec(b, dp + 1), !n.isEmpty { e["msg"] = n }
                else if let s = String(bytes: b, encoding: .utf8), !s.contains(where: { $0.isASCII && ($0.asciiValue ?? 32) < 9 }) { e["str"] = String(s.prefix(512)) }
                else { e["hex"] = b.prefix(64).map { String(format: "%02x", $0) }.joined() }
            case 5:
                guard i + 4 <= d.count else { return nil }
                var v: UInt32 = 0
                for j in 0..<4 { v |= UInt32(d[i + j]) << UInt32(8 * j) }
                i += 4
                e["t"] = "fixed32"; e["v"] = v; e["float"] = Float(bitPattern: v).isFinite ? Float(bitPattern: v) : 0
            default: return nil
            }
            out.append(e)
        }
        return out
    }
    static func raw(_ s: String?) -> (Data, Bool)? {
        guard let s = s, !s.isEmpty else { return nil }
        if s.hasPrefix("<binary "), let nl = s.firstIndex(of: "\n") {
            guard let d = Data(base64Encoded: String(s[s.index(after: nl)...]), options: .ignoreUnknownCharacters) else { return nil }
            return (d, true)
        }
        if s.contains("...[truncated") { return nil }
        return s.data(using: .utf8).map { ($0, false) }
    }
    static func body(_ s: String?, grpc: Bool) -> Any? {
        guard let (d, _) = raw(s) else { return nil }
        var b = [UInt8](d)
        if grpc {
            var fr = [[String: Any]](), i = 0
            while i + 5 <= b.count {
                let comp = b[i]
                let l = Int(b[i + 1]) << 24 | Int(b[i + 2]) << 16 | Int(b[i + 3]) << 8 | Int(b[i + 4])
                i += 5
                guard l >= 0, i + l <= b.count else { fr.append(["truncated": true]); break }
                var f: [String: Any] = ["compressed": comp != 0, "len": l]
                if comp == 0, let m = dec(Array(b[i..<(i + l)])) { f["fields"] = m } else if comp == 0 { f["hex"] = b[i..<(i + min(l, 64))].map { String(format: "%02x", $0) }.joined() }
                fr.append(f)
                i += l
            }
            return fr
        }
        if b.isEmpty { return nil }
        if let m = dec(b) { return m }
        b = Array(b.prefix(64))
        return ["undecodable": true, "hex": b.map { String(format: "%02x", $0) }.joined()]
    }
}
enum NtEx {
    static func hv(_ h: [String: String], _ k: String) -> String? { h.first { $0.key.lowercased() == k }?.value }
    static func grpc(_ e: NEnt) -> [String: Any]? {
        let rc = (hv(e.rqH, "content-type") ?? "").lowercased(), sc = (hv(e.rsH, "content-type") ?? "").lowercased()
        let g = rc.contains("application/grpc") || sc.contains("application/grpc") || hv(e.rsH, "grpc-status") != nil
        let p = ["application/x-protobuf", "application/protobuf", "application/x-google-protobuf", "application/vnd.google.protobuf"]
        let pb = p.contains { rc.contains($0) || sc.contains($0) }
        guard g || pb else { return nil }
        var o: [String: Any] = ["kind": g ? "grpc" : "protobuf"]
        if g {
            let pts = e.path.split(separator: "/").map(String.init)
            if pts.count >= 2 { o["service"] = pts[pts.count - 2]; o["method"] = pts[pts.count - 1] }
            for k in ["grpc-status", "grpc-message", "grpc-encoding", "grpc-accept-encoding", "grpc-timeout"] {
                if let v = hv(e.rsH, k) ?? hv(e.rqH, k) { o[k] = v }
            }
            if let m = hv(e.rqH, "te") { o["te"] = m }
            if let ua = hv(e.rqH, "user-agent") { o["userAgent"] = ua }
        }
        if let r = Pb.body(e.rqB, grpc: g) { o["request"] = r }
        if let r = Pb.body(e.rsB, grpc: g) { o["response"] = r }
        return o
    }
    static func cns(_ l: [NEnt]) -> [String: Any] {
        var hst = [String: [String: Any]]()
        var skt = [String: [String: Any]]()
        for e in l where e.kind == "http" && !e.tm.isEmpty {
            var h = hst[e.host] ?? ["requests": 0, "reused": 0, "fresh": 0, "protocols": [String](), "keepAlive": [String](), "closeHdr": 0]
            h["requests"] = (h["requests"] as! Int) + 1
            if (e.tm["reused"] as? Bool) == true { h["reused"] = (h["reused"] as! Int) + 1 } else { h["fresh"] = (h["fresh"] as! Int) + 1 }
            if let p = e.tm["protocol"] as? String, !(h["protocols"] as! [String]).contains(p) { h["protocols"] = (h["protocols"] as! [String]) + [p] }
            let c = hv(e.rsH, "connection")?.lowercased()
            if c == "close" { h["closeHdr"] = (h["closeHdr"] as! Int) + 1 }
            var ka = h["keepAlive"] as! [String]
            if let k = hv(e.rsH, "keep-alive"), !ka.contains(k) { ka.append(k) }
            if c == "keep-alive", !ka.contains("Connection: keep-alive") { ka.append("Connection: keep-alive") }
            h["keepAlive"] = ka
            hst[e.host] = h
            if let id = e.tm["connId"] as? String {
                var s = skt[id] ?? ["host": e.host, "requests": 0, "firstId": e.id, "protocol": e.tm["protocol"] ?? ""]
                s["requests"] = (s["requests"] as! Int) + 1
                s["lastId"] = e.id
                skt[id] = s
            }
        }
        return ["byHost": hst, "sockets": skt.map { k, v in var d = v; d["conn"] = k; return d }.sorted { ($0["firstId"] as? Int ?? 0) < ($1["firstId"] as? Int ?? 0) }]
    }
    static func wsId(_ t: AnyObject, _ create: Bool) -> Int? {
        if let n = objc_getAssociatedObject(t, kAsc) as? NSNumber { return n.intValue }
        guard create, NtIn.sh.on else { return nil }
        var url = ""
        if let u = hkvc(t, "url") as? URL { url = u.absoluteString } else if let u = hkvc(t, "url") as? NSString { url = u as String }
        let id = NLog.sh.add(url: url, mtd: "WS", hdr: [:], body: nil, kind: "ws", cll: [])
        objc_setAssociatedObject(t, kAsc, NSNumber(value: id), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return id
    }
    static func ev(_ t: AnyObject, _ d: [String: Any]) {
        guard let id = wsId(t, true) else { return }
        var d = d
        d["t"] = Ut.iso(Date())
        NLog.sh.upd(id) { e in
            e.ws.append(d)
            if e.ws.count > 2000 { e.ws.removeFirst() }
        }
        if DyRc.sh.isr { DyRc.sh.rec("websocket", d) }
    }
    static func ini() {
        if let wc: AnyClass = NSClassFromString("NSURLSessionWebSocketTask") {
            typealias C = @convention(c) (AnyObject, Selector, Int, AnyObject?) -> Void
            typealias B = @convention(block) (AnyObject, Int, AnyObject?) -> Void
            let s = NSSelectorFromString("cancelWithCloseCode:reason:")
            Swzl.hk(wc, s) { o in
                let f = unsafeBitCast(o, to: C.self)
                let b: B = { me, c, r in
                    var d: [String: Any] = ["dir": "send", "type": "close", "opcode": 8, "code": c]
                    if let r = r as? Data { d["reason"] = String(data: r, encoding: .utf8) ?? "" }
                    ev(me, d)
                    f(me, s, c, r)
                }
                return b
            }
            typealias CP = @convention(c) (AnyObject, Selector, AnyObject) -> Void
            typealias BP = @convention(block) (AnyObject, AnyObject) -> Void
            let p = NSSelectorFromString("sendPingWithPongReceiveHandler:")
            Swzl.hk(wc, p) { o in
                let f = unsafeBitCast(o, to: CP.self)
                let b: BP = { me, h in
                    ev(me, ["dir": "send", "type": "ping", "opcode": 9])
                    let t0 = Date()
                    let w: @convention(block) (AnyObject?) -> Void = { er in
                        var d: [String: Any] = ["dir": "recv", "type": "pong", "opcode": 10, "rttMs": Int(Date().timeIntervalSince(t0) * 1000)]
                        if let x = er as? NSError { d["error"] = x.localizedDescription }
                        ev(me, d)
                        unsafeBitCast(h, to: (@convention(block) (AnyObject?) -> Void).self)(er)
                    }
                    f(me, p, unsafeBitCast(w, to: AnyObject.self))
                }
                return b
            }
        }
        for cn in ["RCTSRWebSocket", "SRWebSocket", "SRWebSocketRN"] {
            guard let c: AnyClass = NSClassFromString(cn) else { continue }
            typealias C1 = @convention(c) (AnyObject, Selector, AnyObject) -> Void
            typealias B1 = @convention(block) (AnyObject, AnyObject) -> Void
            for n in ["send:", "_handleMessage:"] {
                let s = NSSelectorFromString(n)
                let dir = n == "send:" ? "send" : "recv"
                Swzl.hk(c, s) { o in
                    let f = unsafeBitCast(o, to: C1.self)
                    let b: B1 = { me, m in
                        ev(me, frm(dir, m))
                        f(me, s, m)
                    }
                    return b
                }
            }
            typealias C2 = @convention(c) (AnyObject, Selector, AnyObject, UnsafeMutableRawPointer?) -> ObjCBool
            typealias B2 = @convention(block) (AnyObject, AnyObject, UnsafeMutableRawPointer?) -> ObjCBool
            for n in ["sendString:error:", "sendData:error:"] {
                let s = NSSelectorFromString(n)
                Swzl.hk(c, s) { o in
                    let f = unsafeBitCast(o, to: C2.self)
                    let b: B2 = { me, m, e in
                        ev(me, frm("send", m))
                        return f(me, s, m, e)
                    }
                    return b
                }
            }
            typealias C3 = @convention(c) (AnyObject, Selector, Int, AnyObject?) -> Void
            typealias B3 = @convention(block) (AnyObject, Int, AnyObject?) -> Void
            let cs = NSSelectorFromString("closeWithCode:reason:")
            Swzl.hk(c, cs) { o in
                let f = unsafeBitCast(o, to: C3.self)
                let b: B3 = { me, code, r in
                    ev(me, ["dir": "send", "type": "close", "opcode": 8, "code": code, "reason": (r as? String) ?? ""])
                    f(me, cs, code, r)
                }
                return b
            }
        }
    }
    static func frm(_ dir: String, _ m: AnyObject) -> [String: Any] {
        var d: [String: Any] = ["dir": dir]
        if let s = m as? NSString { d["type"] = "text"; d["opcode"] = 1; d["size"] = s.length; d["data"] = String((s as String).prefix(65536)) }
        else if let x = m as? NSData {
            let dt = x as Data
            d["type"] = "binary"; d["opcode"] = 2; d["size"] = dt.count
            d["data"] = Ut.bstr(dt, lim: 65536) ?? ""
            d["hex"] = dt.prefix(64).map { String(format: "%02x", $0) }.joined()
            if let pb = Pb.dec([UInt8](dt.prefix(65536))), !pb.isEmpty { d["protobuf"] = pb }
        }
        return d
    }
}
