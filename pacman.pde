import ddf.minim.*;


// --- OBJETS PRINCIPAUX ---
Minim minim;
Game game;
Menu menu;

// --- SONS ---
AudioSample soundBeginning, soundEatFruit, soundEatGhost, soundDeath;

// --- VARIABLES D'INTERFACE ---
boolean askName = false;
String typedName = "";
//ArrayList<Integer> topScores = new ArrayList<Integer>();
//ArrayList<String> topPlayers = new ArrayList<String>();

void setup() {
  size(790, 760, P2D);
  
  // Initialisation Minim
  minim = new Minim(this);
  soundBeginning = minim.loadSample("pacman_beginning.wav", 512);
  soundEatFruit = minim.loadSample("pacman_eatfruit.wav", 512);
  soundEatGhost = minim.loadSample("pacman_eatghost.wav", 512);
  soundDeath = minim.loadSample("pacman_death.wav", 512);
  
  // Initialisation du Chef d'orchestre
  game = new Game(); 
  menu = new Menu();
  
  loadHighScores(); 
}

void draw() {
  // 1. Écran de saisie du nom (Prioritaire)
  if (askName) {
    drawNameEntryScreen();
    return;
  }

  // 2. Logique de mise à jour (via Game)
  if (!menu._active) {
    game.update(); 
  }
  
  // 3. Rendu visuel (via Game)
  game.drawIt(); 
  
  // 4. Interface utilisateur
  drawUI();

  // 5. Écrans de fin et Menus
  if (game.isVictory) {
    drawVictoryScreen();
  } else if (game.isGameOver) {
    drawGameOverScreen();
  }

  if (menu._active) {
    menu.drawIt();
    if (menu._showScores) drawHighScoresOverlay();
  }
}

// --- GESTION DES INPUTS ---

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
    handleMenuInput();
  } else {
    handleGameInput(); 
  }
}

void handleGameInput() {
    if (key == CODED) {
      if (keyCode == UP)    game.pacman.setDirection(0, -1);
      if (keyCode == DOWN)  game.pacman.setDirection(0, 1);
      if (keyCode == LEFT)  game.pacman.setDirection(-1, 0);
      if (keyCode == RIGHT) game.pacman.setDirection(1, 0);
    } else {
      char k = Character.toLowerCase(key);
      if (k == 'z') game.pacman.setDirection(0, -1);
      if (k == 's') game.pacman.setDirection(0, 1);
      if (k == 'q') game.pacman.setDirection(-1, 0);
      if (k == 'd') game.pacman.setDirection(1, 0);
    }
}

void handleMenuInput() {
    char k = Character.toLowerCase(key);
    if (k == 'r') { game.restart(); menu.toggle(); }
    if (k == 's') { game.saveGameState(); } 
    if (k == 'l') { game.loadGameState(); menu.toggle(); }
    if (k == 'q') exit();
    if (k == 'h') menu._showScores = !menu._showScores;
}

void handleNameEntry() {
    if (key == ENTER || key == RETURN) {
      if (typedName.length() == 0) typedName = "PLAYER";
      
      game.saveHighScore(typedName); 
      
      askName = false;
      game.scoreRegistered = true;
      
      if (game.life <= 0) game.isGameOver = true;
      else if (game.isVictory) game.isVictory = true;
      
    } else if (key == BACKSPACE && typedName.length() > 0) {
      typedName = typedName.substring(0, typedName.length() - 1);
    } else if (key >= ' ' && key <= 'z' && typedName.length() < 12) {
      typedName += key;
    }
}

// --- AFFICHAGE ET INTERFACE ---

void drawUI() {
  pushStyle();
  fill(255);
  textSize(20);
  textAlign(LEFT, CENTER);
  
  // Affiche le score au-dessus du plateau (Y < 50)
  text("SCORE: " + game.score, 50, 25); 
  
  // Affiche les vies en dessous du plateau
  // Le plateau fait environ 22 cellules de haut * 30px = 660px + 50px offset = 710px
  float uiYVies = height - 25; 
  text("VIES: ", 50, uiYVies);
  
  fill(255, 255, 0);
  for (int i = 0; i < game.life; i++) {
    // On décale les cercles pour qu'ils ne chevauchent pas le mot "VIES"
    ellipse(120 + (i * 25), uiYVies, 15, 15);
  }
  popStyle();
}

void drawNameEntryScreen() {
    background(0);
    textAlign(CENTER, CENTER);
    fill(255, 255, 0);
    textSize(35);
    text("NOUVEAU RECORD !", width/2, height/2 - 60);
    fill(255);
    textSize(25);
    text("ENTREZ VOTRE NOM :", width/2, height/2);
    String cursor = (frameCount / 30 % 2 == 0) ? "_" : " ";
    fill(0, 255, 0);
    text(typedName + cursor, width/2, height/2 + 50);
    fill(150);
    textSize(15);
    text("Appuyez sur ENTRÉE pour valider", width/2, height/2 + 100);
}

void loadHighScores() {
  // On demande à l'objet game de vider et charger ses propres listes
  game.topScores.clear();
  game.topPlayers.clear();
  
  String[] lines = loadStrings("highscores.txt");
  if (lines != null) {
    for (String s : lines) {
      String[] parts = s.split(": ");
      if (parts.length == 2) {
        // On ajoute les données dans les listes de l'objet game
        game.topPlayers.add(parts[0]);
        game.topScores.add(int(parts[1]));
      }
    }
  }
}

void drawVictoryScreen() {
    background(0, 50, 0); 
    fill(0, 255, 0);
    textAlign(CENTER, CENTER);
    textSize(60);
    text("VICTOIRE !", width/2, height/2 - 120);
    fill(255);
    textSize(25);
    text("Score : " + game.score, width/2, height/2 - 60);
}

void drawGameOverScreen() {
    background(0);
    fill(255, 0, 0);
    textAlign(CENTER, CENTER);
    textSize(50);
    text("GAME OVER", width/2, height/2 - 120);
    fill(255);
    textSize(20);
    text("Score Final: " + game.score, width/2, height/2 - 70);
}

void drawHighScoresOverlay() {
  fill(0, 0, 0, 200);
  rect(0, 0, width, height);
  // Appel de la liste ici si nécessaire
}
