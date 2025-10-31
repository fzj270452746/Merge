import UIKit

enum ChimaeraMode {
    case ordered
    case unordered
}

class ChimaeraGameViewController: UIViewController {

    // Public
    let mode: ChimaeraMode
    var scoreUpdated: ((Int) -> Void)?

    // Theme
    let backgroundView = UIImageView(image: UIImage(named: "mergeImage"))
    let overlayView = UIView()

    // UI
    let topRow = UIStackView()
    let bottomRow = UIStackView()
    let gridContainer = UIView()
    let timerLabel = UILabel()
    let timerBadge = UIView()
    let scoreLabel = UILabel()

    // Data
    var userRow: [MergePictures] = []
    var otherRow: [MergePictures] = []
    var mixed: [MergePictures] = []
    var nextIndex = 0
    var score = 0
    var isMixing = false
    var placeholderViews: [UIView] = []
    var bottomIndexMap: [String: Int] = [:]
    var consumedKeys: Set<String> = []

    // Timer
    var countdown: Int = 5
    var timer: Timer?

    init(mode: ChimaeraMode) {
        self.mode = mode
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        configureAppearance()
        configureLayout()
        seedData()
        layoutRows()
        beginCountdown()
    }

    func configureAppearance() {
        navigationItem.title = mode == .ordered ? "Mode I • In Order" : "Mode II • Any Order"
        let titleAttributes = [NSAttributedString.Key.font: UIFont.systemFont(ofSize: 12)]
        navigationController?.navigationBar.titleTextAttributes = titleAttributes
        view.backgroundColor = .black
        backgroundView.contentMode = .scaleAspectFill
        overlayView.backgroundColor = UIColor.black.withAlphaComponent(0.35)

        topRow.axis = .horizontal
        topRow.alignment = .center
        topRow.distribution = .fillEqually
        topRow.spacing = 8
        bottomRow.axis = .horizontal
        bottomRow.alignment = .center
        bottomRow.distribution = .fillEqually
        bottomRow.spacing = 8

        timerBadge.backgroundColor = UIColor.black.withAlphaComponent(0.6)
        timerBadge.layer.cornerRadius = 12
        timerBadge.layer.shadowColor = UIColor.black.cgColor
        timerBadge.layer.shadowOpacity = 0.4
        timerBadge.layer.shadowRadius = 10
        timerBadge.layer.shadowOffset = CGSize(width: 0, height: 6)

        timerLabel.textColor = .white
        timerLabel.font = UIFont.monospacedDigitSystemFont(ofSize: 24, weight: .bold)
        timerLabel.textAlignment = .center
        scoreLabel.textColor = .white
        scoreLabel.font = UIFont.monospacedDigitSystemFont(ofSize: 16, weight: .medium)
        scoreLabel.textAlignment = .center
    }

