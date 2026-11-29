// Dual laptop stand - Adventurer 5M, dimensions in mm
// Rear laptop must open to 180 degrees. Both screens face forward.
// Print two rails on their broad sides; use non-slip pads under rails.
// Prototype only: test with dummy weights before installing laptops.
part = "pair"; // [pair,rail,spacer,bars,assembly]
length = 210;
rail_width = 25;
base = 7;
rear_foot = 35; // extension behind rear laptop
slot_width = 24; // measured perpendicular to laptop, including clearance
slot_depth = 43;
slot_angle = 85; // from horizontal, leaning backwards
jaw = 7;
front_lip = 9;
front_height = 12;
front_angle = 8;
web = 7;
spacer_thickness = 3;
spacer_clearance = 0.4;
pair_gap = 10;
$fn=32;
// Side coordinates: x increases towards user, y upwards.
// Slot floor at (rear_foot,base); local u is across slot and v is up slot.
function p(u,v) = [rear_foot + u*sin(slot_angle)-v*cos(slot_angle), base+u*cos(slot_angle)+v*sin(slot_angle)];
start = rear_foot + (slot_width+jaw)*sin(slot_angle)+3;
end = length-8;
back_height = front_height+(end-start)*tan(front_angle);
assert(length<=210 && rail_width>0 && slot_width>0);
assert(start+30<end);
assert(rear_foot > jaw*sin(slot_angle)+slot_depth*cos(slot_angle));
assert(back_height>base+2*web);
module slot_profile(){
  polygon([p(-jaw,0),p(-jaw,slot_depth),p(0,slot_depth),p(0,0),p(slot_width,0),p(slot_width,slot_depth),p(slot_width+jaw,slot_depth),p(slot_width+jaw,0),p(slot_width+jaw,-base/2),p(-jaw,-base/2)]);
}
module rail_profile(){
  union(){
    square([length,base]);
    slot_profile();
    // Reinforce rear jaw with a short buttress, outside the laptop slot.
    polygon([[0,base],p(-jaw,0),p(-jaw,slot_depth*0.8)]);
    // Front support, open triangular web for reduced material.
    difference(){
      polygon([[start-4,base-1],[start-4,back_height],[start,back_height],[end,front_height],[end+8,front_height],[end+8,base-1]]);
      if(back_height>base+2*web+2)
        polygon([[start+web,base+web],[start+web,back_height-web-(web*tan(front_angle))],[start+web+(back_height-base-2*web-web*tan(front_angle))/tan(front_angle),base+web]]);
    }
    translate([end,base-1]) square([8,front_height+front_lip-base+1]);
    // Connect front jaw to inclined support without blocking slot.
    polygon([p(slot_width+jaw,0),p(slot_width+jaw,slot_depth*.65),[start+12,back_height],[start+12,base-1]]);
  }
}
// Two adjustable crossbars, each made from two overlapping printed strips.
// M4 bolts and washers; crossbar stack sits below the brackets.
bar_length=195;
bar_width=18;
bar_thickness=4;
bolt_d=4.5;
rail_spacing=290; // centre-to-centre, assembly preview only
mount_x=[15,length-15];
module rail(){
 difference(){
  linear_extrude(height=rail_width) rail_profile();
  for(x=mount_x) translate([x,-1,rail_width/2]) rotate([-90,0,0]) cylinder(h=80,d=bolt_d);
 }
}
module bar(){
 difference(){
  hull() for(x=[bar_width/2,bar_length-bar_width/2]) translate([x,0,0]) cylinder(h=bar_thickness,d=bar_width);
  translate([12,0,-1]) cylinder(h=bar_thickness+2,d=bolt_d);
  hull() for(x=[65,bar_length-10]) translate([x,0,-1]) cylinder(h=bar_thickness+2,d=bolt_d);
 }
}
// Four identical strips. Print separately from bracket pair.
module bars(){for(i=[0:3]) translate([0,10+i*24,0]) bar();}
// Assembly coordinates retain the original bracket side-profile convention.
module assembly(){
 for(z=[0,rail_spacing]) translate([0,8,z]) rail();
 for(x=mount_x){
  translate([x,4,rail_width/2-12]) multmatrix([[0,1,0,0],[0,0,1,0],[1,0,0,0],[0,0,0,1]]) bar();
  translate([x,0,rail_spacing+rail_width/2+12]) multmatrix([[0,-1,0,0],[0,0,1,0],[-1,0,0,0],[0,0,0,1]]) bar();
 }
}

// Plain removable shim: print two or four; secure with thin removable tape.
module spacer(){cube([spacer_thickness,slot_depth-3,rail_width-spacer_clearance]);}
if(part=="rail") rail();
else if(part=="pair") {rail(); translate([0,70+pair_gap,0]) rail();}
else if(part=="spacer") spacer();

else if(part=="bars") bars();
else if(part=="assembly") assembly();
