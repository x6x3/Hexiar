import UIKit
final class StVC: Sub, UITextFieldDelegate {
    private let stk = UIStackView()
    private let s = Cfg.sh
    private let ivls: [Double] = [0.05, 0.1, 0.25, 0.5, 1.0]
    private let enc = UIStackView()
    private let egr = UIStackView()
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Settings"
        let scv = UIScrollView()
        scv.alwaysBounceVertical = true
        scv.delaysContentTouches = false
        scv.keyboardDismissMode = .interactive
        scv.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scv)
        stk.axis = .vertical; stk.spacing = 12
        stk.translatesAutoresizingMaskIntoConstraints = false
        scv.addSubview(stk)
        NSLayoutConstraint.activate([
            scv.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scv.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            scv.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scv.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            stk.topAnchor.constraint(equalTo: scv.contentLayoutGuide.topAnchor, constant: 8),
            stk.bottomAnchor.constraint(equalTo: scv.contentLayoutGuide.bottomAnchor, constant: -24),
            stk.leadingAnchor.constraint(equalTo: scv.frameLayoutGuide.leadingAnchor, constant: 16),
            stk.trailingAnchor.constraint(equalTo: scv.frameLayoutGuide.trailingAnchor, constant: -16)
        ])
        stk.addArrangedSubview(enc)
        stk.addArrangedSubview(swr("Full scan", "Play: run every engine inspector, even if not detected", s.full) { [weak self, s] in s.full = $0; self?.rfe() })
        stk.addArrangedSubview(swr("JSC hook", "Play: capture JavaScriptCore calls, needs relaunch", s.jhk) { [s] in s.jhk = $0 })
        stk.addArrangedSubview(swr("Auto-start recording", "Play: begin a dynamic dump at launch", s.aRec) { [s] in s.aRec = $0 })
        stk.addArrangedSubview(swr("Network capture", "Play: capture URLSession traffic", s.non) { [s] in s.non = $0 })
        stk.addArrangedSubview(swr("System classes", "Play: dump Apple frameworks too (large)", s.sysC) { [s] in s.sysC = $0 })
        stk.addArrangedSubview(swr("Method hooks", "Play: hook methods while recording", s.hook) { [s] in s.hook = $0 })
        stk.addArrangedSubview(swr("Deep scan", "Play: scan classes while recording", s.deep) { [s] in s.deep = $0 })
        stk.addArrangedSubview(swr("Proxy mode", "Play: full bodies via URLProtocol, needs relaunch", s.prx) { [s] in s.prx = $0 })
        stk.addArrangedSubview(sgr("Recording interval", "Seconds between samples", ivls.map { "\($0)s" },
                                            ivls.firstIndex(of: s.ivl) ?? 1) { [s, ivls] in s.ivl = ivls[$0] })
        stk.addArrangedSubview(sgr("Output format", "Used for every dump file", ["JSON", "Plain text"], s.fmt == .json ? 0 : 1) { [s] in s.fmt = $0 == 0 ? .json : .text })
        stk.addArrangedSubview(flr())
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        rfe()
    }
    private func ecl() -> Gls {
        let g = Gls(mat: .ult, rad: 14)
        let t = UILabel(); t.text = "Detected engines"; t.font = .systemFont(ofSize: 15, weight: .semibold); t.textColor = Thm.txt
        let st = UILabel(); st.text = "Each inspector runs only when its engine is found."; st.font = .systemFont(ofSize: 12); st.textColor = Thm.sec; st.numberOfLines = 0
        egr.axis = .vertical; egr.spacing = 8
        let col = UIStackView(arrangedSubviews: [t, st, egr])
        col.axis = .vertical; col.spacing = 8
        col.translatesAutoresizingMaskIntoConstraints = false
        g.cv.addSubview(col)
        NSLayoutConstraint.activate([
            col.topAnchor.constraint(equalTo: g.cv.topAnchor, constant: 14),
            col.bottomAnchor.constraint(equalTo: g.cv.bottomAnchor, constant: -14),
            col.leadingAnchor.constraint(equalTo: g.cv.leadingAnchor, constant: 16),
            col.trailingAnchor.constraint(equalTo: g.cv.trailingAnchor, constant: -16)
        ])
        return g
    }
    private func rfe() {
        if enc.arrangedSubviews.isEmpty { enc.addArrangedSubview(ecl()) }
        Eng.sh.warm { [weak self] in self?.bld() }
        bld()
    }
    private func bld() {
        egr.arrangedSubviews.forEach { $0.removeFromSuperview() }
        let ev = Eng.sh.peek() ?? [:]
        let full = s.full
        let rows = Eng.rows
        var i = 0
        while i < rows.count {
            let h = UIStackView()
            h.axis = .horizontal; h.distribution = .fillEqually; h.spacing = 8
            for r in rows[i..<min(i + 2, rows.count)] {
                let on = ev[r.key] != nil
                let iv = UIImageView(image: sym(on ? "checkmark.circle.fill" : (full ? "circle.dashed" : "circle"), 15, .medium))
                iv.tintColor = on ? Thm.grn : (full ? UIColor.systemOrange : Thm.ter)
                iv.setContentHuggingPriority(.required, for: .horizontal)
                let l = UILabel(); l.text = r.lbl; l.font = .systemFont(ofSize: 13, weight: .medium)
                l.textColor = on || full ? Thm.txt : Thm.sec
                let c = UIStackView(arrangedSubviews: [iv, l]); c.axis = .horizontal; c.spacing = 6; c.alignment = .center
                h.addArrangedSubview(c)
            }
            if h.arrangedSubviews.count < 2 { h.addArrangedSubview(UIView()) }
            egr.addArrangedSubview(h)
            i += 2
        }
    }
    private func card(_ ttl: String, _ sub: String, acy: UIView, vert: Bool = false) -> Gls {
        let g = Gls(mat: .ult, rad: 14)
        let t = UILabel(); t.text = ttl; t.font = .systemFont(ofSize: 15, weight: .semibold); t.textColor = Thm.txt
        let st = UILabel(); st.text = sub; st.font = .systemFont(ofSize: 12); st.textColor = Thm.sec; st.numberOfLines = 0
        let txts = UIStackView(arrangedSubviews: [t, st]); txts.axis = .vertical; txts.spacing = 2
        let row = UIStackView(arrangedSubviews: [txts, acy])
        row.axis = vert ? .vertical : .horizontal
        row.spacing = vert ? 10 : 12
        row.alignment = vert ? .fill : .center
        row.translatesAutoresizingMaskIntoConstraints = false
        g.cv.addSubview(row)
        NSLayoutConstraint.activate([
            row.topAnchor.constraint(equalTo: g.cv.topAnchor, constant: 14),
            row.bottomAnchor.constraint(equalTo: g.cv.bottomAnchor, constant: -14),
            row.leadingAnchor.constraint(equalTo: g.cv.leadingAnchor, constant: 16),
            row.trailingAnchor.constraint(equalTo: g.cv.trailingAnchor, constant: -16)
        ])
        return g
    }
    private func swr(_ ttl: String, _ sub: String, _ on: Bool, _ chg: @escaping (Bool) -> Void) -> UIView {
        let b = PBtn()
        var st = on
        b.kind = on ? .pause : .play
        b.addAction(UIAction { _ in st.toggle(); b.kind = st ? .pause : .play; Hpt.tap(); chg(st) }, for: .touchUpInside)
        b.setContentHuggingPriority(.required, for: .horizontal)
        return card(ttl, sub, acy: b)
    }
    private func sgr(_ ttl: String, _ sub: String, _ itms: [String], _ sel: Int, _ chg: @escaping (Int) -> Void) -> UIView {
        let seg = UISegmentedControl(items: itms)
        seg.selectedSegmentIndex = sel
        seg.selectedSegmentTintColor = UIColor(white: 1, alpha: 0.25)
        seg.setTitleTextAttributes([.foregroundColor: UIColor.white], for: .normal)
        seg.setTitleTextAttributes([.foregroundColor: UIColor.white], for: .selected)
        seg.addAction(UIAction { _ in Hpt.tap(.soft); chg(seg.selectedSegmentIndex) }, for: .valueChanged)
        return card(ttl, sub, acy: seg, vert: true)
    }
    private func flr() -> UIView {
        let tf = UITextField()
        tf.text = s.cFil
        tf.attributedPlaceholder = NSAttributedString(string: "e.g. MyApp, AF, UIKit", attributes: [.foregroundColor: Thm.ter])
        tf.textColor = Thm.txt; tf.font = .monospacedSystemFont(ofSize: 13, weight: .regular)
        tf.autocapitalizationType = .none; tf.autocorrectionType = .no
        tf.returnKeyType = .done; tf.clearButtonMode = .whileEditing
        tf.backgroundColor = UIColor(white: 1, alpha: 0.08)
        tf.layer.cornerRadius = 10; tf.layer.cornerCurve = .continuous
        tf.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 1)); tf.leftViewMode = .always
        tf.heightAnchor.constraint(equalToConstant: 38).isActive = true
        tf.delegate = self
        tf.addAction(UIAction { [s] _ in s.cFil = tf.text ?? "" }, for: .editingChanged)
        return card("Class filter", "Comma-separated class-name prefixes or module/image names. Empty = app classes only.", acy: tf, vert: true)
    }
    func textFieldShouldReturn(_ tf: UITextField) -> Bool { tf.resignFirstResponder() }
}
