import processing.sound.*;
// Variables Globales
int score = 0;
int life = 2; 

int gameStartTime = 0; 
int introDuration = 4500;

SoundFile soundBeginning;
SoundFile soundEatFruit;
SoundFile soundEatGhost;
SoundFile soundDeath;

boolean isSuperMode = false; 
int superTimer = 0;
boolean isGameOver = false;
boolean isVictory = false; 
boolean scoreRegistered = false; // Empêche de redemander le nom en boucle

// Variables pour la saisie du nom (Processing pur)
String typedName = "";
boolean askName = false;
ArrayList<Integer> topScores = new ArrayList<Integer>();
ArrayList<String> topPlayers = new ArrayList<String>();

Game game;
Board plateau;
Hero pacman;
ArrayList<Ghost> ghosts;
Menu menu;

void setup() {
  size(790, 760, P2D);
  game = new Game();
  PVector position = new PVector(50, 50);
  plateau = new Board(position, CELL_SIZE);
  pacman = new Hero(plateau, CELL_SIZE);
  menu = new Menu();
  
  ghosts = new ArrayList<Ghost>();
  ghosts.add(new Ghost(11, 10, 30, color(255, 0, 0), 1, 0, plateau));
  ghosts.add(new Ghost(9, 10, 30, color(255, 184, 255), 2, 120, plateau));
  ghosts.add(new Ghost(10, 10, 30, color(0, 255, 255), 3, 240, plateau));
  ghosts.add(new Ghost(12, 10, 30, color(255, 184, 82), 4, 360, plateau));
  
  loadHighScores(); 
  
  soundBeginning = new SoundFile(this, "pacman_beginning.wav");
  soundEatFruit = new SoundFile(this, "pacman_eatfruit.wav");
  soundEatGhost = new SoundFile(this, "pacman_eatghost.wav");
  soundDeath = new SoundFile(this, "pacman_death.wav");
  
  soundBeginning.play();
  gameStartTime = millis();
  
}

