# Gotta Go Fast
Mythic+ (CM) And Timewalking Timer!

# Next Update

# To Do List
- Overview GottaGoFast CM Creation
> It seems like I create a CM to often, leading to instability during start / reset / ReZone
> Overviewing how data is stored and created while hopefully lead to simplification
> Simplifying and reducing the code while maintaining consistency will hopefully reduce the chance of a Bug
> Re-creating a data object three times should not happen.

- Bottom Orientation
> Currently GottaGoFast only Orients from the Top -> Bottom.  
> By Setting The Frames To Anchor @ The Bottom,  
> Adapting Y Offsets By 300px When Switching Orientation (Ensure Sliders Support This),    
> Upon Bottom Orientation Splitting Objective String By Newline,    
> And Re-Creating It By Traversing The Table In Reverse And Adding NewLines This Can Be Achieved.    

- History Frame
> This Will Take A Lot Of Development.  
> The History Data Being Recorded Should Be Displayable In A Custom Frame.  
> It Should Be Filtered By Instance / Level / Affixes And Display Objective Times, Player Information, Deaths, TimeStamps And Obviously Level / Affixes.  

- GottaGoFast ReWrite
> Modules For Different Parts Of Display  
> Individual Frames  
> Module Order / Color / Size Customizable  
> Frame Background / Border / Alignment Customizable  
> Integration With History  

# Bugs
- CM Complete Fills Latest Time, See If ? Can Be Done For Some Objectives
- Timer Won't Send With Blizzard Time
