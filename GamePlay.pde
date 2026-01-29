// ========== GAMEPLAY FILE ==========
// UPDATED: Added kalah sound effect when game over

void drawGame() {
  colorMode(HSB, 360, 100, 100);
  
  // Animated background
  drawThemedBackground();
  bgHue += 0.3;
  
  // Draw lanes
  for (int i = 0; i < numLanes; i++) {
    lanes[i].display();
  }
  
  // Spawn new tiles
  spawnTimer++;
  if (spawnTimer > spawnRate) {
    int randomLane = int(random(numLanes));
    tiles.add(new Tile(randomLane));
    spawnTimer = 0;
  }
  
  // Update and draw tiles
  for (int i = tiles.size() - 1; i >= 0; i--) {
    Tile t = tiles.get(i);
    t.update();
    t.display();
    
    // Check if tile passed the hit zone (missed)
    if (t.y > height - 50 && !t.hit) {
      tiles.remove(i);
      miss();
    }
  }
  
  // Update and draw particles
  for (int i = particles.size() - 1; i >= 0; i--) {
    Particle p = particles.get(i);
    p.update();
    p.display();
    if (p.isDead()) {
      particles.remove(i);
    }
  }
  
  // Draw hit zone at bottom
  colorMode(RGB, 255);
  noFill();
  stroke(255, 255, 0);
  strokeWeight(3);
  rect(0, height - 100, width, 100);
  
  // Draw UI
  drawUI();
  
  // Increase difficulty
  if (score > 0 && score % 20 == 0) {
    if (spawnRate > 30) {
      spawnRate--;
    }
    if (gameSpeed < 5) {
      gameSpeed += 0.05;
    }
  }
}

void drawGameOver() {
  colorMode(RGB, 255);
  background(0);
  
  // Flashing effect
  if (frameCount % 30 < 15) {
    fill(255, 0, 0);
  } else {
    fill(255);
  }
  
  textAlign(CENTER, CENTER);
  textSize(60);
  text("GAME OVER", width/2, height/2 - 100);
  
  fill(255);
  textSize(30);
  text("Final Score: " + score, width/2, height/2 - 20);
  text("Max Combo: " + maxCombo, width/2, height/2 + 20);
  
  textSize(24);
  fill(255, 255, 0);
  text("Press R to Restart", width/2, height/2 + 80);
  text("Press M for Menu", width/2, height/2 + 120);
}

void drawUI() {
  colorMode(RGB, 255);
  fill(255);
  textAlign(LEFT);
  textSize(24);
  
  // Score
  text("Score: " + score, 20, 40);
  
  // Combo
  if (combo > 0) {
    fill(255, 200, 0);
    text("Combo: " + combo + "x", 20, 70);
  }
  
  // Lives with heart shapes
  fill(255);
  text("Lives: ", 20, 100);
  for (int i = 0; i < lives; i++) {
    fill(255, 0, 0);
    noStroke();
    circle(90 + i * 30, 93, 20);
  }
  
  // Speed indicator
  fill(255);
  textSize(16);
  text("Speed: " + nf(gameSpeed, 1, 1), width - 120, 40);
}

// UPDATED: miss() function with kalah sound
void miss() {
  lives--;
  combo = 0;
  
  if (lives <= 0) {
    gameState = 2; // Game Over
    
    // Play kalah sound effect
    if (soundEnabled && kalahSound != null) {
      kalahSound.play();
    }
    
    // Stop background music
    if (soundEnabled && bgMusic != null) {
      bgMusic.stop();
    }
  }
  
  // Play miss sound (jika masih ada nyawa)
  if (soundEnabled && missSound != null && lives > 0) {
    missSound.play();
  }
}
