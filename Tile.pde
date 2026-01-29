// ========== CLASS TILE ==========
// MODUL 3: Menggunakan Translation, Rotation, Scaling, Push/Pop

class Tile {
  int lane;
  float x, y;
  float w, h;
  boolean hit;
  color col;
  float glowPhase;
  float rotation; // MODUL 3 - Rotation
  float scale;    // MODUL 3 - Scaling
  
  Tile(int lane) {
    this.lane = lane;
    this.x = lane * laneWidth;
    this.y = -80;
    this.w = laneWidth - 10;
    this.h = 70;
    this.hit = false;
    this.col = neonColors[lane];
    this.glowPhase = random(TWO_PI);
    this.rotation = 0; // MODUL 3
    this.scale = 1.0;  // MODUL 3
  }
  
  void update() {
    y += gameSpeed;
    glowPhase += 0.1;
    rotation += 0.02; // MODUL 3 - Slow rotation while falling
  }
  
  void display() {
    colorMode(RGB, 255);
    
    // MODUL 3: Push Matrix
    pushMatrix();
    
    // MODUL 3: Translation
    translate(x + laneWidth/2, y);
    
    // MODUL 3: Rotation
    rotate(rotation);
    
    // MODUL 3: Scaling
    scale(scale);
    
    // Glow effect
    float glowSize = 10 + sin(glowPhase) * 5;
    for (int i = 5; i > 0; i--) {
      fill(red(col), green(col), blue(col), 30);
      noStroke();
      rect(-w/2, -h/2, w, h, 10);
    }
    
    // Main tile
    fill(col);
    stroke(255);
    strokeWeight(2);
    rect(-w/2, -h/2, w, h, 10);
    
    // Inner glow
    fill(255, 200);
    noStroke();
    rect(-w/2 + 10, -h/2 + 10, w - 20, h - 20, 5);
    
    // MODUL 3: Pop Matrix
    popMatrix();
  }
}
