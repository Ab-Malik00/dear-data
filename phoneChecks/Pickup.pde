// One Pickup = one time I picked up my phone
class Pickup {

  // FIELDS: the data each pickup holds
  int hour;          // the hour it happened, 0 to 23
  String time;       // the time as written in the CSV, e.g. "09:00"
  String app;        // first app I opened
  String appType;    // e.g. Messaging, Travel
  String purpose;    // why I opened it
  int stack;         // its position within that hour (0 = first)

  float x, y;        // where it was drawn, worked out in display()

  // CONSTRUCTOR: runs once each time a new Pickup is made
  Pickup(int h, String t, String a, String type, String p, int s) {
    hour = h;
    time = t;
    app = a;
    appType = type;
    purpose = p;
    stack = s;
  }

  // works out this pickup's position on the clock and draws it
  void display(float cx, float cy) {
    float angle = map(hour + 0.5, 0, 24, -HALF_PI, TWO_PI - HALF_PI);  // middle of its hour
    float radius = 92 + stack * 11;                                     // each extra pickup sits further out
    x = cx + cos(angle) * radius;
    y = cy + sin(angle) * radius;

    noStroke();
    fill(getColour());
    ellipse(x, y, 9, 9);
  }

  // returns this pickup's colour, based on the type of app
  color getColour() {
    return typeColour(appType);
  }

  // returns true if the mouse is on this dot
  boolean isMouseOver() {
    return dist(mouseX, mouseY, x, y) < 6;
  }

  // draws a small label with this pickup's details
  void showLabel() {
    String line1 = app + "  ·  " + time;
    String line2 = purpose.equals("") ? appType : purpose;

    textSize(12);
    float w = max(textWidth(line1), textWidth(line2)) + 16;
    float bx = constrain(mouseX + 12, 0, width - w);
    float by = constrain(mouseY - 46, 0, height - 44);

    fill(30, 230);
    rect(bx, by, w, 40, 6);
    fill(255);
    textAlign(LEFT, TOP);
    text(line1, bx + 8, by + 6);
    text(line2, bx + 8, by + 22);
  }
}
