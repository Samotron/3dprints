// HP EliteBook 840 G5 dual stand prototype, mm. Print profiles flat.
// Two rear modules, two front modules, two 8 mm wooden dowels, four M4 bolts.
// Laptop dimensions assumed 326 x 234 x 17.9 closed; rear hinge near 180 degrees.
part="rear_pair"; // [rear_pair,front_pair,rear,front,assembly,slot_test]
rail_w=24; base=14; overlap=32; split=180; total=340;
slot=17; slot_depth=52; jaw=8; rear_angle=85; slot_x=42;
front_start=100; front_end=334; front_top=19; incline=3;
dowel_d=8.3; bolt_d=4.5; spacing=260; $fn=40;
function top(x)=front_top+(front_end-x)*tan(incline);
function p(u,v)=[slot_x+u*sin(rear_angle)-v*cos(rear_angle),base+u*cos(rear_angle)+v*sin(rear_angle)];
module cradle(){
 polygon([p(-jaw,-3),p(-jaw,slot_depth),p(0,slot_depth),p(0,0),p(slot,0),p(slot,slot_depth),p(slot+jaw,slot_depth),p(slot+jaw,-3)]);
 polygon([[0,base-1],p(-jaw,-2),p(-jaw,slot_depth-10)]);
 polygon([p(slot+jaw,-2),p(slot+jaw,slot_depth-8),[front_start+12,base-1]]);
}
module wedge(a,b){polygon([[a,base-1],[a,top(a)],[b,top(b)],[b,base-1]]);}
module holes(xs){for(x=xs) translate([x,base/2,-1]) cylinder(d=dowel_d,h=rail_w+2);}
module bolts(){for(x=[split-overlap+8,split-8]) translate([x,-1,rail_w/2]) rotate([-90,0,0]) {cylinder(d=bolt_d,h=base+2); cylinder(d1=9,d2=bolt_d,h=4);}}
module rear(){difference(){linear_extrude(rail_w) union(){square([split-overlap,base]);translate([split-overlap,0]) square([overlap,base/2]);cradle();wedge(front_start,split-overlap-3);} holes([18]);bolts();}}
module front(){difference(){linear_extrude(rail_w) union(){translate([split-overlap,base/2]) square([overlap,base/2]);translate([split,0]) square([total-split,base]);wedge(split+2,front_end);translate([front_end,base-1]) square([total-front_end,front_top+7-base+1]);} holes([total-22]);bolts();}}
module front_local(){translate([-(split-overlap),0,0]) front();}
module rear_pair(){rear();translate([0,80,0]) rear();}
module front_pair(){front_local();translate([0,55,0]) front_local();}
module assembly(){for(z=[0,spacing]) translate([0,0,z]) {rear();front();} for(x=[18,total-22]) color("tan") translate([x,base/2,0]) cylinder(d=8,h=spacing+rail_w);}
module slot_test(){linear_extrude(8) union(){square([95,base]);cradle();}}
if(part=="rear_pair") rear_pair();else if(part=="front_pair") front_pair();else if(part=="rear") rear();else if(part=="front") front_local();else if(part=="assembly") assembly();else if(part=="slot_test") slot_test();
