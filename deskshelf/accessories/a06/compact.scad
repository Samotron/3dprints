// DeskShelf A06 V4 — compact fully printed ball mount; V3 helpers retained. mm.
// X forward, Y parallel to dowels, Z up in assembly.
part="bridge"; // [bridge,foot,hub,front_left,front_right,rear_arm,cup40,cup40_lock,screw40,cap40,collar40,ball40,pin_long,pin_hub40,pin_arm,rail_test,thread_test40,assembly]
rail_d=21; rail_clearance=.55; pitch=70; rail_top=85;
offset=85; ball_d=50; ball_clearance=.45;
$fn=56; eps=.05;
rc=(rail_d+rail_clearance)/2; cz=rail_top-rail_d/2;
px=pitch+offset; pz=67; bw=80;
// Dovetail between base and socket. Extrude side profile along Y.
module side(w){rotate([90,0,0])linear_extrude(w,center=true)children();}
module rail_void(x){translate([x,cz])circle(r=rc);translate([x-10.2,cz-25])square([20.4,25.1]);}
module base_profile(){difference(){union(){
 polygon([[-16,cz+6],[-16,cz+16],[86,cz+16],[px-40,pz],[px+46,pz],[px+46,0],[px-48,0],[px-48,51],[85,cz+6]]);
 for(x=[0,pitch])translate([x,cz])circle(r=rc+4.5);
 polygon([[px-12,pz-eps],[px+12,pz-eps],[px+18,pz+8],[px-18,pz+8]]);
 }for(x=[0,pitch])rail_void(x);
 translate([px-36,9])square([72,46]);}}
module base_raw(){difference(){side(bw)base_profile();for(x=[0,pitch])translate([x-rc,-24,cz-25])cube([2*rc,48,25.1]);translate([px,0,pz+6.5])rotate([0,90,0])cylinder(d=6.3,h=90,center=true);}}
// Printed coarse thread, independent of ISO thread sizes. Matching radial clearance.
tp=5; tr=34; tm=36; tc=.45;
function tooth(a,extra=0)=let(t=abs(a<=180?a:a-360),tip=25+extra,root=115+extra)t<=tip?1:t>=root?0:(root-t)/(root-tip);
module thread(h,internal=false){linear_extrude(height=h,twist=360*h/tp,slices=ceil(h/tp*22),convexity=12)polygon([for(a=[0:8:352])let(r=tr+(internal?tc:0)+(tm-tr)*tooth(a,internal?8:0))[r*cos(a),r*sin(a)]]);}
seat=ball_d/2+ball_clearance; bc=43; cap_h=17;
module cup_raw(){difference(){union(){cylinder(r=tr,h=bc-.6);translate([0,0,21])thread(20);}
 translate([0,0,bc])sphere(r=seat);
 side(90)polygon([[-12.5,-eps],[12.5,-eps],[18.6,8.5],[-18.6,8.5]]);
 translate([0,0,6.5])rotate([0,90,0])cylinder(d=6.3,h=90,center=true);
 }}
// The side screw pushes the ball up into the retaining cap. Its bore sits
// below the collar, so the screw stays accessible with the collar installed.
lock_z=19.4;
lock_face=43;
lock_pitch=2.5;
lock_length=38;
module lock_thread(h, internal=false){
 clearance=internal?.40:0;
 linear_extrude(height=h,twist=360*h/lock_pitch,
  slices=ceil(h/lock_pitch*24),convexity=12)
  polygon([for(a=[0:8:352])
   let(r=4+clearance+tooth(a,internal?8:0)) [r*cos(a),r*sin(a)]]);
}
module locking_cup(){
 difference(){
  union(){
   cup_raw();
   intersection(){
    translate([29,0,lock_z])rotate([0,90,0])cylinder(r=6.8,h=lock_face-29);
    translate([28,-7,12])cube([16,14,13]);
   }
  }
  translate([lock_face+lock_pitch,0,lock_z])rotate([0,-90,0])
   lock_thread(42.5,true);
 }
}
module locking_screw(){
 union(){
  cylinder(r=10,h=5,$fn=12);
  translate([0,0,5-eps])lock_thread(lock_length+eps);
  translate([0,0,5+lock_length-eps])cylinder(r1=4,r2=2.8,h=2);
 }
}
// Upper retaining ring slides over the narrow ball stem before fitting the hub.
// Keep the flange shoulder at z=4.6 for the existing collar. Raise the
// underside so the collar can preload the ball before the cap hits the cup.
module cap_raw(){
 flange_bottom=1.8;
 flange_top=4.6;
 difference(){
  union(){
   translate([0,0,flange_bottom])cylinder(r=33.5,h=flange_top-flange_bottom);
   translate([0,0,flange_top-eps])cylinder(r=27.7,h=cap_h-flange_top+eps);
  }
  sphere(r=seat);
  cylinder(r=20.5,h=cap_h+1);
 }
}
// Collar screws onto the outside of the cup and presses the cap flange down.
module collar(){difference(){union(){cylinder(r=42,h=24);for(a=[0:45:315])rotate([0,0,a])translate([40,0,0])cylinder(r=3,h=24);}
 translate([0,0,-tp])thread(25,true);translate([0,0,19.9])cylinder(r=28.4,h=5);translate([0,0,-eps])cylinder(r1=37,r2=34.5,h=1.5);}}
