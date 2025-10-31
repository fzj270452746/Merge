import UIKit

class AuricHowToViewController: UIViewController {
    let backgroundView = UIImageView(image: UIImage(named: "mergeImage"))
    let overlayView = UIView()
    let textView = UITextView()

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = "How to Play"
        view.backgroundColor = .black

        backgroundView.contentMode = .scaleAspectFill
        overlayView.backgroundColor = UIColor.black.withAlphaComponent(0.5)

        textView.backgroundColor = UIColor.clear
        textView.textColor = .white
        textView.font = UIFont.systemFont(ofSize: 16)
        textView.isEditable = false
        textView.text = """
Mahjong Split and Merge

Goal: Remember your bottom-row tiles. After 5 seconds they will mix with the top row. Pick only your tiles.

Modes:
1) Mode I • In Order: Select your tiles in the original order.
2) Mode II • Any Order: Select your tiles in any order.

Scoring:
• Correct pick +10, Wrong pick -5. Your best and last scores are saved locally.

Tips:
• Focus on shapes and colors.
• On iPad, more tiles can appear in a wider grid.
"""

        [backgroundView, overlayView, textView].forEach { v in
            v.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(v)
        }

        NSLayoutConstraint.activate([
            backgroundView.topAnchor.constraint(equalTo: view.topAnchor),
            backgroundView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            backgroundView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            backgroundView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            overlayView.topAnchor.constraint(equalTo: view.topAnchor),
            overlayView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            overlayView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            overlayView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            textView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            textView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -12),
            textView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            textView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16)
        ])
    }
}


