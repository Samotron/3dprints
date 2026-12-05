// Bolt-on accessories for the A06 two-rail bridge. Dimensions in mm.
// Use M4 x 14 mm socket screws, washers and standard M4 nuts with the 8 mm decks.
use <../gridfinity/gridfinity.scad>
use <../a06/compact.scad>

part="bolt_adapter"; // [bolt_adapter,utility_deck,bolt_gridfinity,supported_platform,cable_drop_base,cable_drop,cable_winder,power_brick_cradle,rail_stop,drawing_tablet_cradle,stylus_rest,cable_parking_strip,ruler_rack]
brick_length=132;
brick_width=58;
tablet_angle=15;
tablet_depth=175;
tablet_lip=6;
$fn=48;
eps=.02;
deck_h=8;
bolt_x=[32,97];
bridge_spacing=126;

module bolt_pattern(){
 for(x=bolt_x)translate([x,0,0])children();
}

module bolt_adapter_raw(){
 difference(){
  adapter_raw();
  bolt_pattern(){
   translate([0,0,-eps])cylinder(d=4.5,h=10+2*eps);
   translate([0,0,-eps])rotate([0,0,30])cylinder(d=8.4,h=3.5+eps,$fn=6);
  }
 }
}
module bolt_adapter(){
 // Side-on keeps the bridge dovetail channel vertical in the print.
 translate([12,10.8,21])rotate([90,0,0])bolt_adapter_raw();
}

module deck_fasteners(y=0){
 translate([0,y,0]){
  key_slots(-eps);
  bolt_pattern(){
   translate([0,0,-eps])cylinder(d=4.5,h=deck_h+2*eps);
   translate([0,0,deck_h-4.2])cylinder(d=8,h=4.2+eps);
  }
 }
}
module utility_deck(width=66){
 difference(){
  translate([-18,-width/2,0])cube([171,width,deck_h]);
  deck_fasteners();
 }
}

module bolt_gridfinity(){
 difference(){
  translate([65,0,0])baseplate(deck_h);
  for(y=[-bridge_spacing/2,bridge_spacing/2])
   translate([0,y,0])bolt_pattern(){
    translate([0,0,-eps])cylinder(d=4.5,h=deck_h+6);
    translate([0,0,deck_h-4.2])cylinder(d=8,h=10);
   }
 }
}

module supported_platform(){
 // Use two bolt adapters and two existing A06 bridges and desk feet.
 difference(){
  union(){
   translate([-26,-93,0])cube([181,186,deck_h]);
   translate([-26,-93,deck_h-eps])cube([181,3,4]);
   translate([-26,90,deck_h-eps])cube([181,3,4]);
  }
  for(y=[-bridge_spacing/2,bridge_spacing/2])deck_fasteners(y);
 }
}

module cable_drop_base(){
 difference(){
  union(){
   utility_deck();
   for(x=bolt_x)
    translate([x-7,23,deck_h-eps])cube([14,10,18]);
  }
  for(x=bolt_x)
   translate([x,34,17])rotate([90,0,0])cylinder(d=4.5,h=12);
 }
}

module cable_drop(){
 // Side-mounted lacing strip. Turn the strip so the long end hangs down. Bolt it to cable_drop_base at the two
 // horizontal mounting eyes, then thread reusable ties through the slots.
 difference(){
  linear_extrude(5)
  polygon([[-10,0],[132,0],[163,24],[163,77],[143,77],
           [143,35],[124,19],[-10,19]]);
  for(x=bolt_x)translate([x,9,-eps])cylinder(d=4.5,h=5+2*eps);
  for(p=[[123,9],[152,34],[152,51],[152,68]])
   translate([p[0]-2,p[1]-4,-eps])cube([4,8,5+2*eps]);
 }
}

module cable_winder(){
 difference(){
  union(){
   utility_deck();
   for(x=[11,119]){
    translate([x,-17,deck_h-eps])cube([18,34,22]);
    hull(){
     translate([x,-17,deck_h+17])cube([18,34,1]);
     translate([x-4,-21,deck_h+21])cube([26,42,3]);
    }
   }
  }
  // Open slots for reusable ties that hold each loose cable end.
  for(x=[6,141])translate([x,-5,-eps])cube([4,10,deck_h+2*eps]);
 }
}

