import java.util.ArrayList;
import java.util.Collections;

//these are variables you should probably leave alone
int index = 0; //starts at zero-ith trial
float border = 0; //some padding from the sides of window, set later
int trialCount = 10; //WILL BE MODIFIED FOR THE BAKEOFF
 //this will be set higher for the bakeoff
int trialIndex = 0; //what trial are we on
int errorCount = 0;  //used to keep track of errors
float errorPenalty = 1.0f; //for every error, add this value to mean time
int startTime = 0; // time starts when the first click is captured
int finishTime = 0; //records the time of the final click
boolean userDone = false; //is the user done

// drag
boolean dragging = false;
float dragOffsetX = 0;
float dragOffsetY = 0;
float anchorX = 0;
float anchorY = 0;

// hover for rotate/resize
int hoveredCorner = -1; // -1 = none, 0 = top-left, 1 = top-right, 2 = bottom-right, 3 = bottom-left
int draggingCorner = -1;
float cornerHandleSize;

final int screenPPI = 72; //what is the DPI of the screen you are using
//you can test this by drawing a 72x72 pixel rectangle in code, and then confirming with a ruler it is 1x1 inch. 

//These variables are for my example design. Your input code should modify/replace these!
float logoX = 500;
float logoY = 500;
float logoZ = 50f;
float logoRotation = 0;

private class Destination
{
  float x = 0;
  float y = 0;
  float rotation = 0;
  float z = 0;
}

ArrayList<Destination> destinations = new ArrayList<Destination>();

void setup() {
  size(1000, 800);  
  rectMode(CENTER);
  textFont(createFont("Arial", inchToPix(.3f))); //sets the font to Arial that is 0.3" tall
  textAlign(CENTER);
  rectMode(CENTER); //draw rectangles not from upper left, but from the center outwards
  
  //don't change this! 
  border = inchToPix(2f); //padding of 1.0 inches

  cornerHandleSize = inchToPix(0.15f);  

  println("creating "+trialCount + " targets");
  for (int i=0; i<trialCount; i++) //don't change this! 
  {
    Destination d = new Destination();
    d.x = random(border, width-border); //set a random x with some padding
    d.y = random(border, height-border); //set a random y with some padding
    d.rotation = random(0, 360); //random rotation between 0 and 360
    int j = (int)random(20);
    d.z = ((j%12)+1)*inchToPix(.25f); //increasing size from .25 up to 3.0" 
    destinations.add(d);
    println("created target with " + d.x + "," + d.y + "," + d.rotation + "," + d.z);
  }

  Collections.shuffle(destinations); // randomize the order of the button; don't change this.
}



