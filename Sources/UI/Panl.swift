import UIKit
final class Panl: UIViewController {
    private let stl = UILabel()
    private var dynC: GCrd!
    private var dmpC: GCrd!
    private var netC: GCrd!
    private let rBtn = PBtn()
    private let nBtn = PBtn()
    private let fBtn = PBtn()
    private let lBtn = PBtn()
    private var lvC: GCrd!
    private var lTm: Timer?
    private var flxC: GCrd!
    private var rcvC: GCrd!
    private var uTmr: Timer?
    private var busy = false
    private var sav: String?
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear
        title = "Hexiar"
        let dump = GCrd(icon: "doc.text.magnifyingglass", ttl: "Dump", sub: "Snapshot of all classes and methods")
        dmpC = dump
        dynC = GCrd(icon: "record.circle", ttl: "Record", sub: "Live capture", chev: false)
        netC = GCrd(icon: "network", ttl: "Network", sub: "HTTP/S traffic")
        flxC = GCrd(icon: "scope", ttl: "FLEX", sub: "View inspector", chev: false)
        let ilc = GCrd(icon: "cube.transparent", ttl: "IL2CPP Deep", sub: "Full classes, singletons, RPC, live objects")
        ilc.otp = { [weak self] in self?.runI() }
        let lab = GCrd(icon: "wrench.and.screwdriver", ttl: "IL2CPP Lab", sub: "Trace, watch, walk, analyze")
        lab.otp = { [weak self] in self?.navigationController?.pushViewController(IlLb(), animated: true) }
        lvC = GCrd(icon: "waveform.path.ecg", ttl: "IL2CPP Live", sub: "Tap to set classes", chev: false)
        lvC.acc.addArrangedSubview(lBtn)
        lBtn.addTarget(self, action: #selector(lTap), for: .touchUpInside)
        lvC.otp = { [weak self] in self?.lFlt() }
        let cap = GCrd(icon: "viewfinder", ttl: "Capture", sub: "Everything on screen now")
        let srh = GCrd(icon: "magnifyingglass", ttl: "Search", sub: "Memory scanner")
        let brw = GCrd(icon: "folder.badge.gearshape", ttl: "Browse", sub: "App files")
        let svd = GCrd(icon: "folder", ttl: "Saved", sub: "Exports")
        let stg = GCrd(icon: "slider.horizontal.3", ttl: "Settings", sub: "Config")
        dump.otp = { [weak self] in self?.runS() }
        dynC.otp = { [weak self] in self?.togR() }
        netC.otp = { [weak self] in self?.navigationController?.pushViewController(NtVC(), animated: true) }
        flxC.otp = { [weak self] in self?.navigationController?.pushViewController(FxVC(), animated: true) }
        cap.otp = { [weak self] in self?.navigationController?.pushViewController(CpVw.make(), animated: true) }
        srh.otp = { [weak self] in self?.navigationController?.pushViewController(SrVC(), animated: true) }
        brw.otp = { [weak self] in self?.navigationController?.pushViewController(BrVC(nil), animated: true) }
        svd.otp = { [weak self] in self?.navigationController?.pushViewController(SvVC(), animated: true) }
        stg.otp = { [weak self] in self?.navigationController?.pushViewController(StVC(), animated: true) }
        rBtn.addTarget(self, action: #selector(rTap), for: .touchUpInside)
        nBtn.addTarget(self, action: #selector(nTap), for: .touchUpInside)
        fBtn.addTarget(self, action: #selector(fTap), for: .touchUpInside)
        flxC.acc.addArrangedSubview(fBtn)
        dynC.acc.addArrangedSubview(rBtn)
        netC.acc.addArrangedSubview(nBtn)
        stl.font = .monospacedSystemFont(ofSize: 11, weight: .medium)
        stl.textColor = Thm.sec
        stl.textAlignment = .center
        stl.numberOfLines = 2
        rcvC = GCrd(icon: "arrow.counterclockwise.circle", ttl: "Recovered recordings", sub: "")
        rcvC.isHidden = true
        rcvC.otp = { [weak self] in
            Asv.sh.ack = true
            self?.rcvC.isHidden = true
            self?.navigationController?.pushViewController(SvVC(), animated: true)
        }
        let stk = UIStackView(arrangedSubviews: [rcvC, dump, ilc, lab, lvC, dynC, netC, flxC, cap, srh, brw, svd, stg, stl])
        stk.axis = .vertical; stk.spacing = 0
        stk.setCustomSpacing(10, after: stg)
        stk.translatesAutoresizingMaskIntoConstraints = false
        let scr = Scl()
        scr.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scr)
        scr.addSubview(stk)
        NSLayoutConstraint.activate([
            scr.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 4),
            scr.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            scr.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scr.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            stk.topAnchor.constraint(equalTo: scr.contentLayoutGuide.topAnchor),
            stk.bottomAnchor.constraint(equalTo: scr.contentLayoutGuide.bottomAnchor, constant: -8),
            stk.leadingAnchor.constraint(equalTo: scr.contentLayoutGuide.leadingAnchor),
            stk.trailingAnchor.constraint(equalTo: scr.contentLayoutGuide.trailingAnchor),
            stk.widthAnchor.constraint(equalTo: scr.frameLayoutGuide.widthAnchor)
        ])
        NotificationCenter.default.addObserver(self, selector: #selector(rfs), name: .rcc, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(rfs), name: .ntu, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(rfs), name: .fxc, object: nil)
        navigationItem.rightBarButtonItem = UIBarButtonItem(image: sym("gearshape"), style: .plain, target: self, action: #selector(gst))
        navigationItem.rightBarButtonItem?.accessibilityLabel = "Settings"
        rfs()
    }
    @objc private func gst() { Hpt.tap(); navigationController?.pushViewController(StVC(), animated: true) }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
        rfs()
        rcb()
        Eng.sh.warm { [weak self] in self?.rfe() }
    }
    private func rcb() {
        guard !Asv.sh.ack else { rcvC.isHidden = true; return }
        DispatchQueue.global(qos: .utility).async { [weak self] in
            let l = Asv.sh.rcv()
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.rcvC.isHidden = l.isEmpty
                let sz = l.reduce(Int64(0)) { $0 + $1.size }
                self.rcvC.sLbl.text = "\(l.count) save\(l.count == 1 ? "" : "s"), \(ByteCountFormatter.string(fromByteCount: sz, countStyle: .file))"
            }
        }
    }
    private func rfe() {
        let ks = Eng.sh.inc()
        dmpC.sLbl.text = ks.isEmpty ? "Snapshot of all classes and methods" : "Includes " + Eng.sh.lbl(ks)
    }
    @objc private func rTap() { togR() }
    @objc private func nTap() {
        Cfg.sh.non.toggle()
        Hpt.tap()
        rfs()
    }
    @objc private func fTap() {
        Flex.sh.on.toggle()
        Hpt.tap()
        rfs()
        if Flex.sh.on { OvMg.sh.root?.cls() }
    }
    @objc private func lTap() {
        Hpt.tap()
        if IlLv.sh.on { _ = IlLv.sh.stp(); Hpt.suc() } else { IlLv.sh.sta() }
        rfs()
    }
    private func lFlt() {
        let a = UIAlertController(title: "Classes", message: "Comma separated", preferredStyle: .alert)
        a.addTextField { $0.text = Cfg.sh.snc }
        a.addAction(UIAlertAction(title: "Save", style: .default) { _ in Cfg.sh.snc = a.textFields?.first?.text ?? "" })
        a.addAction(UIAlertAction(title: IlLv.sh.lt ? "Mode: Light" : "Mode: Full", style: .default) { [weak self] _ in
            IlLv.sh.lt.toggle()
            self?.rfs()
        })
        a.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(a, animated: true)
    }
    @objc private func rfs() {
        lBtn.kind = IlLv.sh.on ? .stop : .play
        lTm?.invalidate(); lTm = nil
        if IlLv.sh.on {
            lTm = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
                self?.lvC.sLbl.text = "\(IlLv.sh.chg) changes  \(String(format: "%.1f", IlLv.sh.cps))/s  \(Int(IlLv.sh.dur))s  \(Ut.mem() / 1_048_576) MB"
            }
        } else { lvC.sLbl.text = (IlLv.sh.lt ? "Light  " : "Full  ") + "Classes: " + Cfg.sh.snc }
        fBtn.kind = Flex.sh.on ? .pause : .play
        flxC.sLbl.text = Flex.sh.on ? "Tap any view" : "View inspector"
        let rec = DyRc.sh.isr
        dynC.tLbl.text = busy ? "Building dump" : "Dynamic Dump"
        dynC.ico.tintColor = rec ? Thm.red : Thm.txt
        rBtn.kind = rec ? .stop : .play
        let on = Cfg.sh.non
        nBtn.kind = on ? .pause : .play
        netC.sLbl.text = on ? "Capturing" : "Paused"
        uTmr?.invalidate(); uTmr = nil
        if rec {
            uTmr = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in self?.ust() }
        } else {
            dynC.sLbl.text = busy ? "Exporting..." : (sav.map { "Saved " + $0 } ?? "Every \(Cfg.sh.ivl)s")
        }
        ust()
    }
    private func ust() {
        let net = NLog.sh.ents.count
        if DyRc.sh.isr {
            let r = DyRc.sh
            let e = Int(r.elp)
            var t = String(format: "REC %02d:%02d  %d events  %d req", e / 60, e % 60, r.evc, net)
            if Aut.sh.isOn {
                let k = Aut.sh.cnt()
                t += "\nHP \(k.hp)  Gold \(k.go)  CD \(k.cd)  Ent \(k.en)"
                dynC.sLbl.text = "Tracing \(k.hp + k.go + k.cd) found"
            } else if !Cfg.sh.asv { dynC.sLbl.text = "Tap stop to export" }
            else if let a = Asv.sh.ago { dynC.sLbl.text = "Saved \(Int(a))s ago" }
            else { dynC.sLbl.text = "Auto-save pending" }
            stl.text = t
            stl.textColor = Thm.red
        } else {
            stl.text = "\(net) requests captured"
            stl.textColor = Thm.sec
        }
    }
    func runS() {
        let ks = Eng.sh.peek() != nil ? Eng.sh.inc() : []
        let vc = DpVC(ttl: "Static Dump", aShr: true) {
            let dump = RtIn.sDmp()
            let fmt = Cfg.sh.fmt
            let text = Rndr.rnd(dump, fmt: fmt)
            return (text, FlMg.sh.save(pfx: "static", cont: text, ext: fmt.ext))
        }
        vc.hint = ks.isEmpty ? nil : "Dumping " + Eng.sh.lbl(ks)
        navigationController?.pushViewController(vc, animated: true)
    }
    func runI() {
        let vc = DpVC(ttl: "IL2CPP Deep", aShr: true) {
            let d = IlSn.dmp()
            let text = Rndr.js(d)
            return (text, FlMg.sh.save(pfx: "il2deep", cont: text, ext: "json"))
        }
        vc.hint = "Scanning IL2CPP"
        navigationController?.pushViewController(vc, animated: true)
    }
    func togR() {
        guard !busy else { return }
        if DyRc.sh.isr {
            busy = true
            rfs()
            DyRc.sh.eRec { [weak self] url, prev in
                guard let self = self else { return }
                self.busy = false
                self.sav = url?.lastPathComponent
                self.rfs()
                Hpt.suc()
                let vc = DpVC(ttl: "Recording", aShr: true) { (prev ?? "", url) }
                self.navigationController?.pushViewController(vc, animated: true)
            }
        } else {
            sav = nil
            DyRc.sh.sRec()
            Hpt.tap(.heavy)
        }
    }
}
