// main sketch file


final int screen_width = 1200;
final int screen_height = 900;
final float gravity = .005;
final float thrust = .01;
final float fuelBurnRate = .1;
float fuel = 100;

Lander lander;
Pad pad1;
Pad pad2;
PImage landerSprite;


String gameState = "playing";
final float safeLandingSpeed = 1;

boolean thrustUp = false;
boolean thrustLeft = false;
boolean thrustRight = false;

float[] terrainX = {0, 100, 180, 280, 380, 500, 620, 760, 860, 980, 1080, 1200};
float[] terrainY = {850, 640, 830, 580, 840, 840, 680, 840, 840, 600, 790, 850};

void settings() {
  size(screen_width, screen_height);
}

void setup() {
  int landerInitX = screen_width / 2; // could make this random within the screen later
  int landerInitY = 50; 
  int landerWidth = 50; 
  int landerHeight = 50;
  float mass = 1;
  landerSprite = loadImage("lander.png");
 
  lander = new Lander(landerInitX, landerInitY, landerWidth, landerHeight, mass); 
  
  int pad1X = 410;
  int pad1Y = 840;
  int pad1Width = 90;
  int pad2Width = 70;
  int padHeight = 3;
  
  pad1 = new Pad(pad1X, pad1Y, pad1Width, padHeight);
  
  int pad2X = 790;
  int pad2Y = 840;
  
  pad2 = new Pad(pad2X, pad2Y, pad2Width, padHeight);
}

void draw() {
  background(0);
  stroke(255);
  strokeWeight(3);
  noFill();
  
  for (int i = 0; i < terrainX.length - 1; i++) {
    line(terrainX[i], terrainY[i], terrainX[i+1], terrainY[i+1]);
  }
  
  pad1.draw();
  pad2.draw();
  
  if (gameState.equals("playing")) {
    PVector gravityForce = new PVector(0 , gravity * lander.mass);
    lander.applyForce(gravityForce);
    
    if (thrustUp && fuel > 0) {
      PVector upThrust = new PVector(0, -thrust * lander.mass);
      lander.applyForce(upThrust);
      fuel -= fuelBurnRate;
    }
    if (thrustLeft && fuel > 0) {
      PVector leftThrust = new PVector (-thrust * lander.mass, 0);
      lander.applyForce(leftThrust);
      fuel -= fuelBurnRate;
    }
    if (thrustRight && fuel > 0) {
      PVector rightThrust = new PVector (thrust * lander.mass, 0);
      lander.applyForce(rightThrust);
      fuel -= fuelBurnRate;
    }
    
    if (fuel < 0) {
      fuel = 0;
    }
    
    lander.update();
    
    float landerLeft = lander.position.x;
    float landerRight = lander.position.x + lander.landerWidth;
    float landerBottom = lander.position.y + lander.landerHeight;
    float landerCenterX = lander.position.x + lander.landerWidth / 2;
    float terrainHeight = getTerrainHeight(landerCenterX);
    
    float padLeft = pad1.position.x;
    float padRight = pad1.position.x + pad1.padWidth;
    float padTop = pad1.position.y;
    
    float pad2Left = pad2.position.x;
    float pad2Right = pad2.position.x + pad2.padWidth;
    float pad2Top = pad2.position.y;
    
    boolean overPad1 = landerLeft >= padLeft && landerRight <= padRight;
    boolean overPad2 = landerLeft >= pad2Left && landerRight <= pad2Right;
    
    boolean touchingPad1 = landerBottom >= padTop && overPad1;
    boolean touchingPad2 = landerBottom >= pad2Top && overPad2;
    
    if (touchingPad1 || touchingPad2) {
      if (lander.velocity.y <= safeLandingSpeed) {
        gameState = "landed";
      } else {
        gameState = "crashed";
      }
      
      if (touchingPad1) {
        lander.position.y = padTop - lander.landerHeight;
      } else if (touchingPad2) {
        lander.position.y = pad2Top - lander.landerHeight;
      }
      
      lander.velocity.y = 0;
      lander.velocity.x = 0;
      
    } else if (landerBottom >= terrainHeight) {
      gameState = "crashed";
      lander.position.y = terrainHeight - lander.landerHeight;
      lander.velocity.y = 0;
      lander.velocity.x = 0;
    }
  }
    
  lander.draw();
  
  
  float hudCenterX = lander.position.x + lander.landerWidth / 2;
  float hudTerrainHeight = getTerrainHeight(hudCenterX);
  float altitude = max(0, hudTerrainHeight - (lander.position.y + lander.landerHeight));
  float horizontalSpeed = lander.velocity.x;
  float verticalSpeed = lander.velocity.y;
  
  fill(255);
  textSize(24);
  textAlign(LEFT);
  
  text("Fuel: " + nf(fuel, 0, 1), 40, 40); // add units to these all
  text("Altitude: " + nf(altitude, 0, 1), screen_width - 220, 40);
  text("H Speed: " + nf(horizontalSpeed, 0, 2), screen_width - 220, 70);
  text("V Speed: " + nf(verticalSpeed, 0, 2), screen_width - 220, 100);
  
  textSize(40);
  textAlign(CENTER);
  
  if (gameState.equals("landed")) {
    text("LANDED", screen_width / 2, screen_height/2);
  } else if (gameState.equals("crashed")) {
    text("CRASHED", screen_width / 2, screen_height/2);
  }
  
  textAlign(LEFT);
}

void keyPressed() {
  // use 'w' 'a' 'd' for boosters (top, left, right)
  if (key == 'w') {
    thrustUp = true;
  }
  if (key == 'a') {
    thrustLeft = true;
  }
  if (key == 'd') {
    thrustRight = true;
  }
}

void keyReleased() {
  if (key == 'w') {
    thrustUp = false;
  }
  if (key == 'a') {
    thrustLeft = false;
  } 
  if (key == 'd') {
    thrustRight = false;
  }
}

float getTerrainHeight(float x) {
  for (int i = 0; i < terrainX.length - 1; i++) {
    if (x >= terrainX[i] && x <= terrainX[i+1]) {
      
      float segmentWidth = terrainX[i+1] - terrainX[i];
      float t = (x - terrainX[i]) / segmentWidth;
      
      return lerp(terrainY[i], terrainY[i+1], t);
    }
  }
  return screen_height;
}
