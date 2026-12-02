import processing.sound.*;

// SOUND VARIABLES \\
/* Music converted to mp3 using: https://mp3cow.net/
   Fightin' Time:  youtube.com/watch?v=kHVvmlriSaA&themeRefresh=1 
   Title Music (Triumph): https://www.youtube.com/watch?v=_agTnTURLqM */
SoundFile fightin_time;
SoundFile title_music;

// VARIABLES \\
Player player;
Boss boss;
boolean space_hit = false; // To make sure you cant hold the jump button to slam attack


// Title Screen variable \\
PImage title_screen;
boolean game_over = true;
String winner = "";

// Winner display timer \\
float end_game_timer = 0;
float total_end_time;

// Control scheme display (can switch between cabinet & computer versions)\\
boolean arcade_cabinet = false;
String move_control;
String jump_control;

void setup() {
  size(640, 512);
  imageMode(CENTER); // Set the image mode to the center as all our sprite measurements were done from the center

  // Initialize classes \\
  boss = new Boss( new PVector(width - 20, 350) );
  player = new Player( new PVector(20, height/2) );

  // Setting up my battle music
  fightin_time = new SoundFile(this, "Fightin_Time.mp3" );
  title_music = new SoundFile(this, "Title_Music.mp3" );
  
  // Play the title music when we start
  title_music.play(); 
  title_music.loop();

  // Initalize the title screen & game_over variables
  title_screen = loadImage("title.png");
  total_end_time = 1 * frameRate;
  end_game_timer = total_end_time;
  game_over = true;
  
  
  // Set the control scheme (just for the displays)
  if (arcade_cabinet){
    move_control = "Joystick";
    jump_control = "Button 1";
  } else {
    move_control = "A & D";
    jump_control = "Space";
  } // Close control scheme setting
  
} // Close setup


void draw() {
  // Show the title screen if its game_over/start
  if (game_over && end_game_timer >= total_end_time) {
    title();
    
    // Set the title music when we're on the title screen
    if (!title_music.isPlaying() ){
      title_music.play();
      title_music.loop();
      fightin_time.stop(); // Stop the battle music
  } // Close music if
    
    
  } else {
    // And if its not game_over play the game
    play();
  } // Close game_state if
} // Close draw


// Display all the title_screen info
void title() {
  // Display the title screen
  image( title_screen, width/2, height/2, width, height);

  // Show the control scheme (concatinate the control scheme)\\
  words( "CONTROLS", width/2, 200, 50);
  words( move_control + " - Move", width/2, 250, 20);
  words( jump_control + " (ground) - Jump", width/2, 270, 20);
  words( jump_control + " (air) - Slam Attack", width/2, 290, 20);

  // Show how to start \\
  words( "Press " + jump_control + " to Start", width/2, 350, 30);
  
  // Lable who the player & how to damage
  words("Player", 110, 175, 20);
  words("SLAM!", 80, 300, 20);
  
  
} // close title function



// All gameplay logic is in here
void play() {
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
  for ( Bullet bullet : boss.bullets ) {
    player.collision( bullet.position.copy() );
  } // close bullet for loop

  // Check if the player slam attacks the boss
  if ( player.slam ) {
    boss.collision( player.position.copy() );
  } // close slam if


  // Feed the boss the player position
  boss.player_position = player.position.copy();
  
  // Check the game_over states
  // If the boss dies, say the players the winner
  rectMode(CORNERS);
  if (boss.health <= 0){
    // Set the variables \\
    game_over = true;
    winner = "You";
    player.health = 5; // Make sure the player CANT die on this screen
    
    // Fill the screen w/ the player colours
    fill(22, 204, 180);
    rect(0,0, width, height);
  }else if (player.health <= 0){
    // Set the variables \\
    game_over = true;
    winner = "Boss";
    boss.health = 5; // Make sure the boss CANT die on this screen
    
    // Fill the screen w/ the player colours
    fill(205, 71, 87);
    rect(0,0, width, height);
  } else {
    game_over = false;
  } // close game_over_conditions
  
  // Display the game_over text for 1 second
  if (game_over && end_game_timer < total_end_time){
    end_game_timer += 1;
    // Display who won
    words(winner +" win!", width/2, height/2, 50);
  } // close game_over logic
  
} // Close play function




void keyPressed() {

  // Using a fall through switch to detect button inputs (I just like these more than else-ifs & OR's)
  // Only allow these inputs if its not game_over
  if (!game_over) {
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
  } else {
    // If its game over & you hit space, start the game
    if (key == ' ' || key == '1') {
      restart();
    } // close start button
  } // close if game_over
} // Close keyPressed



void keyReleased() {
  // Use a switch to reset the left & right movement
  switch (key) {
  case 'D':
  case 'd':
    player.right = false;
    break;

  case 'A':
  case 'a':
    player.left = false;
    break;
  } // close switch

  if (space_hit) {
    space_hit = false;
  } //
} // close key released


// Technacly, this isnt the text function! I only call text() once!
void words(String text, float x, float y, float size) {
  // Reset the text colour to white
  fill(255);
  
  // Center the text & set font size
  textAlign(CENTER);
  textSize(size);

  text( text, x, y);
} // close words function



// Restart function \\
void restart() {
  // Reset all the variables
  game_over = false;
  space_hit = false; // To make sure you cant hold the jump button to slam attack
  winner = "";
  end_game_timer = 0;
  total_end_time = 1 * frameRate;
  
  // Quite literally just creating new objects here
  boss = new Boss( new PVector(100, 350) );
  player = new Player( new PVector(width - 100, 350) );
  
  // Change the music to fightin_time when we start the fight
  if (!fightin_time.isPlaying() ){
    fightin_time.play();
    fightin_time.loop();
    title_music.stop(); // Stop the title music
  } // Close music if

} // close restart function
