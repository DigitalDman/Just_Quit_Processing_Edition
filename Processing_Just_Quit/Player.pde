class Player {
  
  // Position & movement variables
  PVector position;
  PVector velocity = new PVector(2, 5);
  boolean left = false;
  boolean right = false;
  boolean jump_slam = false;
  boolean slam = false;
  int ground_limit = 340; // Ground is drawn at 315
  float grav_acceleration = 0.1; // This is our gravitational acceleration to start pulling our player down to the ground
  int jump_velocity = -4;

  // Cooldown & I frames \\
  float i_frames = 0;
  float total_i_frames;

  float cooldown = 0;
  float cooldown_length;

  // Clock variables
  float arc_start = -90;
  float arc_end = 270;
  PVector clock_position = new PVector(32, 70);
  float clock_radius = 25;

  // Spritesheet variables
  PImage player_spritesheet;
  PVector spritesheet_row_col = new PVector(0, 0); // Saving the row & collum of the sprite sheet in a PVector
  PImage slam_icon; // To help show your slams ready
  
  // Health
  int health = 5;
  PImage heart;

  Player(PVector pos) {
    position = pos; // set player position

    // initialize variables
    total_i_frames = 0.6 * frameRate; // So we have 0.3 seconds of I frames
    cooldown_length = 5 * frameRate;
    cooldown = cooldown_length;
  
    // Initialize sprites/images  
    player_spritesheet = loadImage("Player_Animations.png");
    heart = loadImage("Player_Heart.png");
    slam_icon = loadImage("Slam_Icon.png");
  } // Close constructor


  void display() {
    move();
    
    // Decrement the immunity frames
    i_frames -= 1;

    // Display the timer \\
    fill(0);
    circle(clock_position.x, clock_position.y, clock_radius + 2); // Circle & rect to actually look like a clock
    rectMode(CENTER);
    rect(clock_position.x, clock_position.y - (clock_radius / 2), 10, 10); // Draw the rect

    fill(255);
    cooldown -= 1; // Increase time by 1 per frame
    arc_start = map(cooldown, cooldown_length, 0, -90, 270 ); // Mapping its angle between -90 & 270 to hope it will 'fill'
    arc(clock_position.x, clock_position.y, clock_radius, clock_radius, radians(arc_start), radians(arc_end) ); // Draw the circle arc
    
    
    /// Display health \\\
    // Lets use a for loop for this
    for (int i = 0; i < health; i += 1){
      image( heart, 32 + (32 * i), 32, 32, 32 ); // Scaleing down to 32x32 since 64x64 is way too big for what I want
    } // close hp for loop
    
    // Display the slam icon when the cooldowns out
    if (cooldown <= 0){
      image( slam_icon, clock_position.x + (clock_radius * 1.5), clock_position.y, 32, 32);
    } // close slam icon display
    
  } // close display func



  void move() {
    // Used the processing documentation on scale() and pushMatrix() to understand these
    /// Left & right movement
    if (right){
      position.x += velocity.x; // Aaand we move!
      
      // Resets sprite scale
      pushMatrix();
      scale(1, 1);
      position.x = abs(position.x); // Makes sure that the position is reset
      newAnimation(player_spritesheet, new PVector(30,30), new PVector(0,0), 10, position, 2); // Animate out player sprite right
      popMatrix();
      
    } else if (left){
      position.x += velocity.x; // Since we flip the scale later on we're still technacly moving 'right'
      // Flips sprite when your moving left 
      
      pushMatrix();
      scale(-1, 1);
      position.x = -abs(position.x);
      newAnimation(player_spritesheet, new PVector(30,30), new PVector(0,0), 10, position, 2); // Animate out player sprite right
      popMatrix(); // */
      
      //println(position.x);
    } else {
      scale(1, 1);
      position.x = abs(position.x);
      newAnimation(player_spritesheet, new PVector(30,30), new PVector(0,0), 100000, position, 2); // Animate out player sprite right
      // Yea so the 100000 thing is 
    }// close animation if's */
   
    //println("");
    /// Jumping & Slamming \\\
    //detect if the button was pressed or not
    if (jump_slam){
      
      // Detect if the players grounded
      if (position.y >= ground_limit){
          // Sets the player y velocity to their jump velocity, launching them into the air
          velocity.y = jump_velocity; 
          
          
      } else if (cooldown <= 0 && position.y < ground_limit){
        /* If you can slam:
           Increase your gravitational acceleration
           reset the slam cooldown
           Start up the i-frames
           Set the slam variable to true
        */
        grav_acceleration *= 50;
        cooldown = cooldown_length;
        i_frames = total_i_frames;
        slam = true;
      } // Close slam attack if
      
      jump_slam = false; // Reset this variable just after hitting the button
      
    } // close if jump_slam
    
    // Reset your gravitational acceleration if your grounded
    if (position.y == ground_limit){
      grav_acceleration = 0.1;
      
      // We also want to say we're no longer doing a slam attack
      slam = false;
    } // Close gravity reset
    
    // Gravity
    position.y += velocity.y; // Pull the player down (or shoot em up depending on if you jump or not)
    velocity.y += grav_acceleration; // And this is where we pull down the player
    
    
    // Limits
    position.y = constrain(position.y, 0, ground_limit);
    
    //*
    if (right){
      position.x = constrain(position.x, 0, width - 15 ); // -30 & +30 since our sprites are 30x30
      //println("RIGHT");
    } else if (left) {
      position.x = constrain(position.x, -width, 0 - 15 ); 
      //println("LEFT");
    } // Close x-limit sets */
    
    //println(position.x);
  } // Close move func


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
    } // Close row incrimentation

    copy(sprite_sheet,
      int( (start_cell.x + spritesheet_row_col.x) * sprite_size.x ),
      int( (start_cell.y + collum) * sprite_size.y ),
      int(sprite_size.x), int(sprite_size.y),
      int(center_pos.x), int(center_pos.y),
      int(sprite_size.x), int(sprite_size.y) );
    
  } // close Split Sprites func
  
  
  ////// Collision function
  void collision( PVector object_pos ){
    
    // Detect if the object is within the players 'hitbox'
    if ( ( abs(object_pos.x) - 15 < position.x && abs(object_pos.x) + 15 > position.x) && 
         ( object_pos.y - 15 < position.y && object_pos.y + 15 > position.y)  ){
           
           //println("HELLO");
           
           // Only collide if the player is out of i-frames
           if ( i_frames <= 0 ){
             // Decrease the players health & reset the i-frames 
             health -= 1;
             i_frames = total_i_frames;
             
           } // Close immunity frame if
           
     }// Close hitbox detection
  } // Close collision function
  
} // close player class
