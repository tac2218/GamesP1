// lander class

final class Lander {
  PVector position; 
  PVector velocity;
  PVector accumulatedForce;
  float landerWidth;
  float landerHeight;
  float mass;
  float angle;

  Lander(float x, float y, float w, float h, float m) {
    position = new PVector(x, y);
    accumulatedForce = new PVector(0,0);
    velocity = new PVector(0,0);
    landerWidth = w;
    landerHeight = h;
    mass = m;
    angle = 0;
  }
  
  void update() {
    PVector acceleration = accumulatedForce.copy();
    acceleration.div(mass);
    
    velocity.add(acceleration);
    position.add(velocity);
    
    accumulatedForce.set(0,0);
  }
  
  void draw() {
    if (landerSprite != null) {
      image(landerSprite, position.x, position.y, landerWidth, landerHeight);
    } else {
      fill(255);
      rect(position.x, position.y, landerWidth, landerHeight);
    }
    
    if (thrustUp && fuel > 0 && gameState.equals("playing")) {
      fill(255, 140, 0);
      noStroke();
      triangle(
        lander.position.x + landerWidth * 0.25,
        position.y + landerHeight,
        position.x + landerWidth * 0.75,
        position.y + landerHeight,
        position.x + landerWidth * 0.5,
        position.y + landerHeight + 20
      );
    }
  }
  
  void applyForce(PVector force) {
    accumulatedForce.add(force);
  }
   
}
