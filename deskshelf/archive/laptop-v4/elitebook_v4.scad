// V4, millimetres. Side profiles printed flat. x increases toward user, y is height.
// Three 8 mm dowels connect the left and right sides; M4 bolts join front/rear halves.
part="assembly"; // [assembly,rear,front,spacer,slot_test,cable_clip,dock_saddle]
rail=24; span=280; slot=24; depth=48; pad=1; spacer=3; tilt=5;
base=16; split=175; lap=30; end=350; lip=8; dowel=8.4; bolt=4.5;
// Front laptop rear edge x=111, front edge x=345; underside 65 to 53 mm.
function top(x)=53+(345-x)*tan(3);
function pt(u,v)=[64+u*cos(tilt)-v*sin(tilt),38+u*sin(tilt)+v*cos(tilt)];
$fn=40;
module profile(){polygon([pt(-9,-9),pt(-9,depth),pt(0,depth),pt(0,0),pt(slot,0),pt(slot,depth),pt(slot+9,depth),pt(slot+9,-9)]);}
module cradle(){union(){profile();polygon([[0,0],[110,0],[110,base],pt(slot+9,5),pt(-9,-9),[0,base]]);polygon([[13,base],pt(-9,depth-8),pt(-9,-5)]);}}
module truss(a,b){difference(){polygon([[a,0],[b,0],[b,top(b)],[a,top(a)]]);polygon([[a+13,base+2],[b-13,base+2],[a+13,top(a)-12]]);}}
module rodhole(x){translate([x,8,-1]) cylinder(d=dowel,h=rail+2);}
module joinholes(){for(x=[split-lap+8,split-8]) translate([x,-1,rail/2]) rotate([-90,0,0]) cylinder(d=bolt,h=base+2);}
module rear(){difference(){linear_extrude(rail) union(){square([split-lap,base]);translate([split-lap,0]) square([lap,base/2]);cradle();truss(110,split-lap);} rodhole(22);rodhole(120);joinholes();}}
module front_raw(){difference(){linear_extrude(rail) union(){translate([split-lap,base/2]) square([lap,base/2]);translate([split,0]) square([end-split,base]);difference(){truss(split-lap,end-5);translate([split-lap,-1]) square([lap,base/2+1]);}translate([end-5,0]) square([5,top(end-5)+lip]);} rodhole(300);joinholes();}}
module front(){translate([-(split-lap),0,0]) front_raw();}
// Slip-in U liner: print 2; clear thickness = slot - 2*spacer, before felt.
module liner(){linear_extrude(rail) polygon([[0,0],[slot-0.4,0],[slot-0.4,depth-4],[slot-0.4-spacer,depth-4],[slot-0.4-spacer,spacer],[spacer,spacer],[spacer,depth-4],[0,depth-4]]);}
module slot_test(){linear_extrude(10) profile();}
// Flexible open cable ring on a dowel, two 6 mm cable channels. Print PETG.
module cable_clip(){linear_extrude(12) difference(){hull(){circle(r=7);translate([21,0]) circle(r=7);} circle(d=dowel);for(x=[12,23]) {translate([x,0]) circle(d=6.5);translate([x-2,0]) square([4,9]);}translate([-9,-2]) square([9,4]);}}
// Desk-supported dock saddle: two pieces, spaced to suit dock length.
// 70 mm internal depth; alter dock_depth for your dock. Slots leave ventilation open.
dock_depth=80;
module dock_saddle(){linear_extrude(18) polygon([[0,0],[dock_depth+12,0],[dock_depth+12,15],[dock_depth+6,15],[dock_depth+6,5],[6,5],[6,15],[0,15]]);}
module assembly(){for(z=[0,span]) translate([0,0,z]) {rear();front_raw();color("orange") translate([pt(0,0)[0],pt(0,0)[1],0]) rotate(tilt) liner();}for(x=[22,120,300]) color("tan") translate([x,8,0]) cylinder(d=8,h=span+rail);}
if(part=="assembly") assembly();else if(part=="rear") rear();else if(part=="front") front();else if(part=="spacer") liner();else if(part=="slot_test") slot_test();else if(part=="cable_clip") cable_clip();else if(part=="dock_saddle") dock_saddle();