module power_brick_cradle(){
 cradle_width=max(74,brick_width+16);
 difference(){
  union(){
   utility_deck(cradle_width);
   // Both ends stay open for plugs and airflow.
   for(y=[-brick_width/2-3,brick_width/2])
    translate([65-brick_length/2,y,deck_h-eps])cube([brick_length,3,11]);
  }
  for(x=[19,111],y=[-brick_width/2-6,brick_width/2+2])
   translate([x,y,-eps])cube([5,4,deck_h+2*eps]);
 }
}

module rail_stop(){
 // Saddle bears on the dowel. A short wood screw into a predrilled pilot
 // makes a positive stop. Install one either side of the loaded bridge.
 dowel_radius=10.5;
 difference(){
  translate([-13,-7,0])cube([26,14,11]);
  translate([0,8,-4])rotate([90,0,0])cylinder(r=dowel_radius+.25,h=16);
  translate([0,0,-eps])cylinder(d=3.4,h=11+2*eps);
  translate([0,0,9.5])cylinder(d=7,h=2);
 }
}

// Print two identical cradles and install over desk-supported bridges.
module drawing_tablet_cradle(){
 lip_x=160;
 rear_x=lip_x-tablet_depth*cos(tablet_angle);
 front_z=deck_h+8;
 rear_z=front_z+tablet_depth*sin(tablet_angle);
 difference(){
  union(){
   utility_deck(46);
   for(y=[-17,0,17])
    translate([0,y,0])side(6)polygon([
     [max(rear_x,-16),deck_h-eps],[151,deck_h-eps],
     [lip_x,front_z-4],[rear_x,rear_z-4]
    ]);
   side(46)polygon([
    [rear_x,rear_z-4],[lip_x,front_z-4],[lip_x+5,front_z-4],
    [lip_x+5,front_z+tablet_lip],[lip_x,front_z+tablet_lip],
    [lip_x,front_z],[rear_x,rear_z]
   ]);
  }
  // Reach the recessed deck screws with a hex driver from above.
  bolt_pattern()
   translate([0,0,deck_h-.1])cylinder(d=9,h=rear_z+tablet_lip);
 }
}

module stylus_rest(){
 union(){
  utility_deck(54);
  difference(){
   translate([-14,7,deck_h-eps])cube([163,19,8+eps]);
   translate([-10,16.5,deck_h+7.6])rotate([0,90,0])cylinder(d=13,h=155);
  }
 }
}

module cable_parking_strip(){
 slots=[[-19,3.5],[0,4.5],[19,5.5]];
 difference(){
  union(){
   utility_deck(60);
   translate([129,-30,deck_h-eps])cube([24,60,6+eps]);
  }
  for(slot=slots){
   translate([137,slot[0],-eps])cylinder(d=slot[1],h=deck_h+6+2*eps);
   translate([137,slot[0]-slot[1]/2,-eps])
    cube([17,slot[1],deck_h+6+2*eps]);
  }
 }
}

module ruler_rack(){
 // The channels run along the deck so longer rulers can overhang the ends.
 union(){
  utility_deck(56);
  for(x=[7,121])
   difference(){
    translate([x,5,deck_h-eps])cube([16,21,17+eps]);
    translate([x-eps,8,deck_h+.3])cube([16+2*eps,4,17]);
    translate([x-eps,15,deck_h+.3])cube([16+2*eps,7,17]);
   }
 }
}

if(part=="bolt_adapter")bolt_adapter();
else if(part=="utility_deck")utility_deck();
else if(part=="bolt_gridfinity")bolt_gridfinity();
else if(part=="supported_platform")supported_platform();
else if(part=="cable_drop_base")cable_drop_base();
else if(part=="cable_drop")cable_drop();
else if(part=="cable_winder")cable_winder();
else if(part=="power_brick_cradle")power_brick_cradle();
else if(part=="rail_stop")rail_stop();
else if(part=="drawing_tablet_cradle")drawing_tablet_cradle();
else if(part=="stylus_rest")stylus_rest();
else if(part=="cable_parking_strip")cable_parking_strip();
else if(part=="ruler_rack")ruler_rack();
