// V7 lugged dual EliteBook stand. mm. Print parts in supplied STL orientation.
part="rear_top";
$fn=48;
dowel=12; clearance=.35; bore=dowel+clearance;
slot=24; spacer=5; // pair of liners gives nominal 14 mm clear gap
socket=15;
module yhole(x,z,extent=42) {translate([x,0,z]) rotate([90,0,0]) cylinder(d=bore,h=extent,center=true);}
module xhole(y,z,extent=42) {translate([0,y,z]) rotate([0,90,0]) cylinder(d=bore,h=extent,center=true);}
module screw_y(x,z,y=0) {translate([x,y,z]) rotate([90,0,0]) cylinder(d=3.2,h=50,center=true);}
// Base lug: blind horizontal sockets from all four faces, and vertical socket.
// Four possible entry faces make the lug reversible. Plug unused holes if desired.
module base(rear=false){difference(){union(){translate([-20,-20,0]) cube([40,40,26]); if(rear) hull(){translate([-20,-20,0]) cube([5,40,9]);translate([-55,-16,0]) cube([5,32,5]);}}
for(a=[0:90:270]) rotate([0,0,a]) translate([0,21,9]) rotate([90,0,0]) cylinder(d=bore,h=socket+1);
translate([0,0,13]) cylinder(d=bore,h=15);
// pilot holes into sockets, drill dowels before screws
for(a=[0:90:270]) rotate([0,0,a]) translate([0,13,9]) cylinder(d=2.8,h=20);
}}
// upper front support. Crossbar runs along Y, socket from below.
module front_top(){difference(){union(){translate([-17,-15,0]) cube([34,30,26]);translate([14,-15,0]) cube([5,30,36]);}
translate([0,0,-1]) cylinder(d=bore,h=16); yhole(0,20); translate([0,0,20]) cylinder(d=2.8,h=8); translate([0,-16,8]) rotate([-90,0,0]) cylinder(d=2.8,h=10);}}
// rear top: cradle bottom and front crossbar top at z=26. Slot leans rearward 5 degrees.
module rear_top(){difference(){union(){translate([-42,-15,0]) cube([62,30,26]);translate([-42,-15,24]) cube([36,30,40]);}
translate([0,0,-1]) cylinder(d=bore,h=16); yhole(12,20); translate([12,0,20]) cylinder(d=2.8,h=8); translate([0,-16,8]) rotate([-90,0,0]) cylinder(d=2.8,h=10);
translate([-24,0,26]) rotate([0,-5,0]) translate([-slot/2,-16,0]) cube([slot,32,55]);}}
// Liner slides over slot wall; print two per cradle if needed, trim thickness to fit.
module liner(){cube([spacer,29,33]);}
// Clip slides onto dowel, open cable channel above.
module cable_clip(){difference(){union(){translate([-10,-9,0]) cube([20,18,22]);translate([-10,-9,20]) cube([20,18,8]);} yhole(0,8,22); translate([0,0,23]) rotate([90,0,0]) cylinder(d=7,h=22,center=true);translate([-2.6,-11,23]) cube([5.2,22,8]);}}
// Dock saddle rests on desk, with crossbar clearance on underside; open top.
module dock_saddle(){difference(){union(){translate([-45,-9,0]) cube([90,18,20]);translate([-45,-9,20]) cube([4,18,7]);translate([41,-9,20]) cube([4,18,7]);} yhole(0,9,22);translate([-6.4,-10,-1]) cube([12.8,20,10]);}}
// Print on side for horizontal sockets and slots; orient dock saddle on side too.
module print_side(){rotate([90,0,0]) children();}
if(part=="base") print_side() base();
if(part=="rear_base") print_side() base(true);
if(part=="front_top") print_side() front_top();
if(part=="rear_top") print_side() rear_top();
if(part=="spacer") rotate([0,90,0]) liner();
if(part=="cable_clip") print_side() cable_clip();
if(part=="dock_saddle") print_side() dock_saddle();
