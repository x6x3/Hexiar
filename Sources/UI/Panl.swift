import UIKit
final class Panl: UIViewController {
    private let stl = UILabel()
    private var dynC: GCrd!
    private var dmpC: GCrd!
    private var netC: GCrd!
    private let rBtn = PBtn()
    private let nBtn = PBtn()
    private let fBtn = PBtn()
    private var flxC: GCrd!
    private var trcC: GCrd!
    private var rcvC: GCrd!
    private var uTmr: Timer?
    private var busy = false
    private var sav: String?
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear
        title = "Hexiar"
        let dump = GCrd(icon: "doc.text.magnifyingglass", ttl: "Dump", sub: "Classes, methods, offsets, views")
        dmpC = dump
        dynC = GCrd(icon: "record.circle", ttl: "Dynamic Dump", sub: "Record live", chev: false)
        netC = GCrd(icon: "network", ttl: "Network", sub: "HTTP and HTTPS requests")
        flxC = GCrd(icon: "scope", ttl: "FLEX", sub: "Inspect and edit live views", chev: false)
        trcC = GCrd(icon: "waveform.path.ecg", ttl: "Trace", sub: "Hooks, watches, finders, sampler")
        trcC.otp = { [weak self] in self?.navigationController?.pushViewController(TrVC(), animated: true) }
        let brw = GCrd(icon: "folder.badge.gearshape", ttl: "Browse", sub: "Files, sandbox and beyond")
        let svd = GCrd(icon: "folder", ttl: "Saved", sub: "Browse and share files")
        let stg = GCrd(icon: "slider.horizontal.3", ttl: "Settings", sub: "Interval, filters, format")
        dump.otp = { [weak self] in self?.runS() }
        dynC.otp = { [weak self] in self?.togR() }
        netC.otp = { [weak self] in self?.navigationController?.pushViewController(NtVC(), animated: true) }
        flxC.otp = { [weak self] in self?.navigationController?.pushViewController(FxVC(), animated: true) }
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
        let stk = UIStackView(arrangedSubviews: [rcvC, dump, dynC, netC, flxC, trcC, brw, svd, stg, stl])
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
                self.rcvC.sLbl.text = "\(l.count) auto-save\(l.count == 1 ? "" : "s") from last session, \(ByteCountFormatter.string(fromByteCount: sz, countStyle: .file))"
            }
        }
    }
    private func rfe() {
        let ks = Eng.sh.inc()
        dmpC.sLbl.text = ks.isEmpty ? "Classes, methods, offsets, views" : "Includes " + Eng.sh.lbl(ks)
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
    @objc private func rfs() {
        fBtn.kind = Flex.sh.on ? .pause : .play
        flxC.sLbl.text = Flex.sh.on ? "Select mode, tap any view" : "Inspect and edit live views"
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
            dynC.sLbl.text = busy ? "Exporting..." : (sav.map { "Saved " + $0 } ?? "Record live every \(Cfg.sh.ivl)s")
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
                t += "\nHP \(k.hp)  Gold \(k.go)  Cooldown \(k.cd)  Entities \(k.en)"
                dynC.sLbl.text = "Recording · Tracing · \(k.hp + k.go + k.cd) candidates found"
            } else if !Cfg.sh.asv { dynC.sLbl.text = "Recording, tap stop to export" }
            else if let a = Asv.sh.ago { dynC.sLbl.text = "Last auto-save: \(Int(a)) seconds ago" }
            else { dynC.sLbl.text = "Recording, auto-save pending" }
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
