// Desk rail accessories A01-A03, millimetres. Original design.
// Assembly coordinates: X forward, Y up, Z along oak rails.
// Structural side profiles are exported flat (Z is printer height).
part="arm_rear";
rail_d=21; clearance=.55; pitch=70; rail_top=85;
$fn=64;
r=(rail_d+clearance)/2; cy=rail_top-rail_d/2;
w=30; split=.5; bx=[-19,35,89];
slot=28; dock_w=88; dock_pitch=38;
module bores(){for(x=[0,pitch])translate([x,cy])circle(r=r);}
module extr(wd=w){linear_extrude(wd)children();}
module top_profile(){difference(){translate([-26,cy+split])square([122,95-cy-split]);bores();}}
module bottom_profile(){difference(){translate([-26,57])square([122,cy-split-57]);bores();}}
// M4 bolts vertical in assembled system, head counterbores in top.
module bolts(wd=w,top=true){for(x=bx){translate([x,49,wd/2])rotate([-90,0,0])cylinder(d=4.6,h=100);if(top)translate([x,88,wd/2])rotate([-90,0,0])cylinder(d=9,h=75);}}
module cap(wd=w){difference(){extr(wd)top_profile();bolts(wd);}}
module lower(wd=w){difference(){extr(wd)bottom_profile();bolts(wd,false);}}
// Front laptop: 234 mm deep, rear at x=80, front at x=313.
function pad(x)=95-(x-80)*tan(5);
module arm_shape(a,b){polygon([[a,pad(a)-15],[b,pad(b)-15],[b,pad(b)],[a,pad(a)]]);}
module joint_holes(){for(x=[131,147])translate([x,pad(x)-8,-1])cylinder(d=4.5,h=w+2);}
module arm_rear(){difference(){union(){cap();extr()arm_shape(76,156);} // overlap is half-width
 translate([124,pad(156)-20,w/2])cube([33,25,w]);joint_holes();bolts();}}
module arm_front(){difference(){extr()union(){arm_shape(124,316);polygon([[270,0],[316,0],[316,pad(316)+8],[307,pad(316)+8],[307,pad(307)-1],[270,pad(270)-10]]);}translate([123,0,-1])cube([33,110,w/2+1]);joint_holes();translate([0,0,-1])linear_extrude(w+2)polygon([[280,9],[307,9],[307,55]]);}}
// Closed laptop dock: long edge along X, thickness along Z. Two slots, 28 mm each.
// Rear saddle on both rails, separate linked front station with load-bearing foot.
module dock_slots(x0,len){for(z=[7,7+dock_pitch]){translate([x0,99,z])cube([len,46,slot]);}}
module dock_bolts(top=true){for(x=bx)for(z=[20,68]){translate([x,49,z])rotate([-90,0,0])cylinder(d=4.6,h=100);if(top)translate([x,88,z])rotate([-90,0,0])cylinder(d=9,h=75);}}
module dock_joint_holes(){for(x=[132,146])for(z=[13,75])translate([x,75,z])rotate([-90,0,0])cylinder(d=4.5,h=25);}
module dock_rear(){difference(){union(){extr(dock_w)top_profile();translate([-9,94,0])cube([38,42,dock_w]);translate([76,80,0])cube([78,15,dock_w]);}dock_slots(-10,40);dock_bolts();
 // Upper half of the joint, supported by front station lower half.
 translate([124,79,-1])cube([31,8.5,dock_w+2]);dock_joint_holes();}}
module dock_lower(){difference(){extr(dock_w)bottom_profile();dock_bolts(false);}}
module dock_front(){difference(){union(){translate([124,80,0])cube([60,15,dock_w]);translate([155,94,0])cube([29,42,dock_w]);extr(dock_w)difference(){polygon([[151,0],[190,0],[184,95],[155,95]]);polygon([[163,9],[178,9],[172,72]]);}}dock_slots(154,31);translate([123,87.5,-1])cube([32,9,dock_w+2]);dock_joint_holes();}}
// Spacer slides into each slot, two thickness choices, add felt.
module spacer(t=4){difference(){cube([24,34,slot-.6]);translate([-1,3,t])cube([26,32,slot-.6-2*t]);}}
// Separate cable comb slides onto a single rail; secure through tie holes.
module cable_comb(){extr(16)difference(){union(){translate([0,0])circle(r=r+4);translate([-25,-30])square([50,23]);}circle(r=r);translate([-r,-.1])square([2*r,19]);for(x=[-16,0,16]){translate([x,-22])circle(d=8);translate([x-2.5,-32])square([5,10]);}for(x=[-r-2,r+2])translate([x-1,-11])square([2,6]);}}
// Drawer runner: symmetric, lips both sides, two required. Clamp cap separately.
// Drawer slides forward (+X), bottom surface at Y=19, top at Y=49.
runner_w=12; drawer_w=100; drawer_len=112;
module runner(){difference(){union(){lower(runner_w);translate([-17,15,3])cube([132,43,6]);translate([-17,14,-5])cube([132,5,22]);translate([-17,19,-5])cube([4,12,22]);}bolts(runner_w,false);translate([80,33,-2])cylinder(d=2.6,h=16);}}
module runner_cap(){cap(runner_w);}
module drawer(){difference(){union(){cube([drawer_len,drawer_w,30]);translate([drawer_len-1,32,8])cube([11,36,10]);}translate([2,2,2])cube([drawer_len-4,drawer_w-4,30]);
 // Travel stop slots, use a lightly inserted M3 screw from runner wall.
 for(y=[-1,drawer_w-3])translate([32,y,12.25])cube([63,4,3.5]);}}
// Print orientations: rotate dock to place its 154 x 136 side profile on bed.
module flat(){children();}
module assembly(){
 color("BurlyWood")for(x=[0,pitch])translate([x,cy,0])cylinder(d=rail_d,h=1190);
 color("#42464b"){
 for(z=[35,265])translate([0,0,z]){arm_rear();lower();arm_front();}
 translate([0,0,430]){dock_rear();dock_lower();dock_front();}
 for(z=[680,787])translate([0,0,z]){runner();runner_cap();}
 }
 // Drawer native X=depth,Y=width,Z=height; rotate into assembled axes.
 color("#595f65")translate([-13,19,789.5])rotate([-90,0,0])drawer();
 // Laptop envelope previews only. Front base and open screen, 326 x 234.
 color([.65,.68,.71,.8])translate([80,95,17])rotate([0,0,-5])cube([234,14,326]);
 color([.27,.4,.52,.7])translate([80,109,17])rotate([0,0,20])cube([8,205,326]);
 // Closed laptops long edges along X (326), upright height 234.
 for(z=[442,480])color([.65,.68,.71,.75])translate([-20,99,z])cube([326,234,18]);
}
if(part=="arm_rear")arm_rear();else if(part=="arm_front")arm_front();else if(part=="arm_lower")lower();else if(part=="dock_rear")dock_rear();else if(part=="dock_front")dock_front();else if(part=="dock_lower")dock_lower();else if(part=="spacer4")spacer(4);else if(part=="spacer2")spacer(2);else if(part=="spacer6")spacer(6);else if(part=="cable_comb")cable_comb();else if(part=="runner")runner();else if(part=="runner_cap")runner_cap();else if(part=="drawer")drawer();else if(part=="assembly")assembly();
