import UIKit
final class Panl: UIViewController {
    private let stl = UILabel()
    private var dynC: GCrd!
    private var dmpC: GCrd!
    private var netC: GCrd!
    private let rBtn = PBtn()
    private var flxC: GCrd!
    private var rcvC: GCrd!
    private var uTmr: Timer?
    private var busy = false
    private var sav: String?
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear
        title = "Hexiar"
        let dump = GCrd(icon: "doc.text.fill", ttl: "Dump", sub: "Classes and methods")
        dmpC = dump
        dynC = GCrd(icon: "waveform", ttl: "Dynamic Dump", sub: "Record to a zip")
        netC = GCrd(icon: "network", ttl: "Network", sub: "Requests")
        flxC = GCrd(icon: "square.3.layers.3d", ttl: "FLEX", sub: "Tap anything to dump it")
        let ilc = GCrd(icon: "cube.fill", ttl: "IL2CPP Deep", sub: "Unity classes and objects")
        ilc.otp = { [weak self] in self?.runI() }
        let cap = GCrd(icon: "camera.fill", ttl: "Capture", sub: "Current screen")
        let srh = GCrd(icon: "magnifyingglass", ttl: "Search", sub: "Memory values")
        let brw = GCrd(icon: "folder.fill", ttl: "Browse", sub: "App files")
        let svd = GCrd(icon: "tray.full.fill", ttl: "Saved", sub: "Dumps and recordings")
        dump.otp = { [weak self] in self?.runS() }
        dynC.otp = { [weak self] in self?.togR() }
        netC.otp = { [weak self] in self?.navigationController?.pushViewController(NtVC(), animated: true) }
        flxC.otp = { OvMg.sh.root?.pik() }
        cap.otp = { [weak self] in self?.navigationController?.pushViewController(CpVw.make(), animated: true) }
        srh.otp = { [weak self] in self?.navigationController?.pushViewController(SrHm(), animated: true) }
        brw.otp = { [weak self] in self?.navigationController?.pushViewController(BrVC(nil), animated: true) }
        svd.otp = { [weak self] in self?.navigationController?.pushViewController(SvVC(), animated: true) }
        rBtn.addTarget(self, action: #selector(rTap), for: .touchUpInside)
        dynC.acc.addArrangedSubview(rBtn)
        stl.font = .monospacedSystemFont(ofSize: 11, weight: .medium)
        stl.adjustsFontSizeToFitWidth = true
        stl.textColor = Thm.sec
        stl.textAlignment = .center
        stl.numberOfLines = 3
        stl.isHidden = true
        rcvC = GCrd(icon: "clock.arrow.circlepath", ttl: "Recovered recordings", sub: "")
        rcvC.isHidden = true
        rcvC.otp = { [weak self] in
            Asv.sh.ack = true
            self?.rcvC.isHidden = true
            self?.navigationController?.pushViewController(SvVC(), animated: true)
        }
        let stk = UIStackView(arrangedSubviews: [stl, rcvC, dump, ilc, dynC, netC, flxC, cap, srh, brw, svd])
        stk.axis = .vertical; stk.spacing = 0
        stk.setCustomSpacing(6, after: stl)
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
        navigationItem.rightBarButtonItem = UIBarButtonItem(image: sym("gearshape.fill"), style: .plain, target: self, action: #selector(gst))
        navigationItem.rightBarButtonItem?.accessibilityLabel = "Settings"
        rfs()
    }
    @objc private func gst() { Hpt.tap(); navigationController?.pushViewController(StVC(), animated: true) }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
        rfs()
        rcb()
        Eng.sh.warm {}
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
    @objc private func rTap() { togR() }
    @objc private func rfs() {
        let rec = DyRc.sh.isr
        dynC.tLbl.text = busy ? "Building dump" : "Dynamic Dump"
        dynC.ico.tintColor = rec ? Thm.red : Thm.txt
        rBtn.kind = rec ? .halt : .play
        uTmr?.invalidate(); uTmr = nil
        if rec {
            uTmr = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in self?.ust() }
        } else {
            dynC.sLbl.text = busy ? "Exporting..." : (sav.map { "Saved " + $0 } ?? "Record to a zip")
        }
        ust()
    }
    private func ust() {
        let net = NLog.sh.ents.count
        netC.sLbl.text = (Cfg.sh.non ? "Capturing" : "Paused") + (net > 0 ? ", \(net) request\(net == 1 ? "" : "s")" : "")
        stl.isHidden = !DyRc.sh.isr
        if DyRc.sh.isr {
            let r = DyRc.sh
            let e = Int(r.elp)
            let n = Aut.sh.isOn ? Aut.sh.nums() : (hk: Hk.cnt, wt: 0)
            let t = String(format: "REC %02d:%02d\n%d events  %d requests\n%d hooks  %d watches", e / 60, e % 60, r.evc, net, n.hk, n.wt)
            if Aut.sh.isOn { dynC.sLbl.text = DyAl.sh.act ? DyAl.sh.st : "Recording" }
            else if !Cfg.sh.asv { dynC.sLbl.text = "Pause to save" }
            else if let a = Asv.sh.ago { dynC.sLbl.text = "Saved \(Int(a))s ago" }
            else { dynC.sLbl.text = "Auto-save pending" }
            stl.text = t
            stl.textColor = Thm.red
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
