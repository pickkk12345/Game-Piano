// ========== CLASS LANE ==========

class Lane {
  int index;
  float x;
  float flashAlpha;
  color col;
  
  Lane(int index) {
    this.index = index;
    this.x = index * laneWidth;
    this.flashAlpha = 0;
    this.col = neonColors[index];
  }
  
  void display() {
    colorMode(RGB, 255);
    
    // Lane border with neon glow
    stroke(red(col), green(col), blue(col), 100);
    strokeWeight(2);
    noFill();
    rect(x, 0, laneWidth, height);
    
    // Flash effect when key pressed
    if (flashAlpha > 0) {
      fill(red(col), green(col), blue(col), flashAlpha);
      noStroke();
      rect(x, 0, laneWidth, height);
      flashAlpha -= 10;
    }
    
    // Lane number at bottom
    fill(255);
    textAlign(CENTER);
    textSize(20);
    String[] keys = {"D/1", "F/2", "J/3", "K/4"};
    text(keys[index], x + laneWidth/2, height - 20);
  }
  
  void flash() {
    flashAlpha = 100;
  }
}
