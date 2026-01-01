class Menu {
  boolean _active = false;
  boolean _showScores = false; 

  void drawIt() {
    if (!_active) return;

    fill(0, 0, 0, 200);
    rect(0, 0, width, height);
    fill(255);
    textAlign(CENTER, CENTER);

    if (_showScores) {
      // AFFICHAGE DES SCORES À L'ÉCRAN
      text("MEILLEURS SCORES", width/2, height/2 - 100);
      String[] lines = loadStrings("highscores.txt");
      if (lines != null) {
        for (int i = 0; i < lines.length; i++) {
          text((i+1) + ". " + lines[i] + " pts", width/2, height/2 - 40 + (i * 30));
        }
      } else {
        text("Aucun score enregistré", width/2, height/2);
      }
      text("Appuyez sur 'H' pour revenir", width/2, height/2 + 150);
    } else {
      // AFFICHAGE DU MENU NORMAL
     // AFFICHAGE DU MENU NORMAL
      textSize(30);
      fill(255, 255, 0); // Jaune pour le titre
      text("PAUSE", width/2, height/2 - 120);
      
      textSize(18);
      fill(255); // Blanc pour les options
      
      text("R : Recommencer la partie", width/2, height/2 - 60);
      text("S : Sauvegarder la partie",   width/2, height/2 - 15);
      text("L : Charger la partie",       width/2, height/2 + 30);
      text("H : Voir les Meilleurs Scores", width/2, height/2 + 75);
      text("Q : Quitter",                 width/2, height/2 + 120);             // Ajusté à +100
      
      fill(200); // Gris clair pour l'indication de sortie
      textSize(14);
      text("Appuyez sur ECHAP pour reprendre", width/2, height/2 + 170);
    }
  }

  void toggle() { _active = !_active; _showScores = false; }
}