void draw() {

  background(40); //background is dark grey
  fill(200);
  noStroke();
  
  //Test square in the top left corner. Should be 1 x 1 inch
  //rect(inchToPix(0.5), inchToPix(0.5), inchToPix(1), inchToPix(1));

  //shouldn't really modify this printout code unless there is a really good reason to
  if (userDone)
  {
    text("User completed " + trialCount + " trials", width/2, inchToPix(.4f));
    text("User had " + errorCount + " error(s)", width/2, inchToPix(.4f)*2);
    text("User took " + (finishTime-startTime)/1000f/trialCount + " sec per destination", width/2, inchToPix(.4f)*3);
    text("User took " + ((finishTime-startTime)/1000f/trialCount+(errorCount*errorPenalty)) + " sec per destination inc. penalty", width/2, inchToPix(.4f)*4);
    return;
  }

  //===========DRAW DESTINATION SQUARES=================
  for (int i=trialIndex; i<trialCount; i++) // reduces over time
  {
    pushMatrix();
    Destination d = destinations.get(i); //get destination trial
    translate(d.x, d.y); //center the drawing coordinates to the center of the destination trial
    
    rotate(radians(d.rotation)); //rotate around the origin of the Ddestination trial
    noFill();
    strokeWeight(3f);
    if (trialIndex==i)
      stroke(255, 0, 0, 192); //set color to semi translucent
    else
      stroke(128, 128, 128, 128); //set color to semi translucent
    rect(0, 0, d.z, d.z);
    popMatrix();
  }

  //===========DRAW LOGO SQUARE=================
  pushMatrix();
  translate(logoX, logoY); //translate draw center to the center oft he logo square
  rotate(radians(logoRotation)); //rotate using the logo square as the origin
  noStroke();
  fill(60, 60, 192, 192);
  rect(0, 0, logoZ, logoZ);
  popMatrix();

  //=========DRAGGING INPUT ==================
  if (draggingCorner != -1)
  {
    // Calculate the vector from anchor (opposite corner) to mouse (dragged corner)
    float dx = mouseX - anchorX;
    float dy = mouseY - anchorY;
    
    // The diagonal distance is the distance from anchor to mouse
    float diagonalDist = dist(mouseX, mouseY, anchorX, anchorY);
    
    // The side length of the square is diagonal / sqrt(2)
    logoZ = constrain(diagonalDist / sqrt(2), .01, inchToPix(4f));
    
    // The center of the square is at the midpoint between the two opposite corners
    logoX = (anchorX + mouseX) / 2;
    logoY = (anchorY + mouseY) / 2;
    
    // Calculate rotation based on which corner we're dragging
    // The angle from anchor to mouse tells us the diagonal direction
    float diagonalAngle = degrees(atan2(dy, dx));
    
    // Each corner is at a specific angle relative to the square's rotation
    // Corner 0 (top-left): -135° from rotation
    // Corner 1 (top-right): -45° from rotation  
    // Corner 2 (bottom-right): 45° from rotation
    // Corner 3 (bottom-left): 135° from rotation
    float cornerOffset = -135 + draggingCorner * 90;
    logoRotation = diagonalAngle - cornerOffset;
  }
  else if (dragging)
  {
    logoX = mouseX + dragOffsetX;
    logoY = mouseY + dragOffsetY;
  }
  
  // Check which corner is hovered
  hoveredCorner = -1;
  if (!dragging && draggingCorner == -1)
  {
    for (int i = 0; i < 4; i++)
    {
      float cornerAngle = radians(logoRotation + 45 + i * 90);
      float cornerX = logoX + cos(cornerAngle) * logoZ / sqrt(2);
      float cornerY = logoY + sin(cornerAngle) * logoZ / sqrt(2);
      if (dist(mouseX, mouseY, cornerX, cornerY) < cornerHandleSize)
      {
        hoveredCorner = i;
        break;
      }
    }
  }
  
  // Draw corner handles when hovering over square
  if (hoveredCorner != -1 || draggingCorner != -1)
  {
    pushMatrix();
    translate(logoX, logoY);
    rotate(radians(logoRotation));
    fill(255, 255, 0);
    noStroke();
    for (int i = 0; i < 4; i++)
    {
      float cx = (i % 2 == 0 ? -1 : 1) * logoZ / 2;
      float cy = (i < 2 ? -1 : 1) * logoZ / 2;
      ellipse(cx, cy, cornerHandleSize, cornerHandleSize);
    }
    popMatrix();
  }

  //===========DRAW EXAMPLE CONTROLS=================
  fill(255);
  //scaffoldControlLogic(); //you are going to want to replace this!
  text("Trial " + (trialIndex+1) + " of " +trialCount, width/2, inchToPix(.8f));
}

//my example design for control, which is terrible
void scaffoldControlLogic()
{
  //upper left corner, rotate counterclockwise
  text("CCW", inchToPix(.4f), inchToPix(.4f));
  if (mousePressed && dist(0, 0, mouseX, mouseY)<inchToPix(.8f))
    logoRotation--;

  //upper right corner, rotate clockwise
  text("CW", width-inchToPix(.4f), inchToPix(.4f));
  if (mousePressed && dist(width, 0, mouseX, mouseY)<inchToPix(.8f))
    logoRotation++;

  //lower left corner, decrease Z
  text("-", inchToPix(.4f), height-inchToPix(.4f));
  if (mousePressed && dist(0, height, mouseX, mouseY)<inchToPix(.8f))
    logoZ = constrain(logoZ-inchToPix(.02f), .01, inchToPix(4f)); //leave min and max alone!

  //lower right corner, increase Z
  text("+", width-inchToPix(.4f), height-inchToPix(.4f));
  if (mousePressed && dist(width, height, mouseX, mouseY)<inchToPix(.8f))
    logoZ = constrain(logoZ+inchToPix(.02f), .01, inchToPix(4f)); //leave min and max alone! 

  //left middle, move left
  text("left", inchToPix(.4f), height/2);
  if (mousePressed && dist(0, height/2, mouseX, mouseY)<inchToPix(.8f))
    logoX-=inchToPix(.02f);

  text("right", width-inchToPix(.4f), height/2);
  if (mousePressed && dist(width, height/2, mouseX, mouseY)<inchToPix(.8f))
    logoX+=inchToPix(.02f);

  text("up", width/2, inchToPix(.4f));
  if (mousePressed && dist(width/2, 0, mouseX, mouseY)<inchToPix(.8f))
    logoY-=inchToPix(.02f);

  text("down", width/2, height-inchToPix(.4f));
  if (mousePressed && dist(width/2, height, mouseX, mouseY)<inchToPix(.8f))
    logoY+=inchToPix(.02f);
}

