import UIKit
final class DpVC: Sub {
    private let tv = UITextView()
    private let spn = UIActivityIndicatorView(style: .large)
    private let ldl = UILabel()
    private let prod: () -> (String, URL?)
    private let aShr: Bool
    private var fUrl: URL?
    private var full = ""
    var hint: String?
    var ins: (() -> Void)?
    init(ttl: String, aShr: Bool = false, prod: @escaping () -> (String, URL?)) {
        self.prod = prod
        self.aShr = aShr
        super.init(nibName: nil, bundle: nil)
        self.title = ttl
    }
    required init?(coder: NSCoder) { fatalError() }
    override func viewDidLoad() {
        super.viewDidLoad()
        let gls = UIView()
        gls.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(gls)
        tv.backgroundColor = .clear
        tv.textColor = Thm.txt
        tv.font = Thm.mono
        tv.isEditable = false
        tv.textContainerInset = UIEdgeInsets(top: 12, left: 8, bottom: 12, right: 8)
        tv.translatesAutoresizingMaskIntoConstraints = false
        tv.alpha = 0
        gls.addSubview(tv)
        spn.color = Thm.txt
        ldl.text = hint ?? "Working..."
        ldl.textColor = Thm.sec
        ldl.font = .systemFont(ofSize: 13)
        let ldg = UIStackView(arrangedSubviews: [spn, ldl])
        ldg.axis = .vertical; ldg.spacing = 10; ldg.alignment = .center
        ldg.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(ldg)
        NSLayoutConstraint.activate([
            gls.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 4),
            gls.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -8),
            gls.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 4),
            gls.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -4),
            tv.topAnchor.constraint(equalTo: gls.topAnchor),
            tv.bottomAnchor.constraint(equalTo: gls.bottomAnchor),
            tv.leadingAnchor.constraint(equalTo: gls.leadingAnchor),
            tv.trailingAnchor.constraint(equalTo: gls.trailingAnchor),
            ldg.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            ldg.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
        navigationItem.rightBarButtonItems = [
            UIBarButtonItem(image: sym("square.and.arrow.up"), style: .plain, target: self, action: #selector(shre)),
            UIBarButtonItem(image: sym("doc.on.doc"), style: .plain, target: self, action: #selector(cpt))
        ]
        if ins != nil {
            let b = UIBarButtonItem(image: sym("slider.horizontal.3"), style: .plain, target: self, action: #selector(isp))
            b.accessibilityLabel = "Inspect and edit"
            navigationItem.rightBarButtonItems?.append(b)
        }
        NotificationCenter.default.addObserver(forName: .vap, object: nil, queue: .main) { [weak self] n in
            if let s = n.object as? String { self?.ldl.text = s }
        }
        spn.startAnimating()
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            let (text, url) = self.prod()
            DispatchQueue.main.async { self.fnsh(text, url) }
        }
    }
    private func fnsh(_ text: String, _ url: URL?) {
        full = text
        fUrl = url
        let lim = 200_000
        tv.text = text.count > lim ? String(text.prefix(lim)) + "\n\n... truncated, export for full dump" : text
        spn.stopAnimating()
        UIView.animate(withDuration: 0.35) { self.tv.alpha = 1; self.ldl.alpha = 0 }
        if let u = url {
            if aShr { Hpt.suc(); FlMg.sh.shre(u) }
        }
    }
    @objc private func isp() { Hpt.tap(); ins?() }
    @objc private func shre() {
        Hpt.tap()
        if let u = fUrl { FlMg.sh.shre(u) }
    }
    @objc private func cpt() {
        UIPasteboard.general.string = full
        Hpt.suc()
    }
}
