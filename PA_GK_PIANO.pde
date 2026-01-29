// ========== PIANO TILES NEON GAME - MAIN FILE ==========
// MODIFIED: Added Ray Tracing and Directional Light for 3D text effect

import processing.sound.*;

// Game State
int gameState = 0; // 0=Menu, 1=Playing, 2=GameOver, 3=Settings
int score = 0;
int combo = 0;
int maxCombo = 0;
float gameSpeed = 2;
int lives = 3;

// Tiles
ArrayList<Tile> tiles;
int spawnTimer = 0;
int spawnRate = 60;

// Lanes (4 kolom)
int numLanes = 4;
float laneWidth;
Lane[] lanes;

// Colors - Neon theme
color[] neonColors = {
  color(255, 0, 255),   // Magenta
  color(0, 255, 255),   // Cyan
  color(255, 255, 0),   // Yellow
  color(0, 255, 0)      // Green
};

// Sound
boolean soundEnabled = false;
SoundFile hitSound;
SoundFile missSound;
SoundFile bgMusic;
SoundFile kalahSound;

// Particle effects
ArrayList<Particle> particles;

// Background animation
float bgHue = 0;

// Settings
int currentBgTheme = 0; // 0=Rainbow, 1=Cyberpunk, 2=Matrix, 3=Sunset
String[] themeNames = {"Neon Rainbow", "Cyberpunk", "Matrix", "Sunset"};

// Menu bezier curves (MODUL 2)
ArrayList<BezierShape> bezierShapes;

// Ray Tracing - Directional Light
PVector lightDirection = new PVector(-0.5, -0.8, 1);

void setup() {
  size(800, 600);
  colorMode(HSB, 360, 100, 100, 100);
  
  laneWidth = width / numLanes;
  
  // Initialize lanes
  lanes = new Lane[numLanes];
  for (int i = 0; i < numLanes; i++) {
    lanes[i] = new Lane(i);
  }
  
  tiles = new ArrayList<Tile>();
  particles = new ArrayList<Particle>();
  
  // Initialize bezier shapes for menu
  bezierShapes = new ArrayList<BezierShape>();
  for (int i = 0; i < 5; i++) {
    bezierShapes.add(new BezierShape());
  }
  
  // Normalize light direction
  lightDirection.normalize();
  
  // Load sounds
  try {
    hitSound = new SoundFile(this, "hit.mp3");
    missSound = new SoundFile(this, "miss.mp3");
    bgMusic = new SoundFile(this, "bgmusic.mp3");
    kalahSound = new SoundFile(this, "kalah.mp3");
    soundEnabled = true;
  } catch (Exception e) {
    println("Sound files not found. Playing without sound.");
    soundEnabled = false;
  }
}

void draw() {
  if (gameState == 0) {
    drawMenu();
  } else if (gameState == 1) {
    drawGame();
  } else if (gameState == 2) {
    drawGameOver();
  } else if (gameState == 3) {
    drawSettings();
  }
}

void drawMenu() {
  // Animated background based on theme
  drawThemedBackground();
  
  // Draw animated bezier shapes (MODUL 2)
  for (BezierShape bs : bezierShapes) {
    bs.update();
    bs.display();
  }
  
  // Title with glow and RAY TRACING effect
  draw3DRayTracedText("PIANO TILES", width/2, 150, 70, color(0, 100, 100));
  draw3DRayTracedText("NEON", width/2, 220, 70, color(180, 100, 100));
  
  // Play button with triangle (MODUL 1 - Triangle)
  drawPlayButton(width/2, 320);
  
  // Instructions
  colorMode(RGB, 255);
  fill(255);
  textAlign(CENTER);
  textSize(18);
  text("Controls: D - F - J - K", width/2, 420);
  
  textSize(16);
  fill(200, 200, 0);
  text("Press SPACE to Start", width/2, 490);
  text("Press S for Settings", width/2, 515);
  
  bgHue += 0.5;
  
  // Animate light direction for dynamic effect
  lightDirection.x = sin(frameCount * 0.02) * 0.5;
  lightDirection.y = -0.8;
  lightDirection.normalize();
}