void mousePressed()
{
  if (startTime == 0)
  {
    startTime = millis();
    println("time started!");
  }
  
  // Check if clicking on a corner handle
  if (hoveredCorner != -1)
  {
    draggingCorner = hoveredCorner;
    // Store the anchor point at the start of dragging
    // hoveredCorner: 0=top-left, 1=top-right, 2=bottom-right, 3=bottom-left
    // We need the opposite corner as anchor
    int oppositeCorner = (draggingCorner + 2) % 4;
    
    // Calculate opposite corner position in world coordinates
    float cornerAngle = radians(logoRotation + 45 + oppositeCorner * 90);
    anchorX = logoX + cos(cornerAngle) * logoZ / sqrt(2);
    anchorY = logoY + sin(cornerAngle) * logoZ / sqrt(2);
  }
  // Check if mouse is over the logo square
  else if (dist(logoX, logoY, mouseX, mouseY) < logoZ/2)
  {
    dragging = true;
    dragOffsetX = logoX - mouseX;
    dragOffsetY = logoY - mouseY;
  }
}
void handleSubmit() {
   if (userDone==false && !checkForSuccess())
      errorCount++;

    trialIndex++; //and move on to next trial

    if (trialIndex==trialCount && userDone==false)
    {
      userDone = true;
      finishTime = millis();
    }
}

void mouseReleased()
{
  dragging = false;
  draggingCorner = -1;

  
  //check to see if user clicked middle of screen within 3 inches, which this code uses as a submit button
  //if (dist(width/2, height/2, mouseX, mouseY)<inchToPix(3f))
  // check instead you click in bottom right corner
  if (dist(width, height, mouseX, mouseY) < inchToPix(3f) || checkForSuccess())
  {
    if (userDone==false && !checkForSuccess())
      errorCount++;

    trialIndex++; //and move on to next trial

    if (trialIndex==trialCount && userDone==false)
    {
      userDone = true;
      finishTime = millis();
    }
  }
}


//probably shouldn't modify this, but email me if you want to for some good reason.
public boolean checkForSuccess()
{
  Destination d = destinations.get(trialIndex);  
  boolean closeDist = dist(d.x, d.y, logoX, logoY)<inchToPix(.05f); //has to be within +-0.05"
  boolean closeRotation = calculateDifferenceBetweenAngles(d.rotation, logoRotation)<=5;
  boolean closeZ = abs(d.z - logoZ)<inchToPix(.1f); //has to be within +-0.1"  

  println("Close Enough Distance: " + closeDist + " (logo X/Y = " + d.x + "/" + d.y + ", destination X/Y = " + logoX + "/" + logoY +")");
  println("Close Enough Rotation: " + closeRotation + " (rot dist="+calculateDifferenceBetweenAngles(d.rotation, logoRotation)+")");
  println("Close Enough Z: " +  closeZ + " (logo Z = " + d.z + ", destination Z = " + logoZ +")");
  println("Close enough all: " + (closeDist && closeRotation && closeZ));

  return closeDist && closeRotation && closeZ;
}

//utility function I include to calc diference between two angles
double calculateDifferenceBetweenAngles(float a1, float a2)
{
  double diff=abs(a1-a2);
  diff%=90;
  if (diff>45)
    return 90-diff;
  else
    return diff;
}

//utility function to convert inches into pixels based on screen PPI
float inchToPix(float inch)
{
  return inch*screenPPI;
}
