import UIKit
final class SetVC: Sub, UITextFieldDelegate {
    private let stk = UIStackView()
    private let s = Cfg.sh
    private let ivls: [Double] = [0.05, 0.1, 0.25, 0.5, 1.0]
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
    private func card(_ title: String, _ subtitle: String, acy: UIView, vertical: Bool = false) -> Gls {
        let g = Gls(mat: .ult, rad: 14)
        let t = UILabel(); t.text = title; t.font = .systemFont(ofSize: 15, weight: .semibold); t.textColor = Thm.txt
        let st = UILabel(); st.text = subtitle; st.font = .systemFont(ofSize: 12); st.textColor = Thm.sec; st.numberOfLines = 0
        let txts = UIStackView(arrangedSubviews: [t, st]); txts.axis = .vertical; txts.spacing = 2
        let row = UIStackView(arrangedSubviews: [txts, acy])
        row.axis = vertical ? .vertical : .horizontal
        row.spacing = vertical ? 10 : 12
        row.alignment = vertical ? .fill : .center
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
    private func swr(_ title: String, _ sub: String, _ on: Bool, _ chg: @escaping (Bool) -> Void) -> UIView {
        let b = PBtn()
        var st = on
        b.kind = on ? .pause : .play
        b.addAction(UIAction { _ in st.toggle(); b.kind = st ? .pause : .play; Hpt.tap(); chg(st) }, for: .touchUpInside)
        b.setContentHuggingPriority(.required, for: .horizontal)
        return card(title, sub, acy: b)
    }
    private func sgr(_ title: String, _ sub: String, _ items: [String], _ selected: Int, _ chg: @escaping (Int) -> Void) -> UIView {
        let seg = UISegmentedControl(items: items)
        seg.selectedSegmentIndex = selected
        seg.selectedSegmentTintColor = UIColor(white: 1, alpha: 0.25)
        seg.setTitleTextAttributes([.foregroundColor: UIColor.white], for: .normal)
        seg.setTitleTextAttributes([.foregroundColor: UIColor.white], for: .selected)
        seg.addAction(UIAction { _ in Hpt.tap(.soft); chg(seg.selectedSegmentIndex) }, for: .valueChanged)
        return card(title, sub, acy: seg, vertical: true)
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
        return card("Class filter", "Comma-separated class-name prefixes or module/image names. Empty = app classes only.", acy: tf, vertical: true)
    }
    func textFieldShouldReturn(_ tf: UITextField) -> Bool { tf.resignFirstResponder() }
}
