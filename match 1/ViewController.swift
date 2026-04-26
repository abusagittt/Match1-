//
//  ViewController.swift
//  match 1
//
//  Created by arkhat on 26.04.2026.
//

import UIKit


class ViewController: UIViewController {
    
    // MARK: - Properties
    
    var images = [String](repeating: "", count: 16)
    
    var state = [Int](repeating: 0, count: 16)
    
    var winState = [[Int]]()
    
    var isActive = false
    
    // Количество ходов
    var moves = 0
    
    // Таймер игры
    var secondsElapsed = 0
    var gameTimer: Timer?
    
    // Количество найденных пар
    var matchedPairs = 0
    
    // MARK: - IBOutlets (добавьте в Storyboard)
    // Метка таймера — например: "Время: 00:23"
    @IBOutlet weak var timerLabel: UILabel!
    // Метка ходов — например: "Ходов: 5"
    @IBOutlet weak var movesLabel: UILabel!
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        startNewGame()
    }
    
    // MARK: - Game Setup
    
    func startNewGame() {
        // Сбрасываем состояние
        state = [Int](repeating: 0, count: 16)
        moves = 0
        matchedPairs = 0
        isActive = false
        
        // Перемешиваем картинки
        images = ["1","2","3","4","5","6","7","8","1","2","3","4","5","6","7","8"].shuffled()
        
        // Строим winState на основе реальных позиций после перемешивания
        winState = []
        var used = [Int]()
        for i in 0...15 {
            if used.contains(i) { continue }
            for j in (i+1)...15 {
                if images[i] == images[j] && !used.contains(j) {
                    winState.append([i, j])
                    used.append(i)
                    used.append(j)
                    break
                }
            }
        }
        
        // Обновляем все кнопки
        for i in 1...16 {
            if let button = view.viewWithTag(i) as? UIButton {
                button.setBackgroundImage(nil, for: .normal)
                button.backgroundColor = UIColor.systemTeal
                button.isEnabled = true
            }
        }
        
        // Обновляем метки
        updateMovesLabel()
        
        // Перезапускаем таймер
        stopTimer()
        secondsElapsed = 0
        updateTimerLabel()
        startTimer()
    }
    
    // MARK: - Timer
    
    func startTimer() {
        gameTimer = Timer.scheduledTimer(timeInterval: 1.0,
                                         target: self,
                                         selector: #selector(timerTick),
                                         userInfo: nil,
                                         repeats: true)
    }
    
    func stopTimer() {
        gameTimer?.invalidate()
        gameTimer = nil
    }
    
    @objc func timerTick() {
        secondsElapsed += 1
        updateTimerLabel()
    }
    
    func updateTimerLabel() {
        let minutes = secondsElapsed / 60
        let seconds = secondsElapsed % 60
        timerLabel?.text = String(format: "Время: %02d:%02d", minutes, seconds)
    }
    
    func updateMovesLabel() {
        movesLabel?.text = "Ходов: \(moves)"
    }
    
    // MARK: - Game Logic
    
    @IBAction func game(_ sender: UIButton) {
        print(sender.tag)
        
        // Игнорируем нажатие если карточка уже открыта/совпала или идёт анимация
        if state[sender.tag - 1] != 0 || isActive {
            return
        }
        
        // Открываем карточку
        sender.setBackgroundImage(UIImage(named: images[sender.tag - 1]), for: .normal)
        sender.backgroundColor = UIColor.white
        state[sender.tag - 1] = 1
        
        // Считаем открытые (не совпавшие) карточки
        var openedIndices: [Int] = []
        for (i, s) in state.enumerated() {
            if s == 1 { openedIndices.append(i) }
        }
        
        if openedIndices.count == 2 {
            moves += 1
            updateMovesLabel()
            isActive = true
            
            // Проверяем совпадение
            var foundMatch = false
            for winArray in winState {
                if state[winArray[0]] == 1 && state[winArray[1]] == 1 {
                    // Совпадение!
                    state[winArray[0]] = 2
                    state[winArray[1]] = 2
                    matchedPairs += 1
                    foundMatch = true
                    isActive = false
                    
                    // Проверяем победу
                    if matchedPairs == 8 {
                        stopTimer()
                        // Небольшая задержка перед показом алерта
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            self.showWinAlert()
                        }
                    }
                    break
                }
            }
            
            // Если совпадения нет — переворачиваем обратно
            if !foundMatch {
                Timer.scheduledTimer(timeInterval: 1.0,
                                     target: self,
                                     selector: #selector(clear),
                                     userInfo: nil,
                                     repeats: false)
            }
        }
    }
    
    // MARK: - Win Alert
    
    func showWinAlert() {
        let minutes = secondsElapsed / 60
        let seconds = secondsElapsed % 60
        let timeString = String(format: "%02d:%02d", minutes, seconds)
        
        let message = "Вы нашли все пары!\n⏱ Время: \(timeString)\n🎯 Ходов: \(moves)"
        
        let alert = UIAlertController(title: "🎉 Победа!",
                                      message: message,
                                      preferredStyle: .alert)
        
        let playAgain = UIAlertAction(title: "Играть снова", style: .default) { _ in
            self.startNewGame()
        }
        
        alert.addAction(playAgain)
        present(alert, animated: true)
    }
    
    // MARK: - Clear mismatched cards
    
    @objc func clear() {
        for i in 0...15 {
            if state[i] == 1 {
                state[i] = 0
                let button = view.viewWithTag(i + 1) as! UIButton
                button.setBackgroundImage(nil, for: .normal)
                button.backgroundColor = UIColor.systemTeal
            }
        }
        isActive = false
    }
}