    func configureLayout() {
        [backgroundView, overlayView, topRow, bottomRow, gridContainer, timerBadge, scoreLabel].forEach { v in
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

            topRow.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            topRow.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            topRow.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            topRow.heightAnchor.constraint(equalToConstant: 110),

            bottomRow.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -12),
            bottomRow.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 12),
            bottomRow.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -12),
            bottomRow.heightAnchor.constraint(equalToConstant: 90),

            timerBadge.topAnchor.constraint(equalTo: topRow.bottomAnchor, constant: 8),
            timerBadge.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            scoreLabel.bottomAnchor.constraint(equalTo: bottomRow.topAnchor, constant: -8),
            scoreLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            gridContainer.topAnchor.constraint(equalTo: timerBadge.bottomAnchor, constant: 8),
            gridContainer.bottomAnchor.constraint(equalTo: scoreLabel.topAnchor, constant: -8),
            gridContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 12),
            gridContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -12),
        ])

        // put label inside badge
        timerLabel.translatesAutoresizingMaskIntoConstraints = false
        timerBadge.addSubview(timerLabel)
        NSLayoutConstraint.activate([
            timerLabel.topAnchor.constraint(equalTo: timerBadge.topAnchor, constant: 6),
            timerLabel.bottomAnchor.constraint(equalTo: timerBadge.bottomAnchor, constant: -6),
            timerLabel.leadingAnchor.constraint(equalTo: timerBadge.leadingAnchor, constant: 12),
            timerLabel.trailingAnchor.constraint(equalTo: timerBadge.trailingAnchor, constant: -12),
        ])
    }

    func seedData() {
        let a = [mergeA1, mergeA2, mergeA3, mergeA4, mergeA5, mergeA6, mergeA7, mergeA8, mergeA9]
        let b = [mergeB1, mergeB2, mergeB3, mergeB4, mergeB5, mergeB6, mergeB7, mergeB8, mergeB9]
        let c = [mergeC1, mergeC2, mergeC3, mergeC4, mergeC5, mergeC6, mergeC7, mergeC8, mergeC9]
        let all = [a, b, c].randomElement() ?? a
        userRow = all.shuffled().prefix(5).map { $0 }
        otherRow = all.filter { pic in !userRow.contains(where: { $0.mergeTitle == pic.mergeTitle }) }.shuffled().prefix(5).map { $0 }
        nextIndex = 0
        score = 0
        consumedKeys.removeAll()
        bottomIndexMap = [:]
        for (idx, p) in userRow.enumerated() { bottomIndexMap[tileKey(p)] = idx }
        updateScore()
    }

    func layoutRows() {
        topRow.arrangedSubviews.forEach { $0.removeFromSuperview() }
        bottomRow.arrangedSubviews.forEach { $0.removeFromSuperview() }
        for pic in otherRow { topRow.addArrangedSubview(makeCard(image: pic.mergePicture)) }
        for pic in userRow { bottomRow.addArrangedSubview(makeCard(image: pic.mergePicture)) }
    }

    func beginCountdown() {
        countdown = 5
        timerLabel.text = "Mixing in: \(countdown)s"
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true, block: { [weak self] t in
            guard let self = self else { return }
            self.countdown -= 1
            if self.countdown <= 0 {
                t.invalidate()
                self.mixAndShowGrid()
            } else {
                self.timerLabel.text = "Mixing in: \(self.countdown)s"
                self.animateTimerTick()
            }
        })
        animateTimerTick()
    }

    func mixAndShowGrid() {
        isMixing = true
        timerLabel.text = "Find your tiles"
        mixed = (userRow + otherRow).shuffled()
        invokeAmalgamAnimation { [weak self] in
            guard let self = self else { return }
            self.craftPlaceholders()
            self.layoutGrid()
            self.revealGridGracefully()
        }
    }

    func layoutGrid() {
        gridContainer.subviews.forEach { $0.removeFromSuperview() }
        let cols: Int = traitCollection.horizontalSizeClass == .regular ? 6 : 4
        let rows = Int(ceil(Double(mixed.count) / Double(cols)))
        let spacing: CGFloat = 8
        let totalSpacingX = spacing * CGFloat(cols - 1)
        let totalSpacingY = spacing * CGFloat(rows - 1)
        
        // mahjong tile ratio: width narrower, height taller (approx 3:4 ratio)
        let availableWidth = gridContainer.bounds.width - totalSpacingX
        let availableHeight = gridContainer.bounds.height - totalSpacingY
        let cardWidthByCol = availableWidth / CGFloat(cols)
        let cardHeightByRow = availableHeight / CGFloat(rows)
        
        // prefer height-based sizing with 3:4 ratio
        let cardHeight = min(cardHeightByRow, cardWidthByCol * 1.33)
        let cardWidth = cardHeight * 0.75
        
        let actualCardWidth = cardWidth * 0.9
        let actualCardHeight = cardHeight * 0.9

        for (index, pic) in mixed.enumerated() {
            let r = index / cols
            let c = index % cols
            // center horizontally per row
            let itemsInRow: Int = (r < rows - 1) ? cols : (mixed.count - (rows - 1) * cols)
            let rowWidth = CGFloat(itemsInRow) * actualCardWidth + CGFloat(max(0, itemsInRow - 1)) * spacing
            let startX = (gridContainer.bounds.width - rowWidth) / 2.0
            let x = startX + CGFloat(c) * (actualCardWidth + spacing)
            let y = CGFloat(r) * (actualCardHeight + spacing)
            let frame = CGRect(x: x, y: y, width: actualCardWidth, height: actualCardHeight)
            let v = makeSelectableCard(image: pic.mergePicture)
            v.frame = frame
            v.tag = index
            gridContainer.addSubview(v)
        }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if isMixing { layoutGrid() }
    }

    func makeCard(image: UIImage) -> UIView {
        let container = UIView()
        container.backgroundColor = .clear
        
        let iv = UIImageView(image: image)
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(iv)
        
        NSLayoutConstraint.activate([
            iv.topAnchor.constraint(equalTo: container.topAnchor),
            iv.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            iv.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            iv.trailingAnchor.constraint(equalTo: container.trailingAnchor)
        ])
        
        container.layer.cornerRadius = 6
        container.clipsToBounds = true
        container.layer.borderWidth = 1
        container.layer.borderColor = UIColor.white.withAlphaComponent(0.9).cgColor
        
        return container
    }

    func makeSelectableCard(image: UIImage) -> UIControl {
        let c = UIControl()
        c.backgroundColor = UIColor.white.withAlphaComponent(0.08)
        c.layer.cornerRadius = 10
        c.layer.borderWidth = 0
        c.layer.borderColor = UIColor.clear.cgColor
        
        // inner container with border and rounded corners
        let innerContainer = UIView()
        innerContainer.backgroundColor = .clear
        innerContainer.layer.cornerRadius = 6
        innerContainer.clipsToBounds = true
        innerContainer.layer.borderWidth = 1
        innerContainer.layer.borderColor = UIColor.white.withAlphaComponent(0.9).cgColor
        innerContainer.translatesAutoresizingMaskIntoConstraints = false
        innerContainer.isUserInteractionEnabled = false
        
        let iv = UIImageView(image: image)
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.translatesAutoresizingMaskIntoConstraints = false
        innerContainer.addSubview(iv)
        
        NSLayoutConstraint.activate([
            iv.topAnchor.constraint(equalTo: innerContainer.topAnchor),
            iv.bottomAnchor.constraint(equalTo: innerContainer.bottomAnchor),
            iv.leadingAnchor.constraint(equalTo: innerContainer.leadingAnchor),
            iv.trailingAnchor.constraint(equalTo: innerContainer.trailingAnchor)
        ])
        
        c.addSubview(innerContainer)
        NSLayoutConstraint.activate([
            innerContainer.topAnchor.constraint(equalTo: c.topAnchor, constant: 6),
            innerContainer.bottomAnchor.constraint(equalTo: c.bottomAnchor, constant: -6),
            innerContainer.leadingAnchor.constraint(equalTo: c.leadingAnchor, constant: 6),
            innerContainer.trailingAnchor.constraint(equalTo: c.trailingAnchor, constant: -6),
        ])
        c.addTarget(self, action: #selector(cardTapped(_:)), for: .touchUpInside)
        return c
    }

    @objc func cardTapped(_ sender: UIControl) {
        guard isMixing else { return }
        let index = sender.tag
        guard index >= 0 && index < mixed.count else { return }
        let picked = mixed[index]
        let isMine = userRow.contains(where: { $0.mergeTitle == picked.mergeTitle && $0.mergeType == picked.mergeType })

        // determine if correct first
        var correct = false
        switch mode {
        case .unordered:
            correct = isMine
        case .ordered:
            let expected = userRow[nextIndex]
            correct = isMine && expected.mergeTitle == picked.mergeTitle && expected.mergeType == picked.mergeType
        }

        // if correct, no visual hint - just animate away immediately
        if correct {
            handlePick(isMine: isMine, sender: sender, correct: correct)
            if mode == .ordered { nextIndex = (nextIndex + 1) % userRow.count }
        } else {
            // if wrong, show yellow hint briefly then red feedback
            sender.layer.borderWidth = 2
            sender.layer.borderColor = UIColor.systemYellow.withAlphaComponent(0.9).cgColor
            sender.backgroundColor = UIColor.systemYellow.withAlphaComponent(0.12)
            handlePick(isMine: isMine, sender: sender, correct: correct)
        }
    }

    func handlePick(isMine: Bool, sender: UIControl, correct: Bool) {
        if correct {
            score += 10
            sender.layer.borderColor = UIColor.systemGreen.cgColor
            sender.backgroundColor = UIColor.systemGreen.withAlphaComponent(0.12)
            sender.isUserInteractionEnabled = false
            // animate into bottom placeholder
            if let idx = indexForPicked(sender: sender) {
                translocateCard(sender: sender, toPlaceholderAt: idx)
                let key = tileKey(mixed[sender.tag])
                consumedKeys.insert(key)
            }
        } else {
            score = max(0, score - 5)
            sender.layer.borderColor = UIColor.systemRed.cgColor
            sender.backgroundColor = UIColor.systemRed.withAlphaComponent(0.12)
            pulse(view: sender, color: UIColor.systemRed)
            // revert hint after short delay
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                sender.layer.borderWidth = 0
                sender.layer.borderColor = UIColor.clear.cgColor
                sender.backgroundColor = UIColor.white.withAlphaComponent(0.08)
            }
        }
        updateScore()
        checkEnd()
    }

    func pulse(view: UIView, color: UIColor) {
        let layer = CALayer()
        layer.frame = view.bounds
        layer.cornerRadius = view.layer.cornerRadius
        layer.backgroundColor = color.withAlphaComponent(0.35).cgColor
        view.layer.addSublayer(layer)
        UIView.animate(withDuration: 0.25, animations: {
            layer.opacity = 0
        }, completion: { _ in
            layer.removeFromSuperlayer()
        })
    }

    func updateScore() {
        scoreLabel.text = "Score: \(score)"
    }

    func checkEnd() {
        let totalMine = userRow.count
        let filled = consumedKeys.count
        if filled >= totalMine {
            isMixing = false
            scoreUpdated?(score)
            showEndBanner()
        }
    }

    func showEndBanner() {
        let banner = UILabel()
        banner.text = "Well done! Score: \(score)"
        banner.textColor = .white
        banner.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        banner.backgroundColor = UIColor.black.withAlphaComponent(0.55)
        banner.textAlignment = .center
        banner.layer.cornerRadius = 14
        banner.clipsToBounds = true
        banner.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(banner)
        NSLayoutConstraint.activate([
            banner.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            banner.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            banner.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.72),
            banner.heightAnchor.constraint(equalToConstant: 64)
        ])
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            UIView.animate(withDuration: 0.25, animations: {
                banner.alpha = 0
            }, completion: { _ in
                banner.removeFromSuperview()
                self.startNewRound()
            })
        }
    }
    
    func startNewRound() {
        // reset game state
        isMixing = false
        nextIndex = 0
        gridContainer.subviews.forEach { $0.removeFromSuperview() }
        gridContainer.alpha = 0
        
        // reset rows
        topRow.isHidden = false
        topRow.alpha = 1
        bottomRow.isHidden = false
        bottomRow.alpha = 1
        
        // reseed data and layout
        seedData()
        layoutRows()
        
        // restart countdown
        beginCountdown()
    }
}

