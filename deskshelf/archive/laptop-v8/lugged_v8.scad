// Original modular dual-laptop frame, 21 mm timber. Units mm.
// Print coordinates: X = desk depth, Y = height, Z = across desk.
// Each STL is already oriented to print on its side.
part="rear"; // rear, middle, front, spacer2, spacer4, clip, hanger, test, assembly
$fn=64;
dowel=21; clearance=0.45; bore=dowel+clearance;
w=36; lower_h=18; rear_h=64; front_h=49;
slot=24; slot_floor=82; slot_angle=5;
side_spacing=286; rear_to_middle=100; rear_to_front=310;
// Teardrop bore along print X; roof points up in print Z.
module axial_bore(len=110){
  r=bore/2;
  rotate([0,90,0]) linear_extrude(height=len,center=true)
    union(){circle(r=r);polygon([[-r/sqrt(2),-r/sqrt(2)],[-r*sqrt(2),0],[-r/sqrt(2),r/sqrt(2)]]);}
}
module profile(points){linear_extrude(height=w)polygon(points);}
module rod_holes(h){
  translate([0,h,-1])cylinder(d=bore,h=w+2);
  translate([0,lower_h,w/2])axial_bore(160);
  // Pilot for wood screw through side into lower longitudinal rod.
  translate([0,lower_h,w/2])cylinder(d=3.2,h=w);
  // Radial screw pilot for transverse rod; accessible from front.
  translate([0,h,w/2])rotate([0,90,0])cylinder(d=3.2,h=80);
}
module rear(){difference(){
  profile([[-43,0],[27,0],[27,32],[20,48],[20,75],[19,123],[-23,123],[-23,83],[-20,54],[-43,15]]);
  rod_holes(rear_h);
  translate([0,slot_floor,-1])rotate([0,0,slot_angle])translate([-slot/2,0,0])cube([slot,65,w+2]);
}}
module middle(){difference(){
  profile([[-21,0],[21,0],[21,30],[18,42],[18,79],[-18,82],[-18,42],[-21,30]]);
  rod_holes(rear_h);
}}
module front(){difference(){
  profile([[-22,0],[35,0],[35,74],[25,74],[25,63],[-22,67]]);
  rod_holes(front_h);
}}
module spacer(t=2){ // 0.8 mm total clearance in main slot
  s=slot-0.8; h=32;
  linear_extrude(height=32)polygon([[-s/2,0],[s/2,0],[s/2,h],[s/2-t,h],[s/2-t,2],[-s/2+t,2],[-s/2+t,h],[-s/2,h]]);
}
module ring_2d(){difference(){circle(d=bore+7);circle(d=bore);}}
module clip(){linear_extrude(height=12)union(){ring_2d();translate([0,19])difference(){circle(d=13);circle(d=7);translate([-2.5,0])square([5,9]);} translate([-4,12])square([8,3]);}}
module hanger(){// Slide onto rear bar; two reusable straps suspend dock.
 linear_extrude(height=18) difference(){union(){ring_2d();translate([-11,-34])square([22,22]);}translate([-7,-29])square([14,5]);}
}
module test(){linear_extrude(height=8)ring_2d();}
module orient_at(x,y){translate([x,y,0])rotate([90,0,90])translate([0,0,-w/2])children();}
module wood_x(y,z){color("BurlyWood")translate([-175,y,z])rotate([0,90,0])cylinder(d=dowel,h=350);}
module assembly(){
 for(x=[-side_spacing/2,side_spacing/2]){
  orient_at(x,0)rear();orient_at(x,rear_to_middle)middle();orient_at(x,rear_to_front)front();
  color("BurlyWood")translate([x,-50,lower_h])rotate([-90,0,0])cylinder(d=dowel,h=395);
 }
 wood_x(0,rear_h);wood_x(rear_to_middle,rear_h);wood_x(rear_to_front,front_h);
 // Illustrative laptop volumes, not actual hinge CAD.
 color([0.65,0.7,0.75,0.55])translate([-163,0,slot_floor])rotate([5,0,0])translate([0,-7,0])cube([326,14,234]);
 color([0.3,0.5,0.65,0.55])translate([-163,-234*sin(5),slot_floor+234*cos(5)])rotate([5,0,0])translate([0,-4,0])cube([326,8,208]);
 color([0.65,0.7,0.75,0.55])translate([-163,100,80])rotate([-4,0,0])cube([326,234,14]);
 color([0.3,0.5,0.65,0.55])translate([-163,100,93])rotate([18,0,0])cube([326,8,208]);
}
if(part=="rear")rear();else if(part=="middle")middle();else if(part=="front")front();else if(part=="spacer2")spacer(2);else if(part=="spacer4")spacer(4);else if(part=="clip")clip();else if(part=="hanger")hanger();else if(part=="test")test();else if(part=="assembly")assembly();
