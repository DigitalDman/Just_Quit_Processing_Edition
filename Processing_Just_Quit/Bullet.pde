class Bullet{
  // Position Variables \\
  PVector position;
  PVector velocity = new PVector(0, 0);
  
  // We want this because we're going to be mathing out our x & y velocity with Trig
  float total_velocity = 15;
  
  // Timer variables \\
  float timer_count;
  float spawn_time;
  float transparancy;
  
  /* Open the bullet constructor
    We want our bosses position & the angle given
    This is so we can calculate the velocity vectors
    along with shifting the bullets a few pixels infront of the boss when generating*/
    
  Bullet( PVector boss_pos, float angle ){
    // Set the initial bullet position to the center of the boss
    //println(angle);
    position = new PVector(abs(boss_pos.x), boss_pos.y );
    
    // Calculate the x & y velocity vectors
    velocity.x = total_velocity * cos( radians(angle) );
    velocity.y = total_velocity * sin( radians(angle) );
    
    // Now shift so each bullet is a few pixels infront of the boss
    // Move it forward a little bit by the displacement
    position.x += 50 * cos( radians(angle) );
    position.y += 50 * sin( radians(angle) );
    
    // Initiating the timer \\
    spawn_time = 1 * frameRate;
    timer_count = 0;
    
  } // Close bullet constructor
  
  
  /// Display function \\\
  void display(){
    // incriment our timer
    timer_count += 1;
    
    // display the indicator lines while we're still fading in \\
    if (timer_count < spawn_time){
      indicatorLine();
    } else {
      // If time is up, move! \\
      position.x += velocity.x;
      position.y += velocity.y;
      
    } // Close move/indicate if
    
    // Calculate the transparancy of the circle
    transparancy = map(timer_count, 0, spawn_time, 0, 255);
    
    // Display the bullet circle
    fill(255, 0, 0, transparancy); // Fill w/ red
    circle(position.x, position.y, 10);
    
  } // close display function
  
  
  
  // Display the indicator line \\
  void indicatorLine(){
    
    strokeWeight(10); // Make a thick line
    stroke(255, 255, 0, 255 - transparancy); // make it a yellow line
    
    // Display our thick black line that will go off screen (will be burried under the grass)
    line(position.x, position.y,     position.x + velocity.x * 150, position.y + velocity.y * 150);
    
    noStroke(); // Reset our stroke
    
  } // close indicator line function
  
  
} // Close bullet class
