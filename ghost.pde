class Ghost {
  PVector _position, _direction;
  int _cellX, _cellY, _startX, _startY, _size, _type, _exitDelay;
  color _color;
  float _speed = 2.0;
  boolean _moving = false, isEaten = false;
  boolean hasBeenEatenThisCycle = false;

  Ghost(int x, int y, int size, color c, int type, int delay, Board board) {
    _cellX = x; _cellY = y;
    _startX = x; _startY = y;
    _size = size; _color = c; _type = type;
    _exitDelay = delay;
    // On initialise la position de départ grâce à la fonction de Board
    _position = board.getCellCenter(_cellX, _cellY); 
    _direction = new PVector(0, 0);
  }

  void update(Board board) {
    if (_exitDelay > 0) {
      _exitDelay--;
      return;
    }
    
    if (!_moving) {
      // Recalage au centre pour éviter les décalages visuels
      _position = board.getCellCenter(_cellX, _cellY);
      chooseDirection(board);
    }
    
    if (_moving) move(board);
  }

  void move(Board board) {
    _position.add(PVector.mult(_direction, _speed));
    
    // On récupère le centre de la case CIBLE
    PVector targetPixel = board.getCellCenter(_cellX + (int)_direction.x, _cellY + (int)_direction.y);
    
    int nextX = _cellX + (int)_direction.x;
    int nextY = _cellY + (int)_direction.y;
    
    // --- LOGIQUE DU TUNNEL ---
  if (nextX < 0) {
    _cellX = board._nbCellsY - 1;
    _position = board.getCellCenter(_cellX, _cellY);
    _moving = false;
    return;
  } else if (nextX >= board._nbCellsY) {
    _cellX = 0;
    _position = board.getCellCenter(_cellX, _cellY);
    _moving = false;
    return;
  }
  // --------------------------
    
    
    // Si on est assez proche du centre de la case suivante
    if (PVector.dist(_position, targetPixel) <= _speed) {
      _position = targetPixel.copy(); // On se fixe pile au centre
      _cellX = nextX;
      _cellY = nextY;
      _moving = false; // On s'arrête pour recalculer la direction au prochain tour
    }
  }

  boolean canMoveTo(Board b, int x, int y) {
    return b.getTypeCell(x, y) != TypeCell.WALL;
  }

  void respawn(int newDelay, Board board) {
    _cellX = _startX; 
    _cellY = _startY;
    _moving = false; 
    _direction.set(0, 0);
    _exitDelay = newDelay; 
    _position = board.getCellCenter(_cellX, _cellY); 
    
    this.isEaten = false; // il redevient méchant/normal
    this._speed = 2.0;    // Il reprend sa vitesse de croisière
}

/*void chooseDirection(Board board) {
    ArrayList<PVector> possibleDirections = new ArrayList<PVector>();
    PVector reverseDir = new PVector(-_direction.x, -_direction.y);
    PVector[] dirs = {new PVector(0, -1), new PVector(0, 1), new PVector(-1, 0), new PVector(1, 0)};

    for (PVector d : dirs) {
        if (canMoveTo(board, _cellX + (int)d.x, _cellY + (int)d.y)) {
            // RÈGLE : Ne jamais faire demi-tour sauf si c'est un cul-de-sac
            if (_direction.mag() != 0 && d.equals(reverseDir) && possibleDirections.size() > 1) continue;
            possibleDirections.add(d);
        }
    }

    if (possibleDirections.size() > 0) {
        PVector target = new PVector(pacman._cellX, pacman._cellY);

        // --- 1. SORTIE DE LA MAISON ---
        if (_cellX >= 9 && _cellX <= 13 && _cellY >= 9 && _cellY <= 11) {
            target = new PVector(11, 8); 
        } 
        // --- 2. COMPORTEMENTS NORMAUX (MÉCHANTS) ---
        else if (!isSuperMode || isEaten) {
            if (_type == 1) { // BLINKY (Rouge) : Suit Pac-Man directement
                target = new PVector(pacman._cellX, pacman._cellY);
            } 
            else if (_type == 2) { // PINKY (Rose) : Vise 4 cases devant Pac-Man
                target = new PVector(pacman._cellX + pacman._direction.x * 4, pacman._cellY + pacman._direction.y * 4);
            } 
            else if (_type == 3) { // INKY (Bleu) : Timide, s'éloigne si trop proche
                if (dist(_cellX, _cellY, pacman._cellX, pacman._cellY) < 8) {
                    target = new PVector(0, 0); // Fuit vers le coin haut-gauche
                } else {
                    target = new PVector(pacman._cellX, pacman._cellY);
                }
            } 
            else if (_type == 4) { // CLYDE (Orange) : Bébête, direction aléatoire
                if (random(1) < 0.2) { 
                    _direction = possibleDirections.get(int(random(possibleDirections.size())));
                    _moving = true; return;
                }
            }
        } 
        // --- 3. MODE FUITE ---
        else { 
            // Cible un coin au hasard pour fuir Pac-Man
            target = new PVector(random(board._nbCellsY), random(board._nbCellsX));
        }

        // Calcul de la direction qui rapproche le plus de la cible (Distance Euclidienne)
        PVector bestDir = possibleDirections.get(0);
        float minDist = 100000;
        for (PVector d : possibleDirections) {
            float d_to_target = dist(_cellX + d.x, _cellY + d.y, target.x, target.y);
            if (d_to_target < minDist) {
                minDist = d_to_target;
                bestDir = d;
            }
        }
        _direction = bestDir;
        _moving = true;
    }
}*/

void chooseDirection(Board board) {
    if (_exitDelay > 0) return; // Ne bouge pas si le délai n'est pas expiré [cite: 144]

    PVector target = new PVector(pacman._cellX, pacman._cellY); 

    // 1. Logique de ciblage selon le type ou l'état [cite: 159]
    if (_cellX >= 9 && _cellX <= 13 && _cellY >= 9 && _cellY <= 11) {
        target = new PVector(11, 8); // Cible la sortie de la maison [cite: 159]
    } 
    else if (!isSuperMode || isEaten) {
        if (_type == 1) target = new PVector(pacman._cellX, pacman._cellY); // Blinky [cite: 160]
        else if (_type == 2) target = new PVector(pacman._cellX + pacman._direction.x * 4, pacman._cellY + pacman._direction.y * 4); // Pinky [cite: 161]
        else if (_type == 3) { // Inky [cite: 162]
            if (dist(_cellX, _cellY, pacman._cellX, pacman._cellY) < 8) target = new PVector(1, 1);
            else target = new PVector(pacman._cellX, pacman._cellY);
        }
        else if (_type == 4) { // Clyde [cite: 164]
            if (random(1) < 0.2) target = new PVector(random(board._nbCellsY), random(board._nbCellsX));
            else target = new PVector(pacman._cellX, pacman._cellY);
        }
    } 
    else {
        // Mode fuite : cible le coin opposé à Pac-Man [cite: 166]
        target = new PVector(board._nbCellsY - pacman._cellX, board._nbCellsX - pacman._cellY);
    }

    // 2. PROTECTION CRITIQUE : Limiter la cible aux dimensions du tableau
    int targetX = constrain((int)target.x, 0, board._nbCellsY - 1);
    int targetY = constrain((int)target.y, 0, board._nbCellsX - 1);

    // 3. Calcul du mouvement optimal via Dijkstra
    PVector nextStep = findDijkstra(board, targetX, targetY);
    
    if (nextStep.mag() != 0) {
        _direction = nextStep;
        _moving = true; // Active le mouvement vers la case suivante [cite: 146]
    } else {
        _moving = false; // Reste sur place si aucun chemin n'est trouvé
    }
}


PVector findDijkstra(Board board, int targetX, int targetY) {
  int rows = board._nbCellsX; // Nombre de lignes [cite: 211]
  int cols = board._nbCellsY; // Nombre de colonnes [cite: 211]
  
  // Sécurisation immédiate de la cible
  targetX = constrain(targetX, 0, cols - 1);
  targetY = constrain(targetY, 0, rows - 1);

  float[][] dist = new float[rows][cols];
  PVector[][] parent = new PVector[rows][cols];
  boolean[][] visited = new boolean[rows][cols];

  for (int i = 0; i < rows; i++) {
    for (int j = 0; j < cols; j++) {
      dist[i][j] = Float.MAX_VALUE;
      visited[i][j] = false;
    }
  }

  // Départ : position actuelle du fantôme dans la grille [cite: 141, 143]
  dist[_cellY][_cellX] = 0;

  for (int i = 0; i < rows * cols; i++) {
    int uX = -1, uY = -1;
    float minDist = Float.MAX_VALUE;

    for (int y = 0; y < rows; y++) {
      for (int x = 0; x < cols; x++) {
        if (!visited[y][x] && dist[y][x] < minDist) {
          minDist = dist[y][x];
          uX = x; uY = y;
        }
      }
    }

    if (uX == -1 || (uX == targetX && uY == targetY)) break;
    visited[uY][uX] = true;

    int[] dx = {0, 0, -1, 1};
    int[] dy = {-1, 1, 0, 0};

    for (int d = 0; d < 4; d++) {
      int vX = uX + dx[d];
      int vY = uY + dy[d];

      // Vérification des murs via Board [cite: 151, 221]
      if (vX >= 0 && vX < cols && vY >= 0 && vY < rows && 
          board.getTypeCell(vX, vY) != TypeCell.WALL && !visited[vY][vX]) {
        float alt = dist[uY][uX] + 1;
        if (alt < dist[vY][vX]) {
          dist[vY][vX] = alt;
          parent[vY][vX] = new PVector(uX, uY);
        }
      }
    }
  }

  // REMONTÉE DU CHEMIN SÉCURISÉE 
  PVector curr = new PVector(targetX, targetY);
  
  // On vérifie que la cible est atteignable (distance < MAX)
  if (dist[(int)curr.y][(int)curr.x] == Float.MAX_VALUE) return new PVector(0, 0);

  // Boucle de remontée avec vérification de nullité et de limites 
  while (curr.y >= 0 && curr.y < rows && curr.x >= 0 && curr.x < cols && 
         parent[(int)curr.y][(int)curr.x] != null) {
    
    PVector p = parent[(int)curr.y][(int)curr.x];
    
    // Si le parent de cette case est la position actuelle du fantôme, 
    // alors cette case est la prochaine direction à prendre 
    if ((int)p.x == _cellX && (int)p.y == _cellY) {
      return new PVector(curr.x - _cellX, curr.y - _cellY);
    }
    curr = p;
  }
  
  return new PVector(0, 0);
}

 void drawIt() {
   

    pushStyle();
    
    // Détermination de la couleur du corps
    if (isSuperMode && !hasBeenEatenThisCycle) {
    // Affichage bleu/blanc clignotant 
    if (superTimer < 120 && (superTimer / 10) % 2 == 0) {
            fill(255); 
        } else {
            fill(50, 50, 255);
        }
} else {
    fill(_color); // Reprend sa couleur (Rouge, Rose, etc.) et devient dangereux 
}
    
    noStroke();
    ellipse(_position.x, _position.y, _size, _size);
    
    // Dessin des yeux qui regardent dans la direction
    // On met les pupilles en rouge si le corps clignote en blanc pour le contraste
    if (isSuperMode && !isEaten && superTimer < 120 && (superTimer / 10) % 2 == 0) {
        fill(255, 0, 0); 
    } else {
        fill(255);
    }
    
    ellipse(_position.x - 4 + _direction.x*3, _position.y - 3 + _direction.y*3, 6, 6);
    ellipse(_position.x + 4 + _direction.x*3, _position.y - 3 + _direction.y*3, 6, 6);
    popStyle();
}
}