// MARK: - Amalgam helpers
extension ChimaeraGameViewController {
    func tileKey(_ pic: MergePictures) -> String { return "\(pic.mergeType)-\(pic.mergeTitle)" }

    func craftPlaceholders() {
        bottomRow.arrangedSubviews.forEach { v in bottomRow.removeArrangedSubview(v); v.removeFromSuperview() }
        placeholderViews.removeAll()
        for _ in 0..<userRow.count {
            let slot = UIView()
            slot.layer.cornerRadius = 10
            slot.layer.borderWidth = 1
            slot.layer.borderColor = UIColor.white.withAlphaComponent(0.3).cgColor
            slot.backgroundColor = UIColor.white.withAlphaComponent(0.06)
            slot.heightAnchor.constraint(equalToConstant: 90).isActive = true
            placeholderViews.append(slot)
            bottomRow.addArrangedSubview(slot)
        }
    }

    func invokeAmalgamAnimation(completion: @escaping () -> Void) {
        view.layoutIfNeeded()
        let midY = gridContainer.frame.midY
        let topDy = min(60, max(20, midY - topRow.frame.maxY))
        let botDy = -min(60, max(20, bottomRow.frame.minY - midY))
        UIView.animate(withDuration: 0.35, delay: 0, options: [.curveEaseIn]) {
            self.topRow.transform = CGAffineTransform(translationX: 0, y: topDy)
            self.bottomRow.transform = CGAffineTransform(translationX: 0, y: botDy)
            self.topRow.alpha = 0.7
            self.bottomRow.alpha = 0.7
        } completion: { _ in
            UIView.animate(withDuration: 0.28, delay: 0, options: [.curveEaseOut]) {
                self.topRow.alpha = 0
                self.bottomRow.alpha = 0
            } completion: { _ in
                self.topRow.isHidden = true
                self.bottomRow.isHidden = false // will show placeholders now
                self.topRow.transform = .identity
                self.bottomRow.transform = .identity
                self.craftPlaceholders()
                self.showPlaceholders()
                completion()
            }
        }
    }

