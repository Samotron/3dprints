// Desk Rail V1 accessories; mm. Print profiles flat.
part="cable_comb";
rail_d=21; clearance=.55; pitch=70; $fn=64;
r=(rail_d+clearance)/2;
// Open saddle, retained by a reusable cable tie through the two slots.
module saddle(){difference(){union(){circle(r=r+4);translate([-r-4,-15])square([2*r+8,15]);}circle(r=r);translate([-r,-0.1])square([2*r,20]);for(x=[-r-2,r+2])translate([x-1,-12])square([2,7]);}}
module dual(){union(){saddle();translate([pitch,0])saddle();translate([0,-15])square([pitch,5]);}}
module cable_comb(){linear_extrude(16)difference(){union(){saddle();translate([-25,-32])square([50,19]);}for(x=[-16,0,16]){translate([x,-24])circle(d=8);translate([x-2.5,-33])square([5,9]);}}}
// Pair of saddles, strap dock underneath via 18 mm wide strap slots.
module dock_hanger(){difference(){linear_extrude(24)union(){dual();translate([-8,-22])square([pitch+16,8]);}for(x=[7,pitch-7])translate([x-2,-23,3])cube([4,10,18]);}}
// Hook hangs down then forward; dual saddle prevents rotation.
module headphone_hook(){linear_extrude(24)union(){dual();translate([pitch-5,-50])square([8,38]);translate([pitch-5,-50])square([38,8]);translate([pitch+25,-50])square([8,20]);}}
// Small drawer on two hanger runners. Drawer slides along depth.
module drawer_runner(){linear_extrude(12)union(){dual();translate([-12,-55])square([5,42]);translate([pitch+7,-55])square([5,42]);translate([-12,-55])square([pitch+24,5]);}}
// Open top tray, slides through two runner loops; runners placed across width.
module drawer(){difference(){union(){cube([80,120,30]);translate([32,-9,10])cube([16,10,8]);}translate([2,2,2])cube([76,116,32]);}}
if(part=="cable_comb")cable_comb();else if(part=="dock_hanger")dock_hanger();else if(part=="headphone_hook")headphone_hook();else if(part=="drawer_runner")drawer_runner();else if(part=="drawer")drawer();
