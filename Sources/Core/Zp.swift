import Foundation
import Compression
enum Zp {
    private static let tbl: [UInt32] = (0..<256).map { i -> UInt32 in
        var c = UInt32(i)
        for _ in 0..<8 { c = c & 1 != 0 ? 0xEDB88320 ^ (c >> 1) : c >> 1 }
        return c
    }
    private static func crc(_ c: UInt32, _ p: UnsafeRawBufferPointer) -> UInt32 {
        var x = ~c
        for b in p { x = tbl[Int((x ^ UInt32(b)) & 0xff)] ^ (x >> 8) }
        return ~x
    }
    private static func le(_ v: UInt64, _ n: Int) -> Data {
        var d = Data()
        for i in 0..<n { d.append(UInt8((v >> UInt64(8 * i)) & 0xff)) }
        return d
    }
    private static func dos(_ d: Date) -> (UInt16, UInt16) {
        let c = Calendar(identifier: .gregorian).dateComponents([.year, .month, .day, .hour, .minute, .second], from: d)
        let y = max((c.year ?? 1980) - 1980, 0)
        let t = UInt16(((c.hour ?? 0) << 11) | ((c.minute ?? 0) << 5) | ((c.second ?? 0) / 2))
        let a = UInt16((y << 9) | ((c.month ?? 1) << 5) | (c.day ?? 1))
        return (t, a)
    }
    private struct Ent {
        var nm: Data
        var off: UInt64
        var crc: UInt32
        var cs: UInt64
        var us: UInt64
        var md: UInt16
    }
    private typealias Cf = @convention(c) (UInt, UnsafePointer<UInt8>?, UInt32) -> UInt
    private static let cfn: Cf? = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "crc32").map { unsafeBitCast($0, to: Cf.self) }
    private static func crx(_ c: UInt32, _ p: UnsafeRawBufferPointer) -> UInt32 {
        guard let f = cfn, let b = p.bindMemory(to: UInt8.self).baseAddress, p.count > 0 else { return crc(c, p) }
        return UInt32(truncatingIfNeeded: f(UInt(c), b, UInt32(p.count)))
    }
    private static func one(_ src: URL, _ tmp: URL, _ sto: Bool, _ adv: (Int) -> Void) -> Ent? {
        let fm = FileManager.default
        guard let rh = try? FileHandle(forReadingFrom: src), fm.createFile(atPath: tmp.path, contents: nil), let wh = try? FileHandle(forWritingTo: tmp) else { return nil }
        defer { try? rh.close(); try? wh.close() }
        var e = Ent(nm: Data(), off: 0, crc: 0, cs: 0, us: 0, md: sto ? 0 : 8)
        let cap = 1 << 20
        let ob = UnsafeMutablePointer<UInt8>.allocate(capacity: cap)
        defer { ob.deallocate() }
        let sp = UnsafeMutablePointer<compression_stream>.allocate(capacity: 1)
        defer { sp.deallocate() }
        sp.initialize(to: compression_stream(dst_ptr: ob, dst_size: 0, src_ptr: UnsafePointer(ob), src_size: 0, state: nil))
        if !sto { guard compression_stream_init(sp, COMPRESSION_STREAM_ENCODE, COMPRESSION_ZLIB) == COMPRESSION_STATUS_OK else { return nil } }
        defer { if !sto { compression_stream_destroy(sp) } }
        do {
            var fin = false
            while !fin {
                try autoreleasepool {
                    let ch = try rh.read(upToCount: 1 << 20) ?? Data()
                    fin = ch.isEmpty
                    adv(ch.count)
                    ch.withUnsafeBytes { e.crc = crx(e.crc, $0) }
                    e.us += UInt64(ch.count)
                    if sto { if !fin { try wh.write(contentsOf: ch); e.cs += UInt64(ch.count) }; return }
                    try ch.withUnsafeBytes { (raw: UnsafeRawBufferPointer) in
                        sp.pointee.src_ptr = raw.bindMemory(to: UInt8.self).baseAddress ?? UnsafePointer(ob)
                        sp.pointee.src_size = raw.count
                        var done = false
                        repeat {
                            sp.pointee.dst_ptr = ob
                            sp.pointee.dst_size = cap
                            let r = compression_stream_process(sp, fin ? Int32(COMPRESSION_STREAM_FINALIZE.rawValue) : 0)
                            let w = cap - sp.pointee.dst_size
                            if w > 0 { try wh.write(contentsOf: Data(bytesNoCopy: ob, count: w, deallocator: .none)); e.cs += UInt64(w) }
                            if r == COMPRESSION_STATUS_ERROR { throw CocoaError(.fileWriteUnknown) }
                            if r == COMPRESSION_STATUS_END { done = true }
                        } while !done && (fin || sp.pointee.src_size > 0 || sp.pointee.dst_size == 0)
                    }
                }
            }
        } catch { return nil }
        return e
    }
    static func mk(_ src: [(String, URL)], to dst: URL, _ prg: ((Double) -> Void)? = nil) -> Bool {
        let fm = FileManager.default
        try? fm.removeItem(at: dst)
        let wd = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("hxz_\(UUID().uuidString)", isDirectory: true)
        guard !src.isEmpty, (try? fm.createDirectory(at: wd, withIntermediateDirectories: true)) != nil else { return false }
        defer { try? fm.removeItem(at: wd) }
        let szs = src.map { (try? $0.1.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0 }
        let tot = Double(max(1, szs.reduce(0, +)))
        let lk = NSLock()
        var dn = 0.0
        var rs = [Ent?](repeating: nil, count: src.count)
        let oq = OperationQueue()
        oq.maxConcurrentOperationCount = max(2, min(4, ProcessInfo.processInfo.activeProcessorCount - 1))
        oq.qualityOfService = .userInitiated
        for i in src.indices.sorted(by: { szs[$0] > szs[$1] }) {
            oq.addOperation {
                let e = one(src[i].1, wd.appendingPathComponent("\(i)"), src[i].1.pathExtension == "zip") { n in
                    lk.lock(); dn += Double(n); let f = dn / tot; lk.unlock()
                    prg?(min(1, f) * 0.95)
                }
                lk.lock(); rs[i] = e; lk.unlock()
            }
        }
        oq.waitUntilAllOperationsAreFinished()
        let lim = UInt64(UInt32.max)
        guard rs.compactMap({ $0 }).allSatisfy({ $0.us < lim && $0.cs < lim }), rs.reduce(UInt64(0), { $0 + ($1?.cs ?? 0) }) < lim - 10_000_000,
              fm.createFile(atPath: dst.path, contents: nil), let fh = try? FileHandle(forWritingTo: dst) else { return false }
        var es = [Ent]()
        var pos: UInt64 = 0
        let (dt, dd) = dos(Date())
        func wr(_ d: Data) throws { try fh.write(contentsOf: d); pos += UInt64(d.count) }
        do {
            for (i, f) in src.enumerated() {
                guard var e = rs[i] else { continue }
                e.nm = Data(f.0.utf8); e.off = pos
                var h = Data()
                h += le(0x04034b50, 4); h += le(20, 2); h += le(0x0800, 2); h += le(UInt64(e.md), 2)
                h += le(UInt64(dt), 2); h += le(UInt64(dd), 2)
                h += le(UInt64(e.crc), 4); h += le(e.cs, 4); h += le(e.us, 4)
                h += le(UInt64(e.nm.count), 2); h += le(0, 2); h += e.nm
                try wr(h)
                let t = wd.appendingPathComponent("\(i)")
                let rh = try FileHandle(forReadingFrom: t)
                var fin = false
                while !fin {
                    try autoreleasepool {
                        let d = try rh.read(upToCount: 4 << 20) ?? Data()
                        fin = d.isEmpty
                        if !fin { try wr(d) }
                    }
                }
                try? rh.close()
                try? fm.removeItem(at: t)
                es.append(e)
            }
            let cd = pos
            for e in es {
                var h = Data()
                h += le(0x02014b50, 4); h += le(20, 2); h += le(20, 2); h += le(0x0800, 2); h += le(UInt64(e.md), 2)
                h += le(UInt64(dt), 2); h += le(UInt64(dd), 2)
                h += le(UInt64(e.crc), 4); h += le(e.cs, 4); h += le(e.us, 4)
                h += le(UInt64(e.nm.count), 2); h += le(0, 2); h += le(0, 2); h += le(0, 2); h += le(0, 2)
                h += le(0, 4); h += le(e.off, 4); h += e.nm
                try wr(h)
            }
            let sz = pos - cd
            var t = Data()
            t += le(0x06054b50, 4); t += le(0, 2); t += le(0, 2)
            t += le(UInt64(es.count), 2); t += le(UInt64(es.count), 2)
            t += le(sz, 4); t += le(cd, 4); t += le(0, 2)
            try wr(t)
            try fh.close()
        } catch {
            try? fh.close()
            try? fm.removeItem(at: dst)
            return false
        }
        prg?(1)
        return es.count == src.count || !es.isEmpty
    }
    static func ls(_ u: URL) -> [(String, UInt64)] {
        guard let d = try? Data(contentsOf: u, options: .mappedIfSafe), d.count > 22 else { return [] }
        func r(_ o: Int, _ n: Int) -> Int {
            var v = 0
            for i in 0..<n { v |= Int(d[d.startIndex + o + i]) << (8 * i) }
            return v
        }
        var e = d.count - 22
        let lo = max(0, d.count - 70000)
        while e >= lo, r(e, 4) != 0x06054b50 { e -= 1 }
        guard e >= lo else { return [] }
        let n = r(e + 10, 2)
        var p = r(e + 16, 4)
        var o = [(String, UInt64)]()
        for _ in 0..<n {
            guard p + 46 <= d.count, r(p, 4) == 0x02014b50 else { break }
            let nl = r(p + 28, 2), xl = r(p + 30, 2), cl = r(p + 32, 2)
            guard p + 46 + nl <= d.count else { break }
            let nm = String(decoding: d[(d.startIndex + p + 46)..<(d.startIndex + p + 46 + nl)], as: UTF8.self)
            o.append((nm, UInt64(r(p + 24, 4))))
            p += 46 + nl + xl + cl
        }
        return o
    }
}
