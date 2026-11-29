// Original two-rail accessory system. All dimensions mm.
// Individual STLs print flat in the supplied orientation.
/* [Export] */
part="desk_clamp"; // [desk_clamp,clamp_knob,support,foundation_plate,clamp_top,clamp_bottom,front_foot,spacer2,spacer4,fit_test,assembly]
/* [Rail interface] */
rail_d=21;
clearance=0.45;
pitch=70;
rail_top=85;
rail_length=1190;
support_width=20;
mount_width=32;
/* [Laptop] */
slot_width=24;
slot_depth=42;
rear_angle=5;
keyboard_angle=5;
front_hinge_x=92;
front_depth=234;
front_rear_surface=95;
/* [Hidden] */
$fn=80;
r=(rail_d+clearance)/2;
a=rail_top-rail_d/2;
// Geometry drawn as side profile (x=depth, y=height); print z=across desk.
module rod_cut(){for(x=[0,pitch])translate([x,a])circle(r=r);}
module support_profile(){difference(){union(){
 hull(){for(x=[0,pitch])translate([x,a])circle(r=r+4.5);}
 hull(){translate([0,a])circle(r=r+4.5);translate([-34,0])square([31,7]);}
 hull(){translate([pitch,a])circle(r=r+4.5);translate([pitch-6,0])square([27,7]);}
 }rod_cut();}}
module support(){linear_extrude(support_width) support_profile();}
// Four supports in pinwheel arrangement, ~218 x 218 mm.
module foundation_plate(){
 // Bounding box local x=-34..pitch+21, y=0..89.725.
 L=pitch+55; H=a+r+4.5; g=3; S=L+H+g;
 for(i=[0:3])translate([S/2,S/2,0])rotate([0,0,90*i])translate([-S/2+34,-S/2,0])support();
}
// Clamp bridges are mechanically retained by 3 M4 bolts per mount.
// The split is just above/below the rail center, leaving a 1 mm gap.
function bolt_x()=[-25,pitch/2,pitch+27];
module screw_holes(top=true){for(x=bolt_x()){
 translate([x,55,mount_width/2])rotate([-90,0,0])cylinder(d=4.5,h=50);
 if(top)translate([x,84,mount_width/2])rotate([-90,0,0])cylinder(d=8.6,h=55);
 }}
module cradle_profile(){translate([0,90])rotate(rear_angle)difference(){
 translate([-slot_width/2-6,-2])square([slot_width+12,slot_depth+8]);
 translate([-slot_width/2,4])square([slot_width,slot_depth+8]);
 }}
module clamp_top_profile(){difference(){union(){
 translate([-33,a+0.55])square([pitch+67,91-a-0.55]);
 cradle_profile();
 // Rear support pad for front laptop, sloping down towards the user.
 polygon([[pitch+8,89],[pitch+34,89],[pitch+34,front_rear_surface-(pitch+34-front_hinge_x)*tan(keyboard_angle)],[pitch+8,front_rear_surface-(pitch+8-front_hinge_x)*tan(keyboard_angle)]]);
 }rod_cut();}}
module clamp_top(){difference(){linear_extrude(mount_width)clamp_top_profile();screw_holes(true);}}
module clamp_bottom(){difference(){linear_extrude(mount_width)difference(){translate([-33,58])square([pitch+67,a-0.55-58]);rod_cut();}screw_holes(false);}}
// Separate feet support the front edge; no cantilever or long printed arms.
foot_x=front_hinge_x+front_depth*cos(keyboard_angle)-52;
function pad_y(x)=front_rear_surface-(foot_x+x-front_hinge_x)*tan(keyboard_angle);
module front_foot(){linear_extrude(mount_width)difference(){polygon([[0,0],[62,0],[62,pad_y(52)+12],[52,pad_y(52)+12],[52,pad_y(52)],[0,pad_y(0)]]);polygon([[8,9],[43,9],[43,pad_y(43)-9],[8,pad_y(8)-9]]);}}
// U-shaped liner fits the angled cradle, reduces slot width; add thin felt.
module spacer(t){s=slot_width-0.65;h=slot_depth-3;linear_extrude(mount_width-2)difference(){translate([-s/2,0])square([s,h]);translate([-s/2+t,2])square([s-2*t,h+1]);}}
module fit_test(){linear_extrude(9)difference(){circle(r=r+4.5);circle(r=r);}}
module assembly(){
 color("BurlyWood")for(x=[0,pitch])translate([x,a,0])cylinder(d=rail_d,h=rail_length);
 color("#33383e")for(y=[8,365,770,rail_length-support_width-8])translate([0,0,y])support();
 color("#444950")for(y=[42,288]){translate([0,0,y]){clamp_top();clamp_bottom();}translate([foot_x,0,y])front_foot();}
 // Laptop envelopes for illustration only (326 x 234 mm base, assumed screen length 205 mm).
 color([0.65,0.67,0.7,0.75])translate([0,90,25])rotate([0,0,rear_angle])translate([-7,6,0])cube([14,234,326]);
 color([0.25,0.45,0.65,0.65])translate([0,90,25])rotate([0,0,rear_angle])translate([-4,240,0])cube([8,205,326]);
 color([0.65,0.67,0.7,0.75])translate([front_hinge_x,front_rear_surface,25])rotate([0,0,-keyboard_angle])cube([234,14,326]);
 color([0.25,0.45,0.65,0.65])translate([front_hinge_x,front_rear_surface+14,25])rotate([0,0,22])cube([8,205,326]);
}
if(part=="support")support();else if(part=="foundation_plate")foundation_plate();else if(part=="clamp_top")clamp_top();else if(part=="clamp_bottom")clamp_bottom();else if(part=="front_foot")front_foot();else if(part=="spacer2")spacer(2);else if(part=="spacer4")spacer(4);else if(part=="fit_test")fit_test();else if(part=="assembly")assembly();

// Desk clamp: x=-64 is rear desk edge, existing support starts at -34.
desk_thickness=40;
setback=30;
clamp_width=34;
edge=-34-setback;
bolt_x_clamp=edge+23;
arm_top=-desk_thickness-12;
module desk_clamp_profile(){union(){support_profile();
 polygon([[edge-12,0],[-3,0],[-3,9],[edge-12,9]]);
 translate([edge-12,arm_top-16])square([12,9-arm_top+16]);
 translate([edge-12,arm_top-16])square([55,16]);
 polygon([[edge-12,arm_top-16],[edge+8,arm_top-16],[edge-12,arm_top+8]]);
}}
module desk_clamp(){translate([-edge+12,-arm_top+16,0])difference(){
 linear_extrude(clamp_width)desk_clamp_profile();
 translate([bolt_x_clamp,arm_top-17,clamp_width/2])rotate([-90,0,0])cylinder(d=8.6,h=18);
 translate([bolt_x_clamp,arm_top-6.8,clamp_width/2])rotate([-90,0,0])rotate([0,0,30])cylinder(d=15.3,h=7,$fn=6);
}}
module clamp_knob(){difference(){union(){cylinder(d=30,h=12,$fn=60);for(i=[0:5])rotate([0,0,i*60])translate([13,0,0])cylinder(d=9,h=12);}translate([0,0,3])cylinder(d=15.3,h=10,$fn=6);cylinder(d=8.6,h=13);}}
if(part=="desk_clamp")desk_clamp();if(part=="clamp_knob")clamp_knob();
