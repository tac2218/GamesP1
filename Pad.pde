// landing pads

final class Pad {
  PVector position;
  float padWidth;
  float padHeight;
  
  Pad(float x, float y, float w, float h) {
    position = new PVector(x,y);
    padWidth = w;
    padHeight = h;
  }
  
  void draw() {
    stroke(255);
    strokeWeight(3);
    line(position.x, position.y, position.x + padWidth, position.y);

  }
  
}
