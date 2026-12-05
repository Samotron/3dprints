// Magnet-free Gridfinity baseplate for two DeskShelf A06 rail clips. mm.
// Print one baseplate and two clip adapters. Dry-fit the adapters on their
// clips before gluing their keyed faces to the plate underside.
use <../a06/compact.scad>

part="baseplate"; // [baseplate,clip_adapter,catchall,cable_tray,phone_stand,headphone_stand,notebook_rack,assembly]
cells=5;
grid=42;
size=cells*grid;
floor_h=3.3;
pocket_h=5;
$fn=32;
eps=.02;

// Gridfinity socket: 0.35 mm relief, then the 0.7 / 1.8 / 2.15 mm profile.
module rounded_square(width,radius){
 offset(r=radius)square(width-2*radius,center=true);
}
module socket_slice(z,inset){
 translate([0,0,z])linear_extrude(eps)
  rounded_square(grid-.1-2*inset,4-inset);
}
module bin_socket(){
 levels=[[0,2.85],[.35,2.85],[1.05,2.15],[2.85,2.15],[5,0]];
 for(i=[0:len(levels)-2])hull(){
  socket_slice(levels[i][0],levels[i][1]);
  socket_slice(levels[i+1][0],levels[i+1][1]);
 }
}
key_depth=.8;
key_width=3;
key_length=14;
key_clearance=.25;
key_positions=[24,106];
module key_slots(z){
 for(x=key_positions)
  translate([x-key_width/2-key_clearance,-key_length/2-key_clearance,z])
   cube([key_width+2*key_clearance,key_length+2*key_clearance,key_depth+eps]);
}
module baseplate(base_floor=floor_h){
 difference(){
  translate([-size/2,-size/2,0])cube([size,size,base_floor+pocket_h]);
  for(y=[-clip_spacing/2,clip_spacing/2])
   translate([-plate_x,y,0])key_slots(-eps);
  for(x=[0:cells-1],y=[0:cells-1])
   translate([(x+.5)*grid-size/2,(y+.5)*grid-size/2,base_floor])bin_socket();
 }
}

// Adapter coordinates match the existing bridge. The long glue face
// transfers load across both rails instead of supporting only at the key.
adapter_h=10;
key_x=125;
deck_z=91;
pin_z=96.2-deck_z;
plate_x=65;
clip_spacing=126;
module adapter_raw(){
 difference(){
  union(){
   translate([-12,-21,0])cube([159,42,adapter_h]);
   for(x=key_positions)
    translate([x-key_width/2,-key_length/2,adapter_h-eps])
     cube([key_width,key_length,key_depth-.15+eps]);
  }
  translate([key_x,0,0])side(44)bridge_top_key(.30);
  translate([key_x,0,pin_z])rotate([0,90,0])cylinder(d=5.1,h=46,center=true);
 }
}
module clip_adapter(){
 // Side-on keeps the dovetail channel vertical and the keys off the bed.
 translate([12,adapter_h+key_depth,21])rotate([90,0,0])adapter_raw();
}
// The trays each use one A06 hook, centred along the tray width.
module accessory_tray(cables=false){
 tray_length=171;
 tray_width=64;
 tray_h=cables?20:14;
 wall=2.5;
 bottom=3.3;
 difference(){
  union(){
   difference(){
    translate([-18,-tray_width/2,0])cube([tray_length,tray_width,tray_h]);
    translate([-18+wall,-tray_width/2+wall,bottom])
     cube([tray_length-2*wall,tray_width-2*wall,tray_h]);
   }
   if(!cables)
    for(x=[36,93])
     translate([x,-tray_width/2+wall-eps,bottom-eps])
      cube([wall,tray_width-2*wall+2*eps,7]);
  }
  if(cables)
   for(x=[-20,148],y=[-16,16])
    translate([x,y-5,bottom+4])cube([7,10,tray_h]);
  key_slots(-eps);
 }
}

// These accessories share the same glue surface and locating slots.
module keyed_accessory(width){
 difference(){
  union(){
   translate([-18,-width/2,0])cube([171,width,5]);
   children();
  }
  key_slots(-eps);
 }
}

module phone_stand(){
 keyed_accessory(94)
 difference(){
  union(){
   // Lean the device back 22 degrees from vertical.
   side(84)polygon([[68,4.9],[112,4.9],[82,79],[73,79]]);
   translate([130,-42,4.9])cube([5,84,12]);
  }
  // Centre opening leaves access to the charging port.
  translate([129,-10,4.8])cube([8,20,15]);
 }
}

module headphone_stand(){
 keyed_accessory(64)
 side(48)polygon([
  [92,4.9],[134,4.9],[126,90],[147,124],[147,136],
  [143,142],[134,138],[117,139],[105,144],[98,139],
  [98,126],[108,100],[108,48]
 ]);
}

module notebook_rack(){
 keyed_accessory(90)
 // Three pairs of fins leave two 26 mm slots.
 for(x=[44,77,110],y=[-34,12])
  translate([x,y,4.9])
   side(22)polygon([[0,0],[7,0],[7,41],[5,46],[2,46],[0,41]]);
}

module assembly(){
 for(y=[-clip_spacing/2,clip_spacing/2]){
  translate([0,y,0])compact_bridge_raw();
  translate([key_x,y,0])compact_foot_raw();
  translate([0,y,deck_z])adapter_raw();
 }
 translate([plate_x,0,deck_z+adapter_h])baseplate();
}

if(part=="baseplate")baseplate();
else if(part=="clip_adapter")clip_adapter();
else if(part=="catchall")accessory_tray();
else if(part=="cable_tray")accessory_tray(true);
else if(part=="phone_stand")phone_stand();
else if(part=="headphone_stand")headphone_stand();
else if(part=="notebook_rack")notebook_rack();
else if(part=="assembly")assembly();