    func revealGridGracefully() {
        gridContainer.alpha = 0
        gridContainer.transform = CGAffineTransform(scaleX: 0.96, y: 0.96)
        UIView.animate(withDuration: 0.3, delay: 0, options: [.curveEaseOut]) {
            self.gridContainer.alpha = 1
            self.gridContainer.transform = .identity
        }
    }

    func indexForPicked(sender: UIControl) -> Int? {
        let picked = mixed[sender.tag]
        let key = tileKey(picked)
        return bottomIndexMap[key]
    }

    func translocateCard(sender: UIControl, toPlaceholderAt index: Int) {
        guard index >= 0 && index < placeholderViews.count else { return }
        let placeholder = placeholderViews[index]
        view.layoutIfNeeded()
        let startFrameInView = sender.superview?.convert(sender.frame, to: view) ?? sender.frame
        let snapshot = sender.snapshotView(afterScreenUpdates: false) ?? UIView(frame: startFrameInView)
        snapshot.frame = startFrameInView
        snapshot.layer.cornerRadius = sender.layer.cornerRadius
        view.addSubview(snapshot)
        
        // immediately hide the original card in grid
        sender.alpha = 0
        sender.isHidden = true
        
        let endFrameInView = placeholder.superview?.convert(placeholder.frame, to: view) ?? placeholder.frame
        UIView.animate(withDuration: 0.45, delay: 0, usingSpringWithDamping: 0.8, initialSpringVelocity: 0.3, options: [.curveEaseInOut], animations: {
            snapshot.frame = endFrameInView
        }, completion: { _ in
            snapshot.removeFromSuperview()
            sender.removeFromSuperview()
            self.populatePlaceholder(placeholder: placeholder, with: self.mixed[sender.tag].mergePicture)
        })
    }