module ball_raw(){union(){sphere(d=ball_d);translate([0,0,19])cylinder(d=16,h=27);hull(){translate([0,0,40])cylinder(d=16,h=1);translate([-10,-10,45])cube([20,20,1]);}translate([-10,-10,45])cube([20,20,17]);}}
module ball(){difference(){ball_raw();translate([0,0,52])rotate([0,90,0])cylinder(d=6.3,h=24,center=true);}}
// Tray hub. Captive wing dovetails slide in from each side. Snap pins retain them.
module dovetail_void(x){translate([x,0,62])side(100)polygon([[-8.6,0],[8.6,0],[5.6,6.2],[-5.6,6.2]]);}
module hub_raw(){difference(){union(){translate([-49,-48,57])cube([98,96,11]);translate([-15,-15,45])cube([30,30,13]);}
 translate([-10.3,-10.3,44])cube([20.6,20.6,18.5]);
 translate([0,0,52])rotate([0,90,0])cylinder(d=6.3,h=34,center=true);
 for(x=[-30,30])dovetail_void(x);
 for(y=[-26,26])translate([30,y,56])cylinder(d=6.3,h=14);
 }}
// Wing: central bridge + long padded bearing rail; 216 mm front-to-back.
// The laptop rear projects approx 18 mm beyond the rear rail end.
module wing_raw(){difference(){union(){
 translate([-106,112,0])cube([216,22,8]);
 for(x=[-30,30]){
 translate([x-13,4,0])cube([26,115,8]);
 linear_extrude(8)polygon([[x-13,85],[x-32,112],[x+32,112],[x+13,85]]);
 translate([x,24,-6])side(40)polygon([[-8,0],[8,0],[5,6.05],[-5,6.05]]);
 }
 translate([-106,112,7.95])cube([216,22,7]);
 translate([104,109,14.9])cube([6,28,16]);
 // Short side stops sized for 326 mm laptop + 4 mm clearance.
 for(x=[-90,80]){translate([x-7,131,8])cube([14,39,7]);translate([x-7,165,14.9])cube([14,5,10]);}
 }translate([30,26,-7])cylinder(d=6.3,h=17);}}
// Split-tip pins: tool-free secondary retention, not primary load-bearing members.
module snap_pin(L){difference(){union(){cylinder(d=11,h=3);translate([0,0,2.9])cylinder(d=5.8,h=L+1);translate([0,0,L+1.8])cylinder(d1=5.8,d2=7.1,h=1.4);translate([0,0,L+3.15])cylinder(d1=7.1,d2=4.6,h=2.1);}translate([-.65,-4,L-3])cube([1.3,8,10]);}}
module base(){translate([16,0,bw/2])rotate([90,0,0])base_raw();}
module cup(){cup_raw();}
module cap(){translate([0,0,cap_h])rotate([180,0,0])cap_raw();}
module hub(){translate([0,0,-45])hub_raw();}
module wing_left(){translate([106,-4,6])wing_raw();}
module wing_right(){translate([106,170,6])mirror([0,1,0])wing_raw();}
module ball_print(){translate([0,0,62])rotate([180,0,0])ball();}
module pin_cup(){snap_pin(68);}
module pin_hub(){snap_pin(30);}
module pin_wing(){snap_pin(19);}
module rail_test(){linear_extrude(16)difference(){translate([0,16])circle(r=rc+4.5);translate([0,16])circle(r=rc);translate([-10.2,-5])square([20.4,21.1]);}}
module thread_test(){difference(){thread(10);cylinder(r=30,h=12);}translate([80,0,0])difference(){cylinder(r=40,h=10);translate([0,0,-tp])thread(20,true);}}
module assembly(){
 color("BurlyWood")for(x=[0,pitch])translate([x,0,cz])rotate([90,0,0])cylinder(d=rail_d,h=350,center=true);
 color("#34383c")base_raw();
 translate([px,0,pz]){
 color("#555b60")cup_raw();color("#777e84")translate([0,0,27.7])collar();
 translate([0,0,bc]){color("#44494d")cap_raw();
 rotate([0,0,20])rotate([0,30,0]){color("#888d93")ball();color("#34383c")hub_raw();color("#41474e")translate([0,0,68]){wing_raw();mirror([0,1,0])wing_raw();}
 color([.65,.67,.7,.65])translate([-130,-163,83])cube([234,326,17]);
 }} }}

