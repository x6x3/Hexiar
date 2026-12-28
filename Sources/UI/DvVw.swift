import UIKit
final class DvVC: Sub {
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Developer"
        let l: [(String, String, String, String)] = [
            ("chevron.left.forwardslash.chevron.right", "GitHub", "x6x3", "https://github.com/x6x3"),
            ("paperplane.fill", "Telegram", "@xhexf", "https://t.me/xhexf"),
            ("globe", "Website", "x6x3.github.io", "https://x6x3.github.io")
        ]
        let s = UIStackView(arrangedSubviews: l.map { r in
            let c = GCrd(icon: r.0, ttl: r.1, sub: r.2)
            c.otp = { if let u = URL(string: r.3) { UIApplication.shared.open(u) } }
            return c
        })
        s.axis = .vertical
        s.backgroundColor = UIColor(white: 1, alpha: 0.07)
        s.layer.cornerRadius = 18
        s.layer.cornerCurve = .continuous
        s.clipsToBounds = true
        s.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(s)
        NSLayoutConstraint.activate([
            s.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            s.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 14),
            s.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -14)
        ])
    }
}
