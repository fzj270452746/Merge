import Foundation

class MnemosyneScoreStore {
    let bestKey = "mnemo.best"
    let lastKey = "mnemo.last"
    let historyKey = "mnemo.history"

    var bestScore: Int {
        get { UserDefaults.standard.integer(forKey: bestKey) }
        set { UserDefaults.standard.set(newValue, forKey: bestKey) }
    }

    var lastScore: Int {
        get { UserDefaults.standard.integer(forKey: lastKey) }
        set { UserDefaults.standard.set(newValue, forKey: lastKey) }
    }

    func register(score: Int) {
        lastScore = score
        if score > bestScore { bestScore = score }
        var arr = history()
        arr.append(score)
        if arr.count > 30 { arr.removeFirst(arr.count - 30) }
        UserDefaults.standard.set(arr, forKey: historyKey)
    }

    func history() -> [Int] {
        return UserDefaults.standard.array(forKey: historyKey) as? [Int] ?? []
    }
}


