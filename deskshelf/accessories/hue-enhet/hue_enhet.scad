// Philips Hue Play bar accessory for an accessible ENHET shelf edge. mm.
// Glue two mount clips side by side to the pad, 27 mm centre to centre.
// Attach the Hue flat bracket to the mounting pad with its original
// adhesive pad, then use the bracket's supplied screw to attach the light.
part="mount_clip"; // [mount_clip,mount_pad,cable_clip,fit_gauge,utility_hook,tie_anchor,label_holder,photo_holder,ball_photo_holder,ball_photo_end,corner_guide,upright_clip,assembly]
edge_thickness=16; // Starting assumption. Measure the actual exposed edge.
edge_clearance=.4;
upright_width=20; // Starting assumption. Measure across the upright.
upright_depth=20;
cable_d=4; // Measure the cable jacket, away from the connector.
$fn=40;

gap=edge_thickness+edge_clearance;
wall=3;
reach=24;
mount_width=24;
pad_length=60;
pad_width=55;

module edge_profile(lower_length){
 // X runs inward from the edge. Z=0 is the bottom of the shelf.
 // The tapered lead-in deflects the top jaw as it slides over the edge.
 polygon([
  [-wall,-wall],[lower_length,-wall],[lower_length,0],[0,0],
  [0,gap],[reach-4,gap],[reach-2,gap-.45],[reach,gap+.25],
  [reach,gap+wall],[-wall,gap+wall]
 ]);
}

module side(width){
 rotate([90,0,0])linear_extrude(width,center=true)children();
}

module mount_clip_raw(){
 side(mount_width)edge_profile(pad_length);
}

module mount_pad_raw(){
 translate([0,-pad_width/2,-wall-4])cube([pad_length,pad_width,4]);
}

module cable_clip_raw(){
 cable_r=(cable_d+.4)/2;
 guide_wall=2;
 guide_x=12;
 guide_z=-wall-cable_r-guide_wall+.4;
 side(10)union(){
  edge_profile(reach);
  difference(){
   translate([guide_x,guide_z])circle(r=cable_r+guide_wall);
   translate([guide_x,guide_z])circle(r=cable_r);
   translate([guide_x-cable_d*.35,guide_z-cable_r-guide_wall-1])
    square([cable_d*.7,cable_r+guide_wall+1]);
  }
 }
}

module fit_gauge_raw(){
 side(8)edge_profile(reach);
}

// Extra clips use the same shelf opening and print flat on their side.
module accessory_clip(width){
 translate([12,0,width/2])rotate([90,0,0])side(width)union(){
  edge_profile(reach);
  children();
 }
}

module utility_hook(){
 accessory_clip(16)
 polygon([[10,-2.9],[15,-2.9],[15,-23],[22,-23],
          [24,-18],[28,-19],[26,-26],[22,-28],[14,-28],[10,-25]]);
}

module tie_anchor(){
 accessory_clip(16)
 difference(){
  translate([6,-12])square([15,9.1]);
  translate([10,-9.5])square([7,3.3]);
 }
}

module label_holder(){
 // An insert slides in sideways. The visible area is 38 x 18 mm.
 accessory_clip(38)
 difference(){
  union(){
   translate([-7,-24])square([4.1,24]);
   translate([-12,-24])square([6,3.5]);
   translate([-12,-5.5])square([6,3.5]);
  }
  translate([-10.5,-22])square([1.2,18.5]);
 }
}

module photo_holder(){
 // Slip the top edge of a photo upward between the two sprung jaws.
 accessory_clip(30)
 polygon([
  [-5.8,-19],[-5.8,-6],[-3.6,-2],[-2.9,-2],
  [-2.9,-22],[-4.3,-22],[-4,-18],[-4.15,-10],
  [-4.85,-10],[-4.85,-17],[-4.12,-18],[-5.15,-22],
  [-6.5,-22]
 ]);
}

// An 8 mm loose ball rolls down the ramp and presses the photo against
// the vertical wall. Glue one end plate on, insert the ball from the other
// end, then glue the second plate on. Keep adhesive out of the chamber.
module ball_photo_holder(){
 accessory_clip(30)
 difference(){
  translate([-15,-27])square([20,25]);
  polygon([
   [-13,-28],[-12,-24],[-12,-6],[2,-6],[2,-10],
   [-8,-26],[-8,-28]
  ]);
 }
}

module ball_photo_end(){
 // Leave the photo path open along the full width, including at both ends.
 translate([10.5,27,0])linear_extrude(2)
  polygon([[-10.5,-27],[5,-27],[5,-3],[-10.5,-3]]);
}

// Flat tie-on guide. A tie through the top eye attaches it to tie_anchor.
// Lay the cable along the outer corner and secure it at the two smaller eyes.
module corner_guide(){
 radius=16;
 linear_extrude(5)
 difference(){
  union(){
   intersection(){
    difference(){
     circle(r=radius+4);
     circle(r=radius-4);
    }
    square(radius+5);
   }
   translate([-12,radius-4])square([13,8]);
   translate([radius-4,-12])square([8,13]);
   translate([-11,radius+3])square([10,10]);
  }
  translate([-9,radius+6])square([6,4]);
  translate([-9,radius-1.5])square([5,3]);
  translate([radius-1.5,-9])square([3,5]);
 }
}

// Slip over a rectangular upright from one side. The cable guide opens
// outward and runs parallel to the upright. This clip only supports cable.
module upright_clip(){
 w=upright_width+.45;
 d=upright_depth+.45;
 jaw=2.2;
 lip=1.1;
 r=(cable_d+.4)/2;
 gx=w+jaw+r+1.6;
 linear_extrude(12)
 union(){
  polygon([
   [-jaw,-jaw],[w+jaw,-jaw],[w+jaw,d+lip],[w-lip,d+lip],
   [w-lip,d-1],[w,d-2],[w,0],[0,0],[0,d-2],
   [lip,d-1],[lip,d+lip],[-jaw,d+lip]
  ]);
  translate([gx,d/2])
  difference(){
   circle(r=r+2);
   circle(r=r);
   translate([0,-cable_d*.35])square([r+3,cable_d*.7]);
  }
 }
}

if(part=="mount_clip")translate([wall,0,mount_width/2])rotate([90,0,0])mount_clip_raw();
else if(part=="mount_pad")translate([0,0,wall+4])mount_pad_raw();
else if(part=="cable_clip")translate([wall,0,5])rotate([90,0,0])cable_clip_raw();
else if(part=="fit_gauge")translate([wall,0,4])rotate([90,0,0])fit_gauge_raw();
else if(part=="utility_hook")utility_hook();
else if(part=="tie_anchor")tie_anchor();
else if(part=="label_holder")label_holder();
else if(part=="photo_holder")photo_holder();
else if(part=="ball_photo_holder")ball_photo_holder();
else if(part=="ball_photo_end")ball_photo_end();
else if(part=="corner_guide")corner_guide();
else if(part=="upright_clip")upright_clip();
else if(part=="assembly"){
 for(y=[-13.5,13.5])translate([0,y,0])mount_clip_raw();
 mount_pad_raw();
 translate([0,45,0])cable_clip_raw();
}
