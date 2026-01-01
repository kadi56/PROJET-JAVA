class Game {
 
  Board board;
  Hero pacman;
  ArrayList<Ghost> ghosts;
  
  
  ArrayList<Integer> topScores = new ArrayList<Integer>();
  ArrayList<String> topPlayers = new ArrayList<String>();
  
  // --- Variables d'État ---
  int score = 0;
  int life = 2;
  boolean isSuperMode = false;
  int superTimer = 0;
  boolean isGameOver = false;
  boolean isVictory = false;
  boolean scoreRegistered = false;
  int gameStartTime = 0;
  int introDuration = 4500;

  Game() {
    this.restart();
    this.loadHighScores(); // Charge les scores au démarrage
  }

  // --- LOGIQUE DE VÉRIFICATION DES RECORDS ---

  boolean isHighScore() {
    // Si le tableau n'est pas plein (moins de 5 scores), c'est forcément un record
    if (topScores.size() < 5) return true;
    
    // Sinon, on compare avec le score le plus bas du top 5 (le dernier de la liste triée)
    int lowestScore = topScores.get(topScores.size() - 1);
    return this.score > lowestScore;
  }

  // --- LOGIQUE PRINCIPALE ---

  void update() {
    if (isGameOver || isVictory || (millis() - gameStartTime < introDuration)) return;

    pacman.update(board);
    for (Ghost g : ghosts) {
      g.update(board);
      checkGhostCollision(g);
    }
    updateSuperMode();
    checkVictoryCondition();
  }

  void drawIt() {
    if (isSuperMode && (millis() - gameStartTime > introDuration)) background(30, 0, 80);
    else background(0);

    board.drawIt();
    pacman.drawIt();
    for (Ghost g : ghosts) g.drawIt();
    
    if (millis() - gameStartTime < introDuration) displayReady();
  }

  // --- GESTION DES RECORDS ET SAUVEGARDE ---

  void saveHighScore(String playerName) {
    topScores.add(this.score);
    topPlayers.add(playerName);

    // Algorithme de tri (Bubble sort)
    for (int i = 0; i < topScores.size(); i++) {
      for (int j = i + 1; j < topScores.size(); j++) {
        if (topScores.get(j) > topScores.get(i)) {
          int tempScore = topScores.get(i);
          topScores.set(i, topScores.get(j));
          topScores.set(j, tempScore);
          String tempPlayer = topPlayers.get(i);
          topPlayers.set(i, topPlayers.get(j));
          topPlayers.set(j, tempPlayer);
        }
      }
    }

    // On ne garde que le top 5
    while (topScores.size() > 5) {
      topScores.remove(topScores.size() - 1);
      topPlayers.remove(topPlayers.size() - 1);
    }

    // Écriture dans le fichier
    String[] data = new String[topScores.size()];
    for (int i = 0; i < topScores.size(); i++) {
      data[i] = topPlayers.get(i) + ": " + topScores.get(i);
    }
    saveStrings("highscores.txt", data);
  }

  void loadHighScores() {
    topScores.clear();
    topPlayers.clear();
    String[] lines = loadStrings("highscores.txt");
    if (lines != null) {
      for (String s : lines) {
        String[] parts = s.split(": ");
        if (parts.length == 2) {
          topPlayers.add(parts[0]);
          topScores.add(int(parts[1]));
        }
      }
    }
  }

  void saveGameState() {
    ArrayList<String> data = new ArrayList<String>();
    data.add(str(this.score));
    data.add(str(this.life));
    data.add(str(this.pacman._cellX));
    data.add(str(this.pacman._cellY));
    
    for (int i = 0; i < board._nbCellsX; i++) {
      String row = "";
      for (int j = 0; j < board._nbCellsY; j++) {
        row += board._cells[i][j].ordinal() + ",";
      }
      data.add(row);
    }
    saveStrings("save.txt", data.toArray(new String[0]));
  }

  void loadGameState() {
    String[] data = loadStrings("save.txt");
    if (data != null && data.length > 4) {
      this.score = int(data[0]);
      this.life = int(data[1]);
      this.pacman._cellX = int(data[2]);
      this.pacman._cellY = int(data[3]);
      this.pacman.updateposPac();
      this.pacman._moving = false;
      
      for (int i = 0; i < board._nbCellsX; i++) {
        String[] rowValues = data[i + 4].split(",");
        for (int j = 0; j < board._nbCellsY; j++) {
          if (j < rowValues.length && !rowValues[j].equals("")) {
            board._cells[i][j] = TypeCell.values()[int(rowValues[j])];
          }
        }
      }
      for (Ghost g : ghosts) g.respawn(60, board);
    }
  }

  // --- COLLISIONS ET VIES ---

  void checkGhostCollision(Ghost g) {
    if (PVector.dist(pacman._position, g._position) < pacman._size) {
      if (isSuperMode && !g.hasBeenEatenThisCycle) {
        if (soundEatGhost != null) soundEatGhost.trigger();
        score += 200;
        g.isEaten = true;
        g.hasBeenEatenThisCycle = true;
        g.respawn(120, board);
      } else if (!g.isEaten) {
        loseLife();
      }
    }
  }

  void loseLife() {
    if (isGameOver || isVictory || scoreRegistered) return;
    if (soundDeath != null) soundDeath.trigger();
    life--;
    
    if (life <= 0) {
      if (isHighScore()) {
        askName = true; // Demande le nom seulement si c'est un record
      } else {
        isGameOver = true; // Sinon, fin de partie directe
      }
    } else {
      pacman.respawn();
      for (int i = 0; i < ghosts.size(); i++) ghosts.get(i).respawn(i * 60, board);
    }
  }

  void checkVictoryCondition() {
    boolean remainingDots = false;
    for (int y = 0; y < board._nbCellsX; y++) {
      for (int x = 0; x < board._nbCellsY; x++) {
        TypeCell cell = board.getTypeCell(x, y);
        if (cell == TypeCell.DOT || cell == TypeCell.SUPER_DOT) {
          remainingDots = true;
          break;
        }
      }
    }
    if (!remainingDots && !scoreRegistered) {
      isVictory = true;
      if (isHighScore()) askName = true;
    }
  }

  void restart() {
    score = 0;
    life = 2;
    isGameOver = false;
    isVictory = false;
    scoreRegistered = false;
    isSuperMode = false;
    board = new Board(new PVector(50, 50), CELL_SIZE);
    pacman = new Hero(board, CELL_SIZE);
    ghosts = new ArrayList<Ghost>();
    ghosts.add(new Ghost(11, 10, 30, color(255, 0, 0), 1, 0, board));
    ghosts.add(new Ghost(9, 10, 30, color(255, 184, 255), 2, 120, board));
    ghosts.add(new Ghost(10, 10, 30, color(0, 255, 255), 3, 240, board));
    ghosts.add(new Ghost(12, 10, 30, color(255, 184, 82), 4, 360, board));
    gameStartTime = millis();
    if (soundBeginning != null) soundBeginning.trigger();
  }

  void updateSuperMode() {
    if (isSuperMode) {
      superTimer--;
      if (superTimer <= 0) {
        isSuperMode = false;
        for (Ghost g : ghosts) { 
          g.isEaten = false;
          g.hasBeenEatenThisCycle = false;
          g._speed = 2.0;
        }
      }
    }
  }

  void displayReady() {
    fill(255, 255, 0);
    textAlign(CENTER, CENTER);
    textSize(30);
    text("READY!", width/2, height/2 + 50);
  }
}
