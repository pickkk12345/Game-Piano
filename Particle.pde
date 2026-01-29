// ========== CLASS PARTICLE ==========
// MODUL 6: Pseudo Point Light Effect dengan glow simulation

class Particle {
  float x, y;
  float vx, vy;
  color col;
  float life;
  float size;
  float glowIntensity; // MODUL 6 - Light effect
  
  Particle(float x, float y) {
    this.x = x;
    this.y = y;
    
    float angle = random(TWO_PI);
    float speed = random(2, 8);
    vx = cos(angle) * speed;
    vy = sin(angle) * speed;
    
    col = neonColors[int(random(4))];
    life = 255;
    size = random(5, 15);
    glowIntensity = 255; // MODUL 6 - Initial glow
  }
  
  void update() {
    x += vx;
    y += vy;
    vy += 0.2; // Gravity
    vx *= 0.98;
    life -= 6;
    glowIntensity -= 8; // MODUL 6 - Fade glow
  }
  
  void display() {
    colorMode(RGB, 255);
    
    // MODUL 6: Simulated Point Light with multiple glow layers
    // Outer glow (largest radius)
    fill(red(col), green(col), blue(col), glowIntensity * 0.1);
    noStroke();
    circle(x, y, size * 4);
    
    // Middle glow
    fill(red(col), green(col), blue(col), glowIntensity * 0.3);
    circle(x, y, size * 2.5);
    
    // Inner glow
    fill(red(col), green(col), blue(col), glowIntensity * 0.5);
    circle(x, y, size * 1.5);
    
    // Core particle
    fill(red(col), green(col), blue(col), life);
    circle(x, y, size);
    
    // Bright center (simulated light source)
    fill(255, 255, 255, glowIntensity * 0.8);
    circle(x, y, size * 0.3);
  }
  
  boolean isDead() {
    return life <= 0;
  }
}
