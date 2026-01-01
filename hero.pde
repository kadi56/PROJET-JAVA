class Hero {
  PVector _position;
  PVector _posOffset;
  int _cellX, _cellY;
  int _startX, _startY;
  float _size = 30;
  int _cellSize;
  float _departX;
  float _departY;
  
  PVector _direction;
  boolean _moving = false;
  PVector _nextDirection;
  float _speed = 3.0;

  Hero(Board plateau, int cellSize) {
    _position = new PVector(0,0); 
    _direction = new PVector(0,0);
    _nextDirection = new PVector(0,0);
    _cellSize = cellSize;
    _departX = plateau._position.x;
    _departY = plateau._position.y;
    _cellX = plateau._pacX;
    _cellY = plateau._pacY;
    updateposPac();
    _startX = _cellX;
    _startY = _cellY;
  }

  void setNextDirection(int x, int y) {
    if (x == -_direction.x && y == -_direction.y) {
       _direction.set(x, y);
       _nextDirection.set(x, y);
    } else {
       _nextDirection.set(x, y);
    }
  }

  void updateposPac() {
    _position.x = _departX + (_cellX * _cellSize) + (_cellSize/2);
    _position.y = _departY + (_cellY * _cellSize) + (_cellSize/2);
  }

  void update(Board board) {
    if (!_moving) {
      attemptMove(board);
    }
    if (_moving) {
      performMove(board);
    }
  }

  void attemptMove(Board board) {
    if (_nextDirection.mag() != 0 && !isWall(board, _nextDirection)) {
       _direction.set(_nextDirection);
       _moving = true;
    } else if (_direction.mag() != 0 && !isWall(board, _direction)) {
       _moving = true;
    } else {
      _moving = false;
    }
  }

  void performMove(Board board) {
  
  _position.add(PVector.mult(_direction, _speed));
  int targetGridX = _cellX + (int)_direction.x;
  int targetGridY = _cellY + (int)_direction.y;

  // Détection de la sortie du tunnel (téléportation instantanée)
  if (targetGridX < 0) {
    _cellX = board._nbCellsY - 1; // On l'envoie à la dernière colonne [cite: 110]
    updateposPac();
    return;
  } else if (targetGridX >= board._nbCellsY) {
    _cellX = 0; // On l'envoie à la première colonne [cite: 110]
    updateposPac();
    return;
  }

  // Calcul du centre de la case cible normale
  float destX = _departX + (targetGridX * _cellSize) + (_cellSize/2.0);
  float destY = _departY + (targetGridY * _cellSize) + (_cellSize/2.0);
  PVector targetPixel = new PVector(destX, destY);

  if (PVector.dist(_position, targetPixel) < _speed) {
    _position = targetPixel;
    _cellX = targetGridX;
    _cellY = targetGridY;
    checkCollection(board);
    attemptMove(board);
  }
}

  boolean isWall(Board board, PVector dir) {
    int nextX = _cellX + (int)dir.x;
    int nextY = _cellY + (int)dir.y;
    
    // Si on vise l'extérieur du tableau (le tunnel), on considère que ce n'est PAS un mur
  if (nextX < 0 || nextX >= board._nbCellsY) {
    return false; 
  }
  
  // Sécurité pour éviter le crash si Y est hors limites par erreur
  if (nextY < 0 || nextY >= board._nbCellsX) return true;
    
    return board.getTypeCell(nextX, nextY) == TypeCell.WALL;
  }

  void setDirection(int x, int y) {
    if (x == -_direction.x && y == -_direction.y) {
       _direction.set(x,y);
       _nextDirection.set(x,y);
    } else {
       _nextDirection.set(x,y);
    }
  }

  void drawIt() {
    fill(255,255,0);
    noStroke();
    ellipseMode(CENTER);
    ellipse(_position.x, _position.y, _size, _size);
  }

  void checkCollection(Board board) {
    TypeCell cell = board.getTypeCell(_cellX, _cellY);
    
    if (cell == TypeCell.DOT) {
      game.score += SCORE_DOT; // Accès au score via le chef d'orchestre
      if (soundEatFruit != null) {
          soundEatFruit.trigger();
      }
      board.setCellType(_cellX, _cellY, TypeCell.EMPTY);
    } 
    else if (cell == TypeCell.SUPER_DOT) {
      game.score += SCORE_SUPER_DOT; // Accès au score via le chef d'orchestre
      board.setCellType(_cellX, _cellY, TypeCell.EMPTY);
      
      game.isSuperMode = true; // Active le mode super dans Game
      game.superTimer = 600;   // Définit le timer dans Game
      
      // Accède à la liste des fantômes stockée dans Game
      for (Ghost g : game.ghosts) {
        g._speed = 1.0;
        g.isEaten = false;
        g.hasBeenEatenThisCycle = false;
      }
    }
}

  void respawn() {
    _cellX = _startX;
    _cellY = _startY;
    _direction.set(0,0);
    _nextDirection.set(0,0);
    _moving = false;
    updateposPac();
  }
}
