// ========== SETTINGS FILE ==========

void drawSettings() {
  colorMode(RGB, 255);
  background(20, 20, 40);
  
  // Title
  fill(255);
  textAlign(CENTER);
  textSize(48);
  text("SETTINGS", width/2, 80);
  
  // Sound toggle section
  textSize(28);
  fill(200, 200, 255);
  text("Sound", width/2, 160);
  
  // Sound toggle button
  drawToggleButton(width/2 - 50, 190, soundEnabled);
  fill(255);
  textSize(20);
  textAlign(CENTER);
  text(soundEnabled ? "ON" : "OFF", width/2 + 50, 210);
  
  // Background theme section
  fill(200, 200, 255);
  textSize(28);
  textAlign(CENTER);
  text("Background Theme", width/2, 280);
  
  // Theme buttons
  for (int i = 0; i < themeNames.length; i++) {
    drawThemeButton(width/2 - 150, 320 + i * 50, i);
  }
  
  // Back button
  fill(255, 100, 100);
  stroke(255);
  strokeWeight(2);
  rectMode(CENTER);
  rect(width/2, 550, 200, 50, 10);
  fill(255);
  textAlign(CENTER, CENTER);
  textSize(24);
  text("BACK (ESC)", width/2, 550);
  rectMode(CORNER);
  
}

void drawToggleButton(float x, float y, boolean state) {
  // Toggle background
  if (state) {
    fill(0, 200, 100);
  } else {
    fill(100, 100, 100);
  }
  stroke(255);
  strokeWeight(2);
  rect(x, y, 80, 40, 20);
  
  // Toggle circle
  fill(255);
  noStroke();
  if (state) {
    circle(x + 60, y + 20, 30);
  } else {
    circle(x + 20, y + 20, 30);
  }
}

void drawThemeButton(float x, float y, int themeIndex) {
  // Button background
  if (currentBgTheme == themeIndex) {
    fill(100, 150, 255);
    stroke(255, 255, 0);
    strokeWeight(3);
  } else {
    fill(60, 60, 100);
    stroke(150);
    strokeWeight(2);
  }
  rect(x, y, 300, 40, 5);
  
  // Theme name
  fill(255);
  textAlign(LEFT, CENTER);
  textSize(20);
  text(themeNames[themeIndex], x + 15, y + 20);
  
  // Color preview
  drawThemePreview(x + 250, y + 10, themeIndex);
}

void drawThemePreview(float x, float y, int themeIndex) {
  noStroke();
  switch(themeIndex) {
    case 0: // Rainbow
      fill(255, 0, 255);
      rect(x, y, 10, 20);
      fill(0, 255, 255);
      rect(x + 10, y, 10, 20);
      fill(255, 255, 0);
      rect(x + 20, y, 10, 20);
      break;
    case 1: // Cyberpunk
      fill(255, 0, 150);
      rect(x, y, 15, 20);
      fill(150, 0, 255);
      rect(x + 15, y, 15, 20);
      break;
    case 2: // Matrix
      fill(0, 255, 0);
      rect(x, y, 30, 20);
      break;
    case 3: // Sunset
      fill(255, 100, 0);
      rect(x, y, 15, 20);
      fill(255, 0, 50);
      rect(x + 15, y, 15, 20);
      break;
  }
}

void handleSettingsClick() {
  // Check sound toggle
  if (mouseX > width/2 - 50 && mouseX < width/2 + 30 &&
      mouseY > 190 && mouseY < 230) {
    soundEnabled = !soundEnabled;
    
    // Stop background music jika di-mute
    if (!soundEnabled && bgMusic != null && bgMusic.isPlaying()) {
      bgMusic.stop();
    }
  }
  
  // Check theme buttons
  for (int i = 0; i < themeNames.length; i++) {
    if (mouseX > width/2 - 150 && mouseX < width/2 + 150 &&
        mouseY > 320 + i * 50 && mouseY < 360 + i * 50) {
      currentBgTheme = i;
    }
  }
  
  // Check back button
  if (mouseX > width/2 - 100 && mouseX < width/2 + 100 &&
      mouseY > 525 && mouseY < 575) {
    gameState = 0;
  }
}