void draw() {
  // 1. ÉCRAN DE SAISIE DU NOM
  if (askName) {
    background(0);
    textAlign(CENTER, CENTER);
    fill(255, 255, 0);
    textSize(35);
    text("NOUVEAU RECORD !", width/2, height/2 - 60);
    fill(255);
    textSize(25);
    text("ENTREZ VOTRE NOM :", width/2, height/2);
    
    // Animation du curseur clignotant
    String cursor = (frameCount / 30 % 2 == 0) ? "_" : " ";
    fill(0, 255, 0);
    text(typedName + cursor, width/2, height/2 + 50);
    
    fill(150);
    textSize(15);
    text("Appuyez sur ENTRÉE pour valider", width/2, height/2 + 100);
    return; 
  }

  // 2. LOGIQUE DE JEU
// 2. LOGIQUE DE JEU
  if (!menu._active && !isGameOver && !isVictory) {
    
    boolean introFinie = (millis() - gameStartTime > introDuration);

    if (introFinie) {
        // --- LES ÉLÉMENTS NE BOUGENT QUE SI L'INTRO EST FINIE ---
        pacman.update(plateau);
        for (Ghost g : ghosts) {
          g.update(plateau);
          checkGhostCollision(g);
        }
        
        // On gère le timer du Super Mode ici aussi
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
    
    // --- L'AFFICHAGE RESTE EN DEHORS POUR QU'ON VOIE LE NIVEAU ---
    if (isSuperMode && introFinie) { // Couleur spéciale seulement si jeu actif
       background(30, 0, 80);
    } else {
       background(0);
    }

    // NOUVEAU : Optionnel - Afficher "READY!" pendant l'intro
    if (!introFinie) {
      fill(255, 255, 0);
      textAlign(CENTER, CENTER);
      textSize(30);
      text("READY!", width/2, height/2 + 50);
    }

    // --- SUPPRIME LES DOUBLONS QUI ÉTAIENT ICI ---
    // (Tu avais remis pacman.update et ghost.update ici, il faut les enlever)

    // Vérification de la victoire
    if (checkVictory() && !scoreRegistered) {
      isVictory = true;
      askName = true;
      typedName = "";
    }
  }

  // 3. AFFICHAGE DES ÉCRANS
  if (isVictory) {
    drawVictoryScreen();
  } else if (isGameOver) {
    drawGameOverScreen();
  } else {
    plateau.drawIt();
    pacman.drawIt();
    for (Ghost g : ghosts) g.drawIt();
    drawUI();
  }

  if (menu._active) {
    menu.drawIt();
    if (menu._showScores) drawHighScoresOverlay();
  }
}

// --- LOGIQUE DE VICTOIRE ---

boolean checkVictory() {
  for (int y = 0; y < plateau._nbCellsX; y++) {
    for (int x = 0; x < plateau._nbCellsY; x++) {
      TypeCell cell = plateau.getTypeCell(x, y);
      if (cell == TypeCell.DOT || cell == TypeCell.SUPER_DOT) return false;
    }
  }
  return true;
}

void drawVictoryScreen() {
    background(0, 50, 0); 
    fill(0, 255, 0);
    textAlign(CENTER, CENTER);
    textSize(60);
    text("VICTOIRE !", width/2, height/2 - 120);
    fill(255);
    textSize(25);
    text("Félicitations ! Score : " + score, width/2, height/2 - 60);
    drawHighScoresList(height/2);
}

// --- GESTION DES SCORES ET AFFICHAGE ---

void drawGameOverScreen() {
    background(0);
    fill(255, 0, 0);
    textAlign(CENTER, CENTER);
    textSize(50);
    text("GAME OVER", width/2, height/2 - 120);
    fill(255);
    textSize(20);
    text("Score Final: " + score, width/2, height/2 - 70);
    drawHighScoresList(height/2);
}

void drawHighScoresList(float startY) {
    textSize(25);
    fill(255, 255, 0);
    text("MEILLEURS SCORES", width/2, startY);
    textSize(20);
    fill(255);
    for (int i = 0; i < topScores.size(); i++) {
      text((i+1) + ". " + topPlayers.get(i) + " : " + topScores.get(i), width/2, startY + 40 + (i * 30));
    }
}

void drawHighScoresOverlay() {
  fill(0, 0, 0, 200);
  rect(0, 0, width, height);
  drawHighScoresList(height/2 - 100);
}

// --- COLLISIONS ET VIES ---

void checkGhostCollision(Ghost g) {
  if (PVector.dist(pacman._position, g._position) < pacman._size) {
    if (isSuperMode && !g.hasBeenEatenThisCycle) {
      soundEatGhost.play();
      score += 200;
      g.isEaten = true;
      g.hasBeenEatenThisCycle = true;
      g.respawn(120, plateau); 
    } else if (!g.isEaten) {
      loseLife();
    }
  }
}

void loseLife() {
  if (isGameOver || isVictory || scoreRegistered) return;
  soundDeath.play();
  life--;
  if (life <= 0) {
    askName = true; 
    typedName = "";
  } else {
    pacman.respawn();
    for (int i = 0; i < ghosts.size(); i++) ghosts.get(i).respawn(i * 60, plateau);
    delay(500);
  }
}

// --- ENTRÉES CLAVIER ---

void keyPressed() {
  if (askName) {
    handleNameEntry();
    return;
  }

  if (key == ESC || key == 'p' || key == 'P') { 
    key = 0; 
    menu.toggle(); 
    return; 
  }
  
  if (menu._active) {
    if (key == 'r' || key == 'R') { restartGame(); menu.toggle(); }
    if (key == 's' || key == 'S') saveGameState();
    if (key == 'l' || key == 'L') { loadGameState(); menu.toggle(); }
    if (key == 'q' || key == 'Q') exit();
    if (key == 'h' || key == 'H') menu._showScores = !menu._showScores;
  } else {
    handlePacmanMovement();
  }
}

void handleNameEntry() {
    if (key == ENTER || key == RETURN) {
      if (typedName.length() == 0) typedName = "PLAYER";
      
      topScores.add(score);
      topPlayers.add(typedName);

      // Algorithme de tri décroissant
      for (int i = 0; i < topScores.size(); i++) {
        for (int j = i + 1; j < topScores.size(); j++) {
          if (topScores.get(j) > topScores.get(i)) {
            int ts = topScores.get(i);
            topScores.set(i, topScores.get(j));
            topScores.set(j, ts);
            String tp = topPlayers.get(i);
            topPlayers.set(i, topPlayers.get(j));
            topPlayers.set(j, tp);
          }
        }
      }
      while (topScores.size() > 5) {
        topScores.remove(topScores.size() - 1);
        topPlayers.remove(topPlayers.size() - 1);
      }
      
      saveHighScore();
      askName = false;
      scoreRegistered = true; // Empêche la redemande immédiate
      
      if (life <= 0) isGameOver = true;
      else if (checkVictory()) isVictory = true;
      
    } else if (key == BACKSPACE && typedName.length() > 0) {
      typedName = typedName.substring(0, typedName.length() - 1);
    } else if (key >= ' ' && key <= 'z' && typedName.length() < 12) {
      typedName += key;
    }
}

void handlePacmanMovement() {
    if (key == CODED) {
      if (keyCode == UP) pacman.setDirection(0, -1);
      if (keyCode == DOWN) pacman.setDirection(0, 1);
      if (keyCode == LEFT) pacman.setDirection(-1, 0);
      if (keyCode == RIGHT) pacman.setDirection(1, 0);
    } else {
      char k = Character.toLowerCase(key);
      if (k == 'z') pacman.setDirection(0, -1);
      if (k == 's') pacman.setDirection(0, 1);
      if (k == 'q') pacman.setDirection(-1, 0);
      if (k == 'd') pacman.setDirection(1, 0);
    }
}

// --- SAUVEGARDE ET CHARGEMENT ---

void saveGameState() {
  ArrayList<String> data = new ArrayList<String>();
  data.add(str(score));
  data.add(str(life));
  data.add(str(pacman._cellX)); 
  data.add(str(pacman._cellY)); 
  for (int i = 0; i < plateau._nbCellsX; i++) {
    String row = "";
    for (int j = 0; j < plateau._nbCellsY; j++) {
      row += plateau._cells[i][j].ordinal() + ",";
    }
    data.add(row);
  }
  saveStrings("save.txt", data.toArray(new String[0]));
}

void loadGameState() {
  String[] data = loadStrings("save.txt");
  if (data != null && data.length > 4) {
    score = int(data[0]);
    life = int(data[1]);
    pacman._cellX = int(data[2]);
    pacman._cellY = int(data[3]);
    pacman.updateposPac();
    pacman._moving = false;
    for (int i = 0; i < plateau._nbCellsX; i++) {
      // Correction index i + 4
      String[] rowValues = data[i + 4].split(",");
      for (int j = 0; j < plateau._nbCellsY; j++) {
        if (j < rowValues.length && !rowValues[j].equals("")) {
          plateau._cells[i][j] = TypeCell.values()[int(rowValues[j])];
        }
      }
    }
    for (Ghost g : ghosts) g.respawn(60, plateau);
  }
}

void saveHighScore() {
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

void drawUI() {
  pushStyle();
  fill(255);
  textSize(20);
  text("SCORE: " + score, 10, 30);
  text("VIES: ", 10, height - 20);
  fill(255, 255, 0);
  for (int i = 0; i < life; i++) ellipse(80 + (i * 25), height - 25, 15, 15);
  popStyle();
}

void restartGame() {
  score = 0; 
  life = 2; 
  isGameOver = false; 
  isVictory = false; 
  scoreRegistered = false; 
  isSuperMode = false;
  pacman.respawn();
  for (int i = 0; i < ghosts.size(); i++) ghosts.get(i).respawn(i * 60, plateau);
  plateau = new Board(new PVector(50, 50), CELL_SIZE);
  loadHighScores();
  soundBeginning.play();
  gameStartTime = millis();
}