// NEW: 3D Ray Traced Text with Directional Light
void draw3DRayTracedText(String txt, float x, float y, float size, color col) {
  colorMode(RGB, 255);
  textAlign(CENTER, CENTER);
  textSize(size);
  
  // Depth layers for 3D effect (simulating depth with multiple layers)
  int depthLayers = 20;
  float depthOffset = 2.5;
  
  // Calculate normal vector (perpendicular to text surface, pointing towards viewer)
  PVector surfaceNormal = new PVector(0, 0, 1);
  
  // Calculate light intensity based on angle between normal and light direction
  float dotProduct = PVector.dot(surfaceNormal, lightDirection);
  float lightIntensity = max(0, dotProduct); // Clamp to 0-1
  
  // Draw depth layers (ray traced shadow/depth)
  for (int d = depthLayers; d > 0; d--) {
    float depth = d * depthOffset;
    
    // Calculate position based on light direction (inverse for shadow)
    float offsetX = -lightDirection.x * depth;
    float offsetY = -lightDirection.y * depth;
    
    // Depth-based darkening (further = darker)
    float depthDarkness = map(d, 0, depthLayers, 0.2, 0);
    
    // Shadow color - darker at the back
    float shadowIntensity = map(d, 0, depthLayers, 50, 0);
    fill(0, 0, 0, shadowIntensity);
    text(txt, x + offsetX, y + offsetY);
  }
  
  // Ambient occlusion (subtle darkening around edges)
  for (int i = 0; i < 3; i++) {
    float aoOffset = i * 2;
    fill(0, 0, 0, 30 - i * 10);
    text(txt, x + aoOffset, y + aoOffset);
  }
  
  // Main text layers with directional lighting
  // Lit side (towards light)
  float litR = red(col) * (0.5 + lightIntensity * 0.5);
  float litG = green(col) * (0.5 + lightIntensity * 0.5);
  float litB = blue(col) * (0.5 + lightIntensity * 0.5);
  
  // Mid-layer glow
  for (int i = 8; i > 0; i--) {
    float glowAlpha = map(i, 0, 8, 0, 60);
    fill(litR, litG, litB, glowAlpha);
    text(txt, x, y);
  }
  
  // Core text with full lighting
  fill(litR * 1.2, litG * 1.2, litB * 1.2);
  text(txt, x, y);
  
  // Specular highlight (bright spot where light hits directly)
  float specularIntensity = pow(max(0, dotProduct), 32) * 255;
  if (specularIntensity > 50) {
    // Highlight on the lit side
    float highlightX = x + lightDirection.x * 5;
    float highlightY = y + lightDirection.y * 5;
    
    fill(255, 255, 255, specularIntensity * 0.8);
    text(txt, highlightX, highlightY);
  }
  
  // Rim light (edge lighting from behind)
  float rimIntensity = pow(1 - abs(dotProduct), 2) * 150;
  if (rimIntensity > 30) {
    float rimX = x - lightDirection.x * 3;
    float rimY = y - lightDirection.y * 3;
    fill(litR * 1.5, litG * 1.5, litB * 1.5, rimIntensity);
    text(txt, rimX, rimY);
  }
}

void drawPlayButton(float x, float y) {
  // Button background
  colorMode(RGB, 255);
  fill(0, 200, 255, 150);
  stroke(0, 255, 255);
  strokeWeight(3);
  rectMode(CENTER);
  rect(x, y, 200, 60, 10);
  
  // Play triangle (MODUL 1 - Triangle)
  fill(255);
  noStroke();
  triangle(x - 5, y - 20, x - 5, y + 20, x + 15, y);
  

  rectMode(CORNER);
}

void drawGlowText(String txt, float x, float y, float size, color col) {
  colorMode(RGB, 255);
  textAlign(CENTER, CENTER);
  textSize(size);
  
  // Glow effect
  for (int i = 10; i > 0; i--) {
    fill(red(col), green(col), blue(col), 20);
    text(txt, x, y);
  }
  
  // Main text
  fill(col);
  text(txt, x, y);
}

