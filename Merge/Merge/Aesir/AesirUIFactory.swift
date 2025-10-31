import UIKit

class AesirUIFactory {
    static func decoratePrimary(_ button: UIButton, title: String) {
        button.setTitle(title, for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 17, weight: .semibold)
        button.backgroundColor = UIColor(red: 0.14, green: 0.55, blue: 0.49, alpha: 0.95)
        button.layer.cornerRadius = 14
        button.layer.shadowColor = UIColor.black.cgColor
        button.layer.shadowOpacity = 0.35
        button.layer.shadowRadius = 8
        button.layer.shadowOffset = CGSize(width: 0, height: 6)
        button.contentEdgeInsets = UIEdgeInsets(top: 12, left: 16, bottom: 12, right: 16)
        button.addTarget(self, action: #selector(tactileDown(_:)), for: [.touchDown, .touchDragEnter])
        button.addTarget(self, action: #selector(tactileUp(_:)), for: [.touchCancel, .touchDragExit, .touchUpInside, .touchUpOutside])
    }

    static func decorateGhost(_ button: UIButton, title: String) {
        button.setTitle(title, for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 15, weight: .medium)
        button.backgroundColor = UIColor.white.withAlphaComponent(0.12)
        button.layer.cornerRadius = 12
        button.layer.borderWidth = 1
        button.layer.borderColor = UIColor.white.withAlphaComponent(0.35).cgColor
        button.contentEdgeInsets = UIEdgeInsets(top: 8, left: 14, bottom: 8, right: 14)
        button.addTarget(self, action: #selector(tactileDown(_:)), for: [.touchDown, .touchDragEnter])
        button.addTarget(self, action: #selector(tactileUp(_:)), for: [.touchCancel, .touchDragExit, .touchUpInside, .touchUpOutside])
    }

    static func makeBackButton(target: Any?, action: Selector) -> UIButton {
        let b = UIButton(type: .system)
        let icon = UIImage(systemName: "chevron.left")?.withRenderingMode(.alwaysTemplate)
        b.setImage(icon, for: .normal)
        b.tintColor = .white
        b.backgroundColor = UIColor.black.withAlphaComponent(0.35)
        b.frame = CGRect(x: 0, y: 0, width: 36, height: 36)
        b.layer.cornerRadius = 18
        b.layer.borderWidth = 1
        b.layer.borderColor = UIColor.white.withAlphaComponent(0.25).cgColor
        b.addTarget(target, action: action, for: .touchUpInside)
        return b
    }

    @objc static func tactileDown(_ sender: UIView) {
        UIView.animate(withDuration: 0.12, delay: 0, options: [.allowUserInteraction]) {
            sender.transform = CGAffineTransform(scaleX: 0.97, y: 0.97)
            sender.alpha = 0.92
        }
    }

    @objc static func tactileUp(_ sender: UIView) {
        UIView.animate(withDuration: 0.25, delay: 0, usingSpringWithDamping: 0.64, initialSpringVelocity: 0.2, options: [.allowUserInteraction], animations: {
            sender.transform = .identity
            sender.alpha = 1.0
        })
    }
}


