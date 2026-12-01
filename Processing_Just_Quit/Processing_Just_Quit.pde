import processing.sound.*;

// SOUND VARIABLES \\
// Music converted to mp3 using: https://mp3cow.net/
// Music used:  youtube.com/watch?v=kHVvmlriSaA&themeRefresh=1
SoundFile fightin_time;

// VARIABLES \\
Player player;
Boss boss;
boolean space_hit = false; // To make sure you cant hold the jump button to slam attack

void setup() {
  size(640, 512);
  imageMode(CENTER); // Set the image mode to the center as all our sprite measurements were done from the center

  // Initialize classes \\
  boss = new Boss( new PVector(100, 350) );
  player = new Player( new PVector(width/2, height/2) );
  
  // Setting up my battle music
  fightin_time = new SoundFile(this, "Fightin_Time.mp3" );
  //fightin_time.play(); // Doing this as a temp thing for now (gotta make it play while playing the game)
  //fightin_time.loop();
} // Close setup


void draw() {
  play();
} // Close draw



// All gameplay logic is in here
void play(){
  background(65, 138, 186);
  
  // Draw ground
  fill(82, 166, 93);
  rectMode(CORNERS);
  noStroke();
  rect(0, 350, width, height);
  
  // Update our player & boss displays
  player.display();
  boss.display();
  
  // Check the collision (boss hitting player)
  player.collision( boss.position.copy() );
  
  // Check if the bullets hit the player
  for ( Bullet bullet : boss.bullets ){
    player.collision( bullet.position.copy() );
  } // close bullet for loop
  
  // Check if the player slam attacks the boss
  if ( player.slam ){
    boss.collision( player.position.copy() );
  } // close slam if
  
  
  // Feed the boss the player position
  boss.player_position = player.position.copy();
  
  
} // Close play function




void keyPressed() {

  // Using a fall through switch to detect button inputs (I just like these more than else-ifs & OR's)
  switch (key) {
  case 'D':
  case 'd':
    player.right = true;
    player.left = false;
    break;

  case 'A':
  case 'a':
    player.left = true;
    player.right = false;
    break;

  case ' ':
  case '1':
    if (!space_hit) {
      player.jump_slam = true;
      space_hit = true;
      break;
    } // close if !space_hit
  } // Close key switch
} // Close keyPressed

void keyReleased() {
  // Use a switch to reset the left & right movement
  switch (key){
    case 'D':
    case 'd':
      player.right = false;
      break;
  
    case 'A':
    case 'a':
      player.left = false;
      break;
  } // close switch
  
  if (space_hit){
    space_hit = false;
  } // 
} // close key released
