//
//  MinesweeperViewController.swift
//  Buscaminas - Juego clásico de Buscaminas
//
//  CÓMO JUGAR:
//  - Toca una celda para revelarla
//  - Mantén presionada una celda para colocar/quitar una bandera
//  - Los números indican cuántas minas hay alrededor
//  - Evita tocar las minas
//  - Gana cuando reveles todas las celdas sin minas
//
//  CARACTERÍSTICAS:
//  - Tablero 8x8 con 10 minas
//  - Sistema de banderas para marcar minas sospechosas
//  - Contador de tiempo
//  - Contador de minas restantes
//  - Estilo clásico retro
//

import UIKit

// MARK: - Modelo de Celda
/// Representa una celda individual del tablero
class Cell {
    var isMine: Bool = false
    var isRevealed: Bool = false
    var isFlagged: Bool = false
    var neighborMines: Int = 0
    var row: Int
    var col: Int
    
    init(row: Int, col: Int) {
        self.row = row
        self.col = col
    }
}

// MARK: - ViewController Principal
class MinesweeperViewController: UIViewController {
    
    // MARK: - Constantes del Juego
    private let gridSize = 8  // Tablero 8x8
    private let mineCount = 10  // 10 minas (dificultad media)
    
    // MARK: - Propiedades del Juego
    private var cells: [[Cell]] = []
    private var buttons: [[UIButton]] = []
    private var gameStarted = false
    private var gameOver = false
    private var remainingCells = 0
    private var flagsPlaced = 0
    
    // MARK: - Elementos de UI
    private var gameView: UIView!
    private var gridContainerView: UIView!
    private var timeLabel: UILabel!
    private var minesLabel: UILabel!
    private var statusLabel: UILabel!
    private var resetButton: UIButton!
    
    // MARK: - Timer
    private var timer: Timer?
    private var elapsedTime = 0
    