// Compact V4: 40 mm pivot, 55 mm forward offset, four removable tray spokes.
// All dimensions mm. Existing 21 mm / 70 mm rail standard unchanged.
k=.8; pivot_x=125; deck=91; bridge_w=42;
// The lower foot dovetail slides across the bridge. Both dovetails have pins.
module foot_key(tol=0){polygon([[-8-tol,-.1],[8+tol,-.1],[12+tol,7.5+tol],[-12-tol,7.5+tol]]);}
module bridge_top_key(tol=0){
 polygon([[-9.6-tol,-.1],[9.6+tol,-.1],[14.4+tol,6.4+tol],[-14.4-tol,6.4+tol]]);
}
module compact_bridge_raw(){difference(){union(){side(bridge_w)union(){
polygon([[-15,74.5],[-15,91],[150,91],[150,66],[102,66],[88,82],[-15,82]]);
for(x=[0,70])translate([x,74.5])circle(r=15.5);
translate([pivot_x,deck])bridge_top_key();
}}for(x=[0,70])side(bridge_w+2)rail_void(x);
translate([pivot_x,0,66])side(bridge_w+2)foot_key(.30);
for(z=[71.1,96.2])translate([pivot_x,0,z])rotate([0,90,0])cylinder(d=5.1,h=120,center=true);
}}
module compact_foot_raw(){difference(){side(42)union(){polygon([[-33,0],[33,0],[17,66],[-17,66]]);translate([0,66])foot_key();}side(44)polygon([[-19,9],[19,9],[8,49],[-8,49]]);translate([0,0,71.1])rotate([0,90,0])cylinder(d=5.1,h=75,center=true);}}
module compact_bridge(){rotate([90,0,0])compact_bridge_raw();}
module compact_foot(){compact_foot_raw();}
// Keyed hub: four radial sockets. Angles chosen to support a 326 x 234 base.
angles=[50,-50,130,-130]; hub_h=20; tongue_w=16; tongue_h=10; socket_r=19; end_r=42;
module compact_hub_raw(){difference(){union(){translate([-13,-13,0])cube([26,26,hub_h]);for(a=angles)rotate([0,0,a])translate([10,-12,0])cube([end_r-10,24,hub_h]);}
translate([-8.25,-8.25,-.1])cube([16.5,16.5,14.1]);
translate([0,0,5.6])rotate([0,90,0])cylinder(d=5.1,h=32,center=true);
for(a=angles)rotate([0,0,a]){translate([socket_r-.35,-tongue_w/2-.25,4.8])cube([end_r-socket_r+1,tongue_w+.5,tongue_h+.45]);translate([30,0,-.1])cylinder(d=5.1,h=hub_h+.2);translate([30,0,17.3])cylinder(d=9.1,h=3);}
}}
// Print arms flat. Front pair has retaining lips at actual front edge.
module spoke_raw(front=false){difference(){union(){translate([socket_r,-tongue_w/2,5])cube([end_r-socket_r+2,tongue_w,tongue_h]);
translate([end_r+.05,-10,5])cube([(front?181:166)-end_r-.05,20,15]);
if(front){hull(){translate([172,-10,5])cube([9,20,15]);rotate([0,0,-50])translate([116,128,5])cube([7,22,15]);}rotate([0,0,-50])translate([117,128,19.9])cube([6,22,13]);}
else translate([149,-12,5])cube([17,24,15]);
}translate([30,0,4])cylinder(d=5.1,h=12);}}
module spoke_front(){spoke_raw(true);}
module spoke_front_mirror(){mirror([0,1,0])spoke_raw(true);}
module spoke_rear(){spoke_raw(false);}
module compact_hub(){compact_hub_raw();}
module compact_pin(L){scale(k)snap_pin(L/k);}
module compact_assembly(){
color("BurlyWood")for(x=[0,70])translate([x,0,74.5])rotate([90,0,0])cylinder(d=21,h=350,center=true);
color("#383b40")compact_bridge_raw();color("#383b40")translate([pivot_x,0,0])compact_foot_raw();
translate([pivot_x,0,deck]){color("#41464c")scale(k)cup_raw();color("#66696f")translate([0,0,k*27.7])scale(k)collar();translate([0,0,k*bc]){color("#44494d")scale(k)cap_raw();color("#888b91")scale(k)ball();translate([0,0,k*45]){color("#41464c")compact_hub_raw();for(a=angles)rotate([0,0,a])color("#41464c")if(a==-50)mirror([0,1,0])spoke_raw(true);else spoke_raw(a==50);color([.65,.67,.7,.35])translate([-117,-163,20])cube([234,326,17.9]);}}}}
if(part=="bridge")compact_bridge();else if(part=="foot")compact_foot();else if(part=="hub")compact_hub();else if(part=="front_left")spoke_front();else if(part=="front_right")spoke_front_mirror();else if(part=="rear_arm")spoke_rear();else if(part=="cup40")scale(k)cup();else if(part=="cup40_lock")scale(k)locking_cup();else if(part=="screw40")scale(k)locking_screw();else if(part=="cap40")scale(k)cap();else if(part=="collar40")scale(k)collar();else if(part=="ball40")scale(k)ball_print();else if(part=="pin_long")compact_pin(58);else if(part=="pin_hub40")compact_pin(26);else if(part=="pin_arm")compact_pin(20);else if(part=="rail_test")rail_test();else if(part=="thread_test40")scale(k)thread_test();else if(part=="assembly")compact_assembly();