void drawThemedBackground() {
  colorMode(HSB, 360, 100, 100);
  
  switch(currentBgTheme) {
    case 0: // Rainbow
      for (int i = 0; i < height; i++) {
        float hue = (bgHue + i * 0.5) % 360;
        stroke(hue, 80, 30);
        line(0, i, width, i);
      }
      break;
    case 1: // Cyberpunk (Pink-Purple)
      for (int i = 0; i < height; i++) {
        float hue = map(sin(bgHue * 0.01 + i * 0.01), -1, 1, 280, 320);
        stroke(hue, 90, 25);
        line(0, i, width, i);
      }
      break;
    case 2: // Matrix (Green)
      for (int i = 0; i < height; i++) {
        float hue = 120;
        float brightness = map(sin(bgHue * 0.01 + i * 0.02), -1, 1, 10, 30);
        stroke(hue, 100, brightness);
        line(0, i, width, i);
      }
      break;
    case 3: // Sunset (Orange-Red)
      for (int i = 0; i < height; i++) {
        float hue = map(i, 0, height, 0, 40);
        stroke(hue, 90, 30);
        line(0, i, width, i);
      }
      break;
  }
}

void checkHit(int laneIndex) {
  boolean hitFound = false;
  
  for (int i = tiles.size() - 1; i >= 0; i--) {
    Tile t = tiles.get(i);
    if (t.lane == laneIndex && !t.hit) {
      if (t.y >= height - 150 && t.y <= height - 50) {
        t.hit = true;
        tiles.remove(i);
        hit(t.x + laneWidth/2, t.y);
        hitFound = true;
        break;
      }
    }
  }
  
  if (!hitFound) {
    miss();
  }
}

void hit(float x, float y) {
  score += (1 + combo);
  combo++;
  if (combo > maxCombo) {
    maxCombo = combo;
  }
  
  // Create particles
  for (int i = 0; i < 15; i++) {
    particles.add(new Particle(x, y));
  }
  
  if (soundEnabled && hitSound != null) {
    hitSound.play();
  }
}


void startGame() {
  gameState = 1;
  score = 0;
  combo = 0;
  maxCombo = 0;
  lives = 3;
  gameSpeed = 2;
  spawnRate = 60;
  spawnTimer = 0;
  
  tiles.clear();
  particles.clear();
  
  if (soundEnabled && bgMusic != null) {
    bgMusic.loop();
  }
}

// ========== EVENT HANDLERS ==========
void keyPressed() {
  // Menu
  if (gameState == 0) {
    if (key == ' ') {
      startGame();
    }
    if (key == 's' || key == 'S') {
      gameState = 3;
    }
  }
  
  // Playing
  else if (gameState == 1) {
    int laneIndex = -1;
    
    if (key == 'd' || key == 'D' || key == '1') laneIndex = 0;
    if (key == 'f' || key == 'F' || key == '2') laneIndex = 1;
    if (key == 'j' || key == 'J' || key == '3') laneIndex = 2;
    if (key == 'k' || key == 'K' || key == '4') laneIndex = 3;
    
    if (laneIndex != -1) {
      lanes[laneIndex].flash();
      checkHit(laneIndex);
    }
  }
  
  // Game Over
  else if (gameState == 2) {
    if (key == 'r' || key == 'R') {
      startGame();
    }
    if (key == 'm' || key == 'M') {
      gameState = 0;
    }
  }
  
  // Settings
  else if (gameState == 3 && key == ESC) {
    key = 0;
    gameState = 0;
  }
}

void mousePressed() {
  if (gameState == 3) {
    handleSettingsClick();
  }
}

// BezierShape class for menu animation (MODUL 2)
class BezierShape {
  float x1, y1, x2, y2, x3, y3, x4, y4;
  float speed;
  color col;
  float alpha;
  
  BezierShape() {
    randomize();
    col = color(random(360), 80, 80);
    alpha = random(30, 80);
  }
  
  void randomize() {
    x1 = random(width);
    y1 = random(height);
    x2 = random(width);
    y2 = random(height);
    x3 = random(width);
    y3 = random(height);
    x4 = random(width);
    y4 = random(height);
    speed = random(0.5, 2);
  }
  
  void update() {
    x1 += random(-speed, speed);
    y1 += random(-speed, speed);
    x4 += random(-speed, speed);
    y4 += random(-speed, speed);
    
    x1 = constrain(x1, 0, width);
    y1 = constrain(y1, 0, height);
    x4 = constrain(x4, 0, width);
    y4 = constrain(y4, 0, height);
  }
  
  void display() {
    colorMode(HSB, 360, 100, 100);
    noFill();
    stroke(hue(col), saturation(col), brightness(col), alpha);
    strokeWeight(3);
    bezier(x1, y1, x2, y2, x3, y3, x4, y4);
  }
}
