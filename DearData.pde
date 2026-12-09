final int SPOTIFY = #D8323A;
final int VINYL = #FFFFFF;
final int BACKGROUND = #F5F5F5;
final int RECORD = #151515;
final int GROOVE = #3A3A3A;
final int LABEL = #BE2C2F;
final int LABEL_RING = #6E1416;
final int INK = #222222;
final int MUTED = #6B6B6B;

final float CX = 300;
final float CY = 325;
final float RECORD_RADIUS = 240;
final float LABEL_RADIUS = 72;
final float INNER_RADIUS = 80;
final float BAR_LENGTH = 150;
final float START_ANGLE = -HALF_PI;

ListeningEntry[][] listening;
PFont titleFont;
PFont bodyFont;
boolean showSongs = false;
int minutesMax = 350;
int songsMax = 150;

public void settings() {
  size(600, 720);
  smooth(8);
}

public void setup() {
  surface.setTitle("Spotify vs. Vinyl");
  titleFont = createFont("Serif", 30, true);
  bodyFont = createFont("SansSerif", 14, true);

  Table source = loadTable("listening.csv", "header");
  listening = new ListeningEntry[source.getRowCount()][2];

  int day = 0;
  for (TableRow row : source.rows()) {
    String date = row.getString("date");
    ListeningEntry spotify = new ListeningEntry(date, "Spotify",
      row.getInt("spotify_minutes"), row.getInt("spotify_songs"), SPOTIFY);
    ListeningEntry vinyl = new ListeningEntry(date, "Vinyl",
      row.getInt("vinyl_minutes"), row.getInt("vinyl_songs"), VINYL);
    listening[day][0] = spotify;
    listening[day][1] = vinyl;
    minutesMax = max(minutesMax, ceil(max(spotify.minutes, vinyl.minutes) / 50.0f) * 50);
    songsMax = max(songsMax, ceil(max(spotify.songs, vinyl.songs) / 25.0f) * 25);
    day++;
  }
}

public void draw() {
  background(BACKGROUND);
  drawRecord();

  float spacing = TWO_PI / listening.length;
  for (int day = 0; day < listening.length; day++) {
    float angle = START_ANGLE + day * spacing;
    listening[day][0].display(angle - spacing * 0.23f);
    listening[day][1].display(angle + spacing * 0.23f);
  }

  drawLabel();
  drawTitle();
  drawKey();
}

int scaleLimit() {
  return showSongs ? songsMax : minutesMax;
}

void drawRecord() {
  noStroke();
  fill(RECORD);
  circle(CX, CY, RECORD_RADIUS * 2);

  int step = showSongs ? 25 : 50;
  float grooveGap = BAR_LENGTH * step / scaleLimit();
  noFill();
  stroke(GROOVE);
  strokeWeight(1);
  for (float r = INNER_RADIUS; r < RECORD_RADIUS - 4; r += grooveGap) {
    circle(CX, CY, r * 2);
  }
}

void drawLabel() {
  noStroke();
  fill(LABEL);
  circle(CX, CY, LABEL_RADIUS * 2);
  noFill();
  stroke(LABEL_RING);
  strokeWeight(1.5f);
  circle(CX, CY, (LABEL_RADIUS - 10) * 2);
  fill(BACKGROUND);
  stroke(RECORD);
  strokeWeight(3);
  circle(CX, CY, 18);
}

void drawTitle() {
  textAlign(CENTER, BASELINE);
  fill(INK);
  textFont(titleFont);
  text("Spotify vs. Vinyl", CX, 48);
  textFont(bodyFont);
}

void drawKey() {
  float y = 605;
  textFont(bodyFont);
  textAlign(LEFT, CENTER);

  keySwatch(196, y, SPOTIFY);
  fill(INK);
  textSize(14);
  text("Spotify", 238, y - 1);
  keySwatch(327, y, VINYL);
  fill(INK);
  text("Vinyl", 369, y - 1);

  textAlign(CENTER, CENTER);
  fill(MUTED);
  textSize(13);
  text("Dates run clockwise from 12 o'clock.  Each groove = " +
    (showSongs ? "25 songs." : "50 minutes.") + "  A dot = zero.", CX, y + 32);

  fill(INK);
  textSize(14);
  text(showSongs ? "Showing: SONGS   (press M for minutes)"
                 : "Showing: MINUTES   (press S for songs)", CX, y + 66);
}

void keySwatch(float x, float y, int markColor) {
  noStroke();
  fill(RECORD);
  rect(x, y - 10, 34, 20, 5);
  stroke(markColor);
  strokeWeight(3);
  strokeCap(ROUND);
  line(x + 8, y, x + 26, y);
}

public void keyPressed() {
  if (key == 'm' || key == 'M') showSongs = false;
  if (key == 's' || key == 'S') showSongs = true;
}

class ListeningEntry {
  final String date;
  final String format;
  final int minutes;
  final int songs;
  final int markColor;

  ListeningEntry(String date, String format, int minutes, int songs, int markColor) {
    this.date = date;
    this.format = format;
    this.minutes = minutes;
    this.songs = songs;
    this.markColor = markColor;
  }

  int displayValue() {
    return showSongs ? songs : minutes;
  }

  void display(float angle) {
    int value = displayValue();
    float radius = INNER_RADIUS + BAR_LENGTH * value / scaleLimit();

    pushMatrix();
    translate(CX, CY);
    rotate(angle);
    stroke(markColor);
    strokeCap(ROUND);
    if (value == 0) {
      strokeWeight(5);
      point(INNER_RADIUS, 0);
    } else {
      strokeWeight(3);
      line(INNER_RADIUS, 0, radius, 0);
    }
    popMatrix();
  }
}