    // MARK: - Colores Clásicos (Estilo Retro)
    private let classicColors: [UIColor] = [
        .clear,  // 0 minas
        UIColor(red: 0, green: 0, blue: 1, alpha: 1),      // 1 - Azul
        UIColor(red: 0, green: 0.5, blue: 0, alpha: 1),    // 2 - Verde
        UIColor(red: 1, green: 0, blue: 0, alpha: 1),      // 3 - Rojo
        UIColor(red: 0, green: 0, blue: 0.5, alpha: 1),    // 4 - Azul oscuro
        UIColor(red: 0.5, green: 0, blue: 0, alpha: 1),    // 5 - Marrón
        UIColor(red: 0, green: 0.5, blue: 0.5, alpha: 1),  // 6 - Cyan
        UIColor(red: 0, green: 0, blue: 0, alpha: 1),      // 7 - Negro
        UIColor(red: 0.5, green: 0.5, blue: 0.5, alpha: 1) // 8 - Gris
    ]
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        initializeGame()
    }
    
    // MARK: - Setup UI
    /// Configura todos los elementos visuales de la interfaz
    private func setupUI() {
        view.backgroundColor = UIColor(red: 0.75, green: 0.75, blue: 0.75, alpha: 1)
        
        // Contenedor principal
        gameView = UIView()
        gameView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(gameView)
        
        // Panel superior con información
        let topPanel = createTopPanel()
        gameView.addSubview(topPanel)
        
        // Contenedor de la cuadrícula
        gridContainerView = UIView()
        gridContainerView.translatesAutoresizingMaskIntoConstraints = false
        gridContainerView.backgroundColor = UIColor(red: 0.7, green: 0.7, blue: 0.7, alpha: 1)
        gridContainerView.layer.borderWidth = 3
        gridContainerView.layer.borderColor = UIColor.darkGray.cgColor
        gameView.addSubview(gridContainerView)
        
        // Constraints
        NSLayoutConstraint.activate([
            gameView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            gameView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            gameView.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.95),
            gameView.heightAnchor.constraint(lessThanOrEqualTo: view.heightAnchor, multiplier: 0.9),
            
            topPanel.topAnchor.constraint(equalTo: gameView.topAnchor),
            topPanel.leadingAnchor.constraint(equalTo: gameView.leadingAnchor),
            topPanel.trailingAnchor.constraint(equalTo: gameView.trailingAnchor),
            topPanel.heightAnchor.constraint(equalToConstant: 100),
            
            gridContainerView.topAnchor.constraint(equalTo: topPanel.bottomAnchor, constant: 20),
            gridContainerView.leadingAnchor.constraint(equalTo: gameView.leadingAnchor, constant: 10),
            gridContainerView.trailingAnchor.constraint(equalTo: gameView.trailingAnchor, constant: -10),
            gridContainerView.bottomAnchor.constraint(equalTo: gameView.bottomAnchor, constant: -10),
            gridContainerView.widthAnchor.constraint(equalTo: gridContainerView.heightAnchor)
        ])
        
        createGrid()
    }
    
    /// Crea el panel superior con contadores y botón de reinicio
    private func createTopPanel() -> UIView {
        let panel = UIView()
        panel.translatesAutoresizingMaskIntoConstraints = false
        panel.backgroundColor = UIColor(red: 0.7, green: 0.7, blue: 0.7, alpha: 1)
        panel.layer.borderWidth = 3
        panel.layer.borderColor = UIColor.darkGray.cgColor
        
        // Contador de minas
        minesLabel = createCounterLabel()
        updateMinesLabel()
        
        // Botón de reinicio (cara sonriente estilo clásico)
        resetButton = UIButton(type: .system)
        resetButton.translatesAutoresizingMaskIntoConstraints = false
        resetButton.setTitle("🙂", for: .normal)
        resetButton.titleLabel?.font = UIFont.systemFont(ofSize: 36)
        resetButton.backgroundColor = UIColor(red: 0.8, green: 0.8, blue: 0.8, alpha: 1)
        resetButton.layer.borderWidth = 2
        resetButton.layer.borderColor = UIColor.darkGray.cgColor
        resetButton.addTarget(self, action: #selector(resetGame), for: .touchUpInside)
        
        // Contador de tiempo
        timeLabel = createCounterLabel()
        timeLabel.text = "000"
        
        panel.addSubview(minesLabel)
        panel.addSubview(resetButton)
        panel.addSubview(timeLabel)
        
        NSLayoutConstraint.activate([
            minesLabel.leadingAnchor.constraint(equalTo: panel.leadingAnchor, constant: 20),
            minesLabel.centerYAnchor.constraint(equalTo: panel.centerYAnchor),
            minesLabel.widthAnchor.constraint(equalToConstant: 80),
            minesLabel.heightAnchor.constraint(equalToConstant: 50),
            
            resetButton.centerXAnchor.constraint(equalTo: panel.centerXAnchor),
            resetButton.centerYAnchor.constraint(equalTo: panel.centerYAnchor),
            resetButton.widthAnchor.constraint(equalToConstant: 60),
            resetButton.heightAnchor.constraint(equalToConstant: 60),
            
            timeLabel.trailingAnchor.constraint(equalTo: panel.trailingAnchor, constant: -20),
            timeLabel.centerYAnchor.constraint(equalTo: panel.centerYAnchor),
            timeLabel.widthAnchor.constraint(equalToConstant: 80),
            timeLabel.heightAnchor.constraint(equalToConstant: 50)
        ])
        
        return panel
    }
    
    /// Crea un label estilo contador digital clásico
    private func createCounterLabel() -> UILabel {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.monospacedDigitSystemFont(ofSize: 32, weight: .bold)
        label.textAlignment = .center
        label.textColor = UIColor(red: 1, green: 0, blue: 0, alpha: 1) // Rojo LED clásico
        label.backgroundColor = .black
        label.layer.borderWidth = 2
        label.layer.borderColor = UIColor.darkGray.cgColor
        return label
    }
    
    /// Crea la cuadrícula de botones 8x8
    private func createGrid() {
        let spacing: CGFloat = 1
        let buttonSize = (UIScreen.main.bounds.width * 0.95 - 20 - (CGFloat(gridSize + 1) * spacing)) / CGFloat(gridSize)
        
        for row in 0..<gridSize {
            var rowButtons: [UIButton] = []
            
            for col in 0..<gridSize {
                let button = UIButton(type: .custom)
                button.frame = CGRect(
                    x: spacing + CGFloat(col) * (buttonSize + spacing),
                    y: spacing + CGFloat(row) * (buttonSize + spacing),
                    width: buttonSize,
                    height: buttonSize
                )
                
                // Estilo clásico de botón sin revelar
                button.backgroundColor = UIColor(red: 0.75, green: 0.75, blue: 0.75, alpha: 1)
                button.layer.borderWidth = 3
                button.layer.borderColor = UIColor.white.cgColor
                button.layer.shadowColor = UIColor.black.cgColor
                button.layer.shadowOffset = CGSize(width: 2, height: 2)
                button.layer.shadowOpacity = 0.5
                
                button.titleLabel?.font = UIFont.boldSystemFont(ofSize: buttonSize * 0.6)
                button.tag = row * gridSize + col
                
                // Toque simple para revelar
                button.addTarget(self, action: #selector(cellTapped(_:)), for: .touchUpInside)
                
                // Toque largo para bandera
                let longPress = UILongPressGestureRecognizer(target: self, action: #selector(cellLongPressed(_:)))
                longPress.minimumPressDuration = 0.5
                button.addGestureRecognizer(longPress)
                
                gridContainerView.addSubview(button)
                rowButtons.append(button)
            }
            
            buttons.append(rowButtons)
        }
    }
    
    // MARK: - Lógica del Juego
    
    /// Inicializa o reinicia el estado del juego
    private func initializeGame() {
        gameStarted = false
        gameOver = false
        elapsedTime = 0
        flagsPlaced = 0
        remainingCells = gridSize * gridSize - mineCount
        
        timer?.invalidate()
        timer = nil
        
        // Inicializar matriz de celdas
        cells = []
        for row in 0..<gridSize {
            var rowCells: [Cell] = []
            for col in 0..<gridSize {
                rowCells.append(Cell(row: row, col: col))
            }
            cells.append(rowCells)
        }
        
        // Resetear botones
        for row in 0..<gridSize {
            for col in 0..<gridSize {
                let button = buttons[row][col]
                button.setTitle("", for: .normal)
                button.backgroundColor = UIColor(red: 0.75, green: 0.75, blue: 0.75, alpha: 1)
                button.isEnabled = true
                button.layer.borderWidth = 3
                button.layer.borderColor = UIColor.white.cgColor
                button.layer.shadowOpacity = 0.5
            }
        }
        
        updateMinesLabel()
        timeLabel.text = "000"
        resetButton.setTitle("🙂", for: .normal)
    }
    
    /// Coloca las minas aleatoriamente, evitando la primera celda tocada
    private func placeMines(avoidRow: Int, avoidCol: Int) {
        var minesPlaced = 0
        
        while minesPlaced < mineCount {
            let row = Int.random(in: 0..<gridSize)
            let col = Int.random(in: 0..<gridSize)
            
            // No colocar mina en la primera celda tocada ni en celdas que ya tienen mina
            if (row == avoidRow && col == avoidCol) || cells[row][col].isMine {
                continue
            }
            
            cells[row][col].isMine = true
            minesPlaced += 1
        }
        
        // Calcular números de minas vecinas
        calculateNeighborMines()
    }
    
    /// Calcula cuántas minas rodean a cada celda
    private func calculateNeighborMines() {
        for row in 0..<gridSize {
            for col in 0..<gridSize {
                if !cells[row][col].isMine {
                    cells[row][col].neighborMines = countNeighborMines(row: row, col: col)
                }
            }
        }
    }
    
    /// Cuenta las minas en las 8 celdas adyacentes
    private func countNeighborMines(row: Int, col: Int) -> Int {
        var count = 0
        
        for dr in -1...1 {
            for dc in -1...1 {
                if dr == 0 && dc == 0 { continue }
                
                let newRow = row + dr
                let newCol = col + dc
                
                if isValidCell(row: newRow, col: newCol) && cells[newRow][newCol].isMine {
                    count += 1
                }
            }
        }
        
        return count
    }
    
    /// Verifica si una celda está dentro del tablero
    private func isValidCell(row: Int, col: Int) -> Bool {
        return row >= 0 && row < gridSize && col >= 0 && col < gridSize
    }
    
    /// Revela una celda y sus vecinas si no tiene minas alrededor
    private func revealCell(row: Int, col: Int) {
        guard isValidCell(row: row, col: col) else { return }
        
        let cell = cells[row][col]
        let button = buttons[row][col]
        
        // Si ya está revelada o tiene bandera, no hacer nada
        if cell.isRevealed || cell.isFlagged { return }
        
        cell.isRevealed = true
        button.isEnabled = false
        
        // Cambiar apariencia a celda revelada (estilo hundido)
        button.backgroundColor = UIColor(red: 0.85, green: 0.85, blue: 0.85, alpha: 1)
        button.layer.borderWidth = 1
        button.layer.borderColor = UIColor.lightGray.cgColor
        button.layer.shadowOpacity = 0
        
        if cell.isMine {
            // Tocó una mina - Game Over
            button.setTitle("💣", for: .normal)
            button.backgroundColor = .red
            endGame(won: false)
        } else {
            remainingCells -= 1
            
            if cell.neighborMines > 0 {
                // Mostrar número con color clásico
                button.setTitle("\(cell.neighborMines)", for: .normal)
                button.setTitleColor(classicColors[cell.neighborMines], for: .normal)
            } else {
                // Celda vacía - revelar vecinas automáticamente
                for dr in -1...1 {
                    for dc in -1...1 {
                        if dr == 0 && dc == 0 { continue }
                        revealCell(row: row + dr, col: col + dc)
                    }
                }
            }
            
            // Verificar victoria
            if remainingCells == 0 {
                endGame(won: true)
            }
        }
    }
    
    /// Alterna el estado de bandera en una celda
    private func toggleFlag(row: Int, col: Int) {
        let cell = cells[row][col]
        let button = buttons[row][col]
        
        if cell.isRevealed { return }
        
        if cell.isFlagged {
            // Quitar bandera
            cell.isFlagged = false
            button.setTitle("", for: .normal)
            flagsPlaced -= 1
        } else {
            // Colocar bandera
            cell.isFlagged = true
            button.setTitle("🚩", for: .normal)
            flagsPlaced += 1
        }
        
        updateMinesLabel()
    }
    
    /// Finaliza el juego (victoria o derrota)
    private func endGame(won: Bool) {
        gameOver = true
        timer?.invalidate()
        
        if won {
            resetButton.setTitle("😎", for: .normal)
            // Revelar todas las minas con banderas
            for row in 0..<gridSize {
                for col in 0..<gridSize {
                    if cells[row][col].isMine {
                        buttons[row][col].setTitle("🚩", for: .normal)
                    }
                }
            }
        } else {
            resetButton.setTitle("😵", for: .normal)
            // Mostrar todas las minas
            for row in 0..<gridSize {
                for col in 0..<gridSize {
                    let cell = cells[row][col]
                    let button = buttons[row][col]
                    
                    if cell.isMine && !cell.isFlagged {
                        button.setTitle("💣", for: .normal)
                        button.backgroundColor = UIColor(red: 1, green: 0.8, blue: 0.8, alpha: 1)
                    } else if !cell.isMine && cell.isFlagged {
                        // Marcar banderas incorrectas
                        button.setTitle("❌", for: .normal)
                    }
                }
            }
        }
        
        // Deshabilitar todos los botones
        for row in 0..<gridSize {
            for col in 0..<gridSize {
                buttons[row][col].isEnabled = false
            }
        }
    }
    
    /// Inicia el temporizador del juego
    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.elapsedTime += 1
            let displayTime = min(self.elapsedTime, 999)
            self.timeLabel.text = String(format: "%03d", displayTime)
        }
    }
    
    /// Actualiza el contador de minas restantes
    private func updateMinesLabel() {
        let remaining = mineCount - flagsPlaced
        minesLabel.text = String(format: "%03d", max(0, remaining))
    }
    
    // MARK: - Acciones
    
    /// Maneja el toque en una celda
    @objc private func cellTapped(_ sender: UIButton) {
        guard !gameOver else { return }
        
        let index = sender.tag
        let row = index / gridSize
        let col = index % gridSize
        
        // Si es el primer toque, colocar minas e iniciar timer
        if !gameStarted {
            gameStarted = true
            placeMines(avoidRow: row, avoidCol: col)
            startTimer()
        }
        
        revealCell(row: row, col: col)
    }
    
    /// Maneja el toque largo para colocar/quitar banderas
    @objc private func cellLongPressed(_ gesture: UILongPressGestureRecognizer) {
        guard !gameOver, let button = gesture.view as? UIButton else { return }
        
        if gesture.state == .began {
            let index = button.tag
            let row = index / gridSize
            let col = index % gridSize
            
            // Vibración háptica para feedback
            let generator = UIImpactFeedbackGenerator(style: .medium)
            generator.impactOccurred()
            
            toggleFlag(row: row, col: col)
        }
    }
    
    /// Reinicia el juego
    @objc private func resetGame() {
        initializeGame()
    }
}
