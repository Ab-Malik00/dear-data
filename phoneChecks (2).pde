// Dear Data 100 : Every time I check my phone
// Part 1 progress sketch – loads my phone check log and plots each check

Table checks;
StringList dates = new StringList();          // each unique day I've recorded
IntDict perHour = new IntDict();              // how many checks share each date+hour

void setup() {
  size(1000, 500);
  checks = loadTable("phone_checks.csv", "header");

  for (TableRow row : checks.rows()) {
    String d = row.getString("date");
    if (!dates.hasValue(d)) dates.append(d);
    perHour.increment(hourKey(row));
  }

  println("Phone checks recorded so far: " + checks.getRowCount());
  println("Average time per check (mins): " + nf(averageDuration(), 0, 1));
  println("Checks where I opened WhatsApp first: " + countByApp("WhatsApp"));
  noLoop();
}

void draw() {
  background(245);
  fill(30);
  textSize(22);
  text("Every time I check my phone", 40, 40);
  textSize(14);
  text(checks.getRowCount() + " checks over " + dates.size() + " day(s)", 40, 62);

  if (checks.getRowCount() == 0) {
    text("No checks recorded yet – add rows to data/phone_checks.csv", 40, height / 2);
    return;
  }

  float left = 140, right = width - 40;
  float hourWidth = (right - left) / 24.0;

  // time-of-day axis
  stroke(180);
  line(left, height - 50, right, height - 50);
  fill(100);
  for (int h = 0; h <= 24; h += 3) {
    float x = map(h, 0, 24, left, right);
    text(nf(h, 2) + ":00", x - 18, height - 30);
  }

  IntDict placed = new IntDict();   // how many checks already drawn in each hour
  for (TableRow row : checks.rows()) {
    int dayIndex = dates.index(row.getString("date"));
    float y = map(dayIndex, 0, max(1, dates.size() - 1), 130, height - 100);

    float x;
    if (row.getString("time_precision").equals("hour")) {
      // Screen Time only gives the hour, so spread that hour's checks evenly across it
      String key = hourKey(row);
      int n = perHour.get(key);
      int i = placed.hasKey(key) ? placed.get(key) : 0;
      placed.set(key, i + 1);
      x = left + int(timeToHours(row.getString("time"))) * hourWidth + (i + 0.5) / n * hourWidth;
    } else {
      x = map(timeToHours(row.getString("time")), 0, 24, left, right);
    }

    float mins = row.getFloat("duration_mins");
    float size = Float.isNaN(mins) ? 8 : constrain(mins * 4, 6, 50);

    noStroke();
    fill(colourForType(row.getString("app_type")), 200);
    ellipse(x, y, size, size);
  }

  fill(80);
  for (int i = 0; i < dates.size(); i++) {
    float y = map(i, 0, max(1, dates.size() - 1), 130, height - 100);
    text(dates.get(i), 40, y + 5);
  }
}

// Returns the average minutes per check, ignoring checks with no duration recorded
float averageDuration() {
  float total = 0;
  int count = 0;
  for (TableRow row : checks.rows()) {
    float mins = row.getFloat("duration_mins");
    if (!Float.isNaN(mins)) {
      total += mins;
      count++;
    }
  }
  if (count == 0) return 0;
  return total / count;
}

// Returns how many checks opened the given app first, e.g. "TikTok"
int countByApp(String app) {
  int count = 0;
  for (TableRow row : checks.rows()) {
    if (row.getString("app").equals(app)) count++;
  }
  return count;
}

// Converts "HH:MM" into hours as a decimal, e.g. "13:30" -> 13.5
float timeToHours(String t) {
  String[] parts = split(t, ':');
  return int(parts[0]) + int(parts[1]) / 60.0;
}

// Groups checks by date and hour, e.g. "01/11/2026-18"
String hourKey(TableRow row) {
  return row.getString("date") + "-" + int(timeToHours(row.getString("time")));
}

// Returns a colour for each kind of app
color colourForType(String type) {
  if (type.equals("Messaging"))     return color(70, 170, 110);
  if (type.equals("Social"))        return color(230, 80, 140);
  if (type.equals("Entertainment")) return color(230, 80, 70);
  if (type.equals("Browsing"))      return color(90, 140, 220);
  if (type.equals("Travel"))        return color(240, 170, 50);
  if (type.equals("Email"))         return color(150, 100, 200);
  if (type.equals("Music"))         return color(40, 190, 200);
  if (type.equals("Photos"))        return color(250, 120, 30);
  if (type.equals("Prayer"))        return color(30, 120, 80);
  return color(190);   // None: picked up without opening an app
}