    func populatePlaceholder(placeholder: UIView, with image: UIImage) {
        placeholder.subviews.forEach { $0.removeFromSuperview() }
        
        // inner container with border and rounded corners
        let innerContainer = UIView()
        innerContainer.backgroundColor = .clear
        innerContainer.layer.cornerRadius = 6
        innerContainer.clipsToBounds = true
        innerContainer.layer.borderWidth = 1
        innerContainer.layer.borderColor = UIColor.white.withAlphaComponent(0.9).cgColor
        innerContainer.translatesAutoresizingMaskIntoConstraints = false
        
        let iv = UIImageView(image: image)
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.translatesAutoresizingMaskIntoConstraints = false
        innerContainer.addSubview(iv)
        
        NSLayoutConstraint.activate([
            iv.topAnchor.constraint(equalTo: innerContainer.topAnchor),
            iv.bottomAnchor.constraint(equalTo: innerContainer.bottomAnchor),
            iv.leadingAnchor.constraint(equalTo: innerContainer.leadingAnchor),
            iv.trailingAnchor.constraint(equalTo: innerContainer.trailingAnchor)
        ])
        
        placeholder.addSubview(innerContainer)
        NSLayoutConstraint.activate([
            innerContainer.topAnchor.constraint(equalTo: placeholder.topAnchor, constant: 6),
            innerContainer.bottomAnchor.constraint(equalTo: placeholder.bottomAnchor, constant: -6),
            innerContainer.leadingAnchor.constraint(equalTo: placeholder.leadingAnchor, constant: 6),
            innerContainer.trailingAnchor.constraint(equalTo: placeholder.trailingAnchor, constant: -6),
        ])
        
        placeholder.layer.borderColor = UIColor.systemGreen.withAlphaComponent(0.6).cgColor
        placeholder.backgroundColor = UIColor.systemGreen.withAlphaComponent(0.12)
    }

    func showPlaceholders() {
        bottomRow.alpha = 0
        bottomRow.isHidden = false
        UIView.animate(withDuration: 0.25) {
            self.bottomRow.alpha = 1
        }
    }

    func animateTimerTick() {
        UIView.animate(withDuration: 0.12, delay: 0, options: [.allowUserInteraction]) {
            self.timerBadge.transform = CGAffineTransform(scaleX: 1.08, y: 1.08)
        } completion: { _ in
            UIView.animate(withDuration: 0.22, delay: 0, options: [.allowUserInteraction, .curveEaseOut]) {
                self.timerBadge.transform = .identity
            }
        }
    }

}


