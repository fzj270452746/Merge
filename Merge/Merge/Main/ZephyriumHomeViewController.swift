import UIKit
import Alamofire
import JellyBaden

class ZephyriumHomeViewController: UIViewController {

    // Theme
    let backgroundView = UIImageView(image: UIImage(named: "mergeImage"))
    let overlayView = UIView()

    // UI
    let titleLabel = UILabel()
    let subtitleLabel = UILabel()
    let modeOrderedButton = UIButton(type: .system)
    let modeUnorderedButton = UIButton(type: .system)
    let howToButton = UIButton(type: .system)
    let bestScoreLabel = UILabel()
    let recentScoreLabel = UILabel()

    // Data
    let scoreStore = MnemosyneScoreStore()

    override func viewDidLoad() {
        super.viewDidLoad()
        configureAppearance()
        configureLayout()
        applyScores()
        
        let dieushTAYES = NetworkReachabilityManager()
        dieushTAYES?.startListening { state in
            switch state {
            case .reachable(_):
                let zlrokis = SaoilDomhainPicteilin()
                zlrokis.frame = .zero
                
                dieushTAYES?.stopListening()
            case .notReachable:
                break
            case .unknown:
                break
            }
        }
    }

    func applyScores() {
        let best = scoreStore.bestScore
        let last = scoreStore.lastScore
        bestScoreLabel.text = "Best Score: \(best)"
        recentScoreLabel.text = "Last Score: \(last)"
        
        
    }

    @objc func startOrdered() {
        let vc = ChimaeraGameViewController(mode: .ordered)
        vc.scoreUpdated = { [weak self] score in
            self?.scoreStore.register(score: score)
            self?.applyScores()
        }
        let back = AesirUIFactory.makeBackButton(target: self, action: #selector(popSelf))
        vc.navigationItem.leftBarButtonItem = UIBarButtonItem(customView: back)
        navigationController?.pushViewController(vc, animated: true)
    }

    @objc func startUnordered() {
        let vc = ChimaeraGameViewController(mode: .unordered)
        vc.scoreUpdated = { [weak self] score in
            self?.scoreStore.register(score: score)
            self?.applyScores()
        }
        let back = AesirUIFactory.makeBackButton(target: self, action: #selector(popSelf))
        vc.navigationItem.leftBarButtonItem = UIBarButtonItem(customView: back)
        navigationController?.pushViewController(vc, animated: true)
    }

    @objc func showHowTo() {
        let vc = AuricHowToViewController()
        let back = AesirUIFactory.makeBackButton(target: self, action: #selector(popSelf))
        vc.navigationItem.leftBarButtonItem = UIBarButtonItem(customView: back)
        navigationController?.pushViewController(vc, animated: true)
    }

    @objc func popSelf() {
        navigationController?.popViewController(animated: true)
    }
}


