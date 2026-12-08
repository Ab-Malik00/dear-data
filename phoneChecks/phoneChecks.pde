// Dear Data 100 : Every time I check my phone
// A 24-hour clock where every pickup is a dot. Dots in the same hour
// stack outwards, so busier hours grow into longer spikes.

Table table;
ArrayList<Pickup> pickups = new ArrayList<Pickup>();   // one Pickup object per data item
IntDict perHour = new IntDict();                        // how many pickups so far in each hour

float cx, cy;   // centre of the clock

String[] types = {"Messaging", "Browsing", "Entertainment", "Travel", "Email",
                  "Music", "Social", "Photos", "Prayer", "None"};

void setup() {
  size(800, 850);
  cx = width / 2;
  cy = 420;

  table = loadTable("phone_checks.csv", "header");

  // turn every row of the CSV into a Pickup object
  for (TableRow row : table.rows()) {
    String time = row.getString("time");
    int hour = int(split(time, ':')[0]);

    perHour.increment(str(hour));
    int stack = perHour.get(str(hour)) - 1;   // 0 for the first pickup in that hour, 1 for the next...

    pickups.add(new Pickup(hour, time, row.getString("app"),
                           row.getString("app_type"), row.getString("purpose"), stack));
  }
  println("Pickups loaded: " + pickups.size());
}

void draw() {
  background(250, 248, 243);
  drawClockFace();

  for (Pickup p : pickups) {
    p.display(cx, cy);
  }

  drawTitle();
  drawLegend();

  // show details of the pickup under the mouse
  for (Pickup p : pickups) {
    if (p.isMouseOver()) {
      p.showLabel();
      break;
    }
  }
}

void drawClockFace() {
  noFill();
  stroke(225);
  for (int h = 0; h < 24; h++) {
    float angle = map(h, 0, 24, -HALF_PI, TWO_PI - HALF_PI);
    line(cx + cos(angle) * 80, cy + sin(angle) * 80,
         cx + cos(angle) * 250, cy + sin(angle) * 250);
  }
  stroke(200);
  ellipse(cx, cy, 160, 160);

  // only label the four main hours
  fill(120);
  textAlign(CENTER, CENTER);
  textSize(14);
  int[] labels = {0, 6, 12, 18};
  for (int h : labels) {
    float angle = map(h, 0, 24, -HALF_PI, TWO_PI - HALF_PI);
    text(nf(h, 2) + ":00", cx + cos(angle) * 275, cy + sin(angle) * 275);
  }

  fill(60);
  textSize(28);
  text(pickups.size(), cx, cy - 8);
  textSize(12);
  text("pickups", cx, cy + 16);
}

void drawTitle() {
  fill(40);
  textAlign(LEFT, BASELINE);
  textSize(22);
  text("Every time I check my phone", 30, 45);
  textSize(13);
  fill(110);
  text("Sunday 1 November 2026  ·  from iPhone Screen Time  ·  hover over a dot", 30, 68);
}

void drawLegend() {
  textAlign(LEFT, CENTER);
  textSize(12);
  for (int i = 0; i < types.length; i++) {
    float x = 60 + (i % 5) * 140;
    float y = 755 + (i / 5) * 28;
    noStroke();
    fill(typeColour(types[i]));
    ellipse(x, y, 12, 12);
    fill(70);
    text(types[i].equals("None") ? "No app opened" : types[i], x + 12, y);
  }
}

// returns the colour used for each type of app
color typeColour(String type) {
  if (type.equals("Messaging"))     return color(46, 160, 100);
  if (type.equals("Browsing"))      return color(66, 120, 220);
  if (type.equals("Entertainment")) return color(225, 60, 70);
  if (type.equals("Travel"))        return color(240, 165, 30);
  if (type.equals("Email"))         return color(140, 90, 200);
  if (type.equals("Music"))         return color(30, 185, 200);
  if (type.equals("Social"))        return color(225, 80, 160);
  if (type.equals("Photos"))        return color(245, 110, 30);
  if (type.equals("Prayer"))        return color(20, 110, 80);
  return color(195);                // None
}
