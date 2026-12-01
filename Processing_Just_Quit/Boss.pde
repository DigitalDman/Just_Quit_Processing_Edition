class Boss {

  // Position & movement variables
  PVector position;
  PVector velocity = new PVector(1.3, 5);
  PVector acceleration = new PVector(0.1, 0.1);
  int direction = 1;

  // Health bar variables
  int health = 10;
  PVector bar_pos = new PVector(320, 425);
  PImage health_back; // Backsprite for the healthbar
  PImage health_fill;
  PImage health_outline;
  PVector bar_size = new PVector(170, 117); // these are the dimentions I drew it at

  // Immunity Frames
  float i_frames = 0;
  float total_i_frames;

  // Spritesheet & animation variables
  PImage boss_spritesheet;
  PVector spritesheet_row_col = new PVector(0, 0); // Saving the row & collum of the sprite sheet in a PVector
  int frames_passed = 0; // Count how many animation frames have passed

  //// ATTACK VARIABLES \\\\
  int current_attack = 1; // Track what our current attack is

  // Follow attack \\
  // These are both floats cause my method of doing timers uses frameRate, which is a float
  PVector player_position = new PVector(0, 0); // For this attack we want to track the player position
  // Timer variable & timer length
  float follow_timer = 0;
  float total_follow_time;

  // Dash attack variables \\
  // Save the dash locations to the right & left
  PVector dash_positions[] = {new PVector(21, 335), new PVector(621, 335) };
  String current_side = "RIGHT";
  int current_dash = 0; // Track how many times we've dashing
  int dash_ammount = 3; // Track how many times we're dashing
  int vel_multiplier = 6;
  // Charge timer & timer length
  float dash_charge_timer;
  float total_charge_time;

  // Bullet attack variables \\
  // What our angle currently is
  //(Starts at 43 due to that being the calculated minimum)
  float current_angle = 40;

  float angle_interval = 12; // How much our angle is going to increase by
  ArrayList<Bullet> bullets = new ArrayList<Bullet>(); // Stores all our bullets
  boolean bullets_spawned = false;

  Boss(PVector pos) {
    position = pos;

    // Setting the sprite_sheet
    boss_spritesheet = loadImage("boss_spritesheet.png");

    // Setting the bossbar sprites \\
    health_outline = loadImage("Boss_Bar_Frame.png");
    health_fill = loadImage("Boss_Bar_1.png");
    health_back = loadImage("Boss_Bar_Back.png");

    // Initializeing the boss attacks
    total_follow_time = 10 * frameRate;
    follow_timer = 0;
    current_attack = 1;

    // Dash attack initialization
    total_charge_time = 0.5 * frameRate;
    dash_charge_timer = 0; // Start the timer
    
    // Reset the total immunity frames
    total_i_frames = 0.5 * frameRate;
  } // Close constructor


  void display() {
    updateBar(); // Call the update bossBar function
    
    /// ATTACK PATTERN LOGIC
    i_frames -= 1; // Decrement i-frame count
    switch (current_attack) {
      // Follow attack (1)
    case 1:
      follow_timer += 1; // Incriment timer
      //println( follow_timer / frameRate);

      // Follow the player for (however long out total time is, currently 20s)
      if (follow_timer <= total_follow_time) {
        move(player_position, velocity.copy());
      } else {
        // Reset follow timer
        follow_timer = 0;

        // Randomize dash count (between 3 & 5) & reset the dash counter
        current_dash = 0;
        dash_ammount = int( random(3, 5) );

        // Move onto attack #2
        current_attack = 2;
      } // Close follow if-else
      break; // Break from the switch

      // Dash Attack (2)
    case 2:
      // Dash when the boss hasnt finished dashing
      //*
      if (current_dash < dash_ammount) {
        dash();
      } else {
        // If we're over the dash count move over to the next attack
        // If we're over half health, just go back to the follow
        if (health > 5) {
          current_attack = 1;
        } else {
          // Confirm that our bullet attack is reset
          // Clear our bullets list & reset current angle to 40
          bullets.clear();
          current_angle = 40;
          // If we're under half health its phase 2 & we go to the bullet rain attack (3)
          current_attack = 3;
        } // Close next attack
      }// Close dash if-else*/
      break;


      // Bullet Rain (3)
    case 3:
      // Resets are already done in the function so we just want to call it
      bulletRain();
      break;
    } // close current_attack switch
  } // Close display func

  void updateBar() {
    image(health_back, bar_pos.x, bar_pos.y, bar_size.x, bar_size.y); // Fill in the back of the healthbar
    image(health_fill, bar_pos.x, bar_pos.y, bar_size.x * (health / 10.0), bar_size.y); // The actual fill of the bossbar
    image(health_outline, bar_pos.x, bar_pos.y, bar_size.x, bar_size.y); // The outline off the bossbar
  } // close updateBar func


  //// MOVE FUNCTION
  boolean move(PVector target_position, PVector vel) {
    // So! We want to take a target position because we can use this to move to set locations for every other attack
    //println(position);
    
    
    // Quick math to figure out if we should be playing dash animations or not \\
    // This resolves to a boolean, havent done anything like this before but its better than 3 lines of a single if
    boolean is_dashing = (vel.x / velocity.x == vel_multiplier); 
    int row_offset = 0;
    
    //println( frames_passed);
    // Now to figure out the row offset based off of how far we are
    if (is_dashing && frames_passed < 2){
        row_offset = 3;
    } else if (is_dashing && frames_passed > 2){
        row_offset = 4;
    } // Close row offset if
    
    // Find out what direction we want to go in
    // Using abs to make sure its the normal positions & not the flipped ones
    if (abs(target_position.x) < abs(position.x) ) {
      // For when we want to move left!
      pushMatrix();
      scale(-1, 1);
      position.x = -abs(position.x);
      newAnimation(boss_spritesheet, new PVector(32, 32), new PVector(0, 0 + row_offset), 10, position, 2);
      popMatrix();

      // Constrain boss position when flips
      position.x = constrain(position.x, -width, 0 - 15 );
    } else {
      pushMatrix();
      scale(1, 1);
      position.x = abs(position.x);
      newAnimation(boss_spritesheet, new PVector(32, 32), new PVector(0, 0  + row_offset), 10, position, 2);
      popMatrix();

      // Constrain the bosses position
      position.x = constrain(position.x, 0, width - 15 );
    } // Close left-right if

    // Boss movement
    // Move the position.x up here if its not a bullet rain
    //if (!bullet_rain){
    //position.x += vel.x;
    //} // close if bullet rain
    position.y += vel.y;
    vel.y += acceleration.y;

    //Limit the bosses y position
    position.y = constrain(position.y, 0, 340);

    //println(target_position.x - 3 + "          " + target_position.x + 3 + "          " + position.x);
    // Check if we're near our target x position (the - target_position is for when the scale is flipped)
    if (position.x > target_position.x - 5 && position.x < target_position.x + 5 ||
      position.x > -target_position.x - 5 && position.x < -target_position.x + 5) {
      //print("END");
      return true;
    } else {
      // This way the boss only tries to move if we're not around the target position during a bullet rain
      position.x += vel.x;
      return false;
    } // Close side detection if's
  } // close move func


  // Animate sprite sheet function
  // open newAnimation
  void newAnimation(PImage sprite_sheet, PVector sprite_size, PVector start_cell, int fps, PVector target_pos, int frames) {

    // takes the sprite_sheet, how big the sprites are, what cell we start at, the fps (potentially the right term?)
    // and how many frames are in the animation
    //println(target_pos);
    PVector center_pos = target_pos.copy();
    center_pos.x -= sprite_size.x / 2;
    center_pos.y -= sprite_size.y / 2;


    int collum = int(start_cell.x); // Lable what collum we're at

    // Update the frame depending on the fps variable
    if (frameCount % fps == 0) {
      //println(spritesheet_row_col);
      spritesheet_row_col.x += 1;
      
      if (spritesheet_row_col.x == frames) {
        spritesheet_row_col.x = 0;
      } // Close frame-reset
      
      frames_passed += 1; // Incriment frames passed variable
    } // Close row incrimentation

    copy(sprite_sheet,
      int( (start_cell.x + spritesheet_row_col.x) * sprite_size.x ),
      int( (start_cell.y + collum) * sprite_size.y ),
      int(sprite_size.x), int(sprite_size.y),
      int(center_pos.x), int(center_pos.y),
      int(sprite_size.x), int(sprite_size.y) );
  } // close Split Sprites func


  // Dash function for my dash attack \\
  void dash() {
    
    // This will run for the single frame that's between the charge & lunge
    // Reset it purely for the lunge animation
    if (dash_charge_timer == 0){
      frames_passed = 0;
      dash_charge_timer -= 1;
    } // Close if
    
    // DASH RIGHT LOGIC
    if (current_side == "LEFT" && dash_charge_timer <= 0 && current_side != "RIGHT" && frames_passed > 2) {
      
      // Make sure we dash right if we're on the left side & our charge time is over
      // Keep checking to see if we're at the end. The dash is at *6 x-velocity.
      if ( move(dash_positions[1], new PVector(velocity.x * 6, velocity.y) )) {
        // Tell our code we're moving onto the next dash, what side we're going to now & reset our charge timer.
        current_dash += 1;
        current_side = "RIGHT";
        dash_charge_timer = total_charge_time;
        
        // Reset our current frame for the charge up
        frames_passed = 0;
      } // Close movement if.
      
      // Decrement our timer IF we're not switching sides
    } else if (current_side != "RIGHT") {
      dash_charge_timer -= 1; // Update our charge timer to telegraph the attack
      // Flip the sprite & position since we're charging facing left
      pushMatrix();
      scale(1, 1);
      position.x = abs(position.x);
      // Animate the charge until the 1st 2 frames pass, then move over to the next animation
      newAnimation(boss_spritesheet, new PVector(32, 32), new PVector(0, 1 + int(frames_passed > 2) )
                  , 2, position, 2);
      popMatrix();
    } // Close left side & timer change if-else


    // DASH LEFT LOGIC
    if (current_side == "RIGHT" && dash_charge_timer <= 0 && current_side != "LEFT"  && frames_passed > 2) {

      // Keep checking to see if we're at the end
      if ( move(dash_positions[0], new PVector(velocity.x * vel_multiplier, velocity.y) ) ) {
        // Tell our code we're moving onto the next dash, what side we're going to now & reset our charge timer.
        current_dash += 1;
        current_side = "LEFT";
        dash_charge_timer = total_charge_time;
        
        // Reset our frames_passed to 0
        frames_passed = 0;
      } // Close movement if.
    } else if (current_side != "LEFT"){
      dash_charge_timer -= 1; // Update our charge timer to telegraph the attack
      // Reset the scale & position as we're charging to face the right
      pushMatrix();
      scale(-1, 1);
      position.x = -abs(position.x);
      // Same stuff as above
      newAnimation(boss_spritesheet, new PVector(32, 32), new PVector(0, 1 + int(frames_passed > 2 ) )
                  , 2, position, 2);
      popMatrix();
    } // Close right side & timer change if-else
    
  } // Close dash function


  // BULLET RAIN LOGIC
  void bulletRain() {
    //*
    // Move to the center x of the screen
    if ( move(new PVector(320, 335), new PVector( velocity.x * vel_multiplier, 0)) ) {

      // Jump into the air after moving around the center of the screen
      if (position.y > 50) {
        position.y -= velocity.y;

        // Close jump if
      } else {
        /////////////////////////////////////////////////////////////////////////////////////////////////////////////////
        // What happens after our boss is in the skys?

        //println("TEST");

        // Randomize the angle interval if we still need to generate the bullets
        if (current_angle <= 150) {
          //println("HI");
          angle_interval = int( random(12, 20) );
        } // Close angle_interval randomizer

        // Use a loop to spawn our bullets (using 140 to make sure it can display at any angle between 137)
        while ( current_angle <= 150 ) {

          // Generate a new bullet at our new angle
          bullets.add( new Bullet( position.copy(), current_angle ) );

          current_angle += angle_interval; // Incriment by whatever our generated angle is
        } // Close bullet spawn while


        // Check all our bullets
        for (int i = bullets.size() - 1; i >= 0; i -= 1) {
          Bullet bullet = bullets.get( i ); // Save what bullet we're looking at

          // Draw our bullets
          bullet.display();

          // Remove them if they hit the ground
          if (bullet.position.y > 350) {
            bullets.remove( bullet );

            // Once the last bullet gets removed reset the attack pattern & angle
            if (i == 0) {
              current_angle = 40;
              current_attack = 1;
            } // close final bullet check
          } // Close
        } // Close bullet for loop (initially wrote as a for each

        ///////////////////////////////////////////////////////////////////////////////////////////////////////////////
      } // Close jump else (when the boss is near the top)
    } // Close center move if */
  } // Close bullet rain function
 
 
  ////// Collision function
  void collision( PVector object_pos ){
    //println( position + "           " + object_pos );
    
    // Detect if the object is within the boss 'hitbox'
    if ( ( abs(object_pos.x) - 15 < abs(position.x) && abs(object_pos.x) + 15 > abs(position.x) ) && 
         ( object_pos.y - 15 < position.y && object_pos.y + 15 > position.y )  ){
           //println(health);
           
           // Only collide if the boss is out of i-frames
           if ( i_frames <= 0 ){
             //println("HIT");
             // Decrease the boss health & reset the i-frames 
             i_frames = total_i_frames;
             health -= 1;
           } // Close immunity frame if
           
     }// Close hitbox detection
  } // Close collision function
   
} // close player class
