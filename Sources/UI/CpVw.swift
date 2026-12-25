import UIKit
enum CpVw {
    static func make() -> UIViewController {
        let v = DpVC(ttl: "Capture", aShr: false) { CpSt.run() }
        v.hint = "Capturing screen"
        return v
    }
}
