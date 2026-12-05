// Original accessories for the A06 two-rail system. Dimensions in mm.
// Print bodies flat and glue a keyed clip adapter into the locating slots.
use <../gridfinity/gridfinity.scad>
use <../a06/compact.scad>

part="controller_cradle"; // [controller_cradle,tablet_stand,speaker_platform,bookend,pencil_cup,sticky_note_tray,document_holder,side_document_holder,watch_stand,earbud_tray,charger_puck_tray,cup_holder,coaster,glasses_tray,photo_holder,nut_mount,led_puck_tray,cable_organizer]
$fn=64;
eps=.02;
charger_d=58;
led_d=60;
cup_d=84;
tablet_depth=19;

module rect_tray(width,depth,rim_h,wall=3){
 difference(){
  translate([65-depth/2,-width/2,4.9])cube([depth,width,rim_h+.1]);
  translate([65-depth/2+wall,-width/2+wall,5])cube([depth-2*wall,width-2*wall,rim_h+eps]);
 }
}

module round_tray(d,rim_h,notch_width=0){
 difference(){
  translate([65,0,4.9])cylinder(d=d+6,h=rim_h+.1);
  translate([65,0,5])cylinder(d=d,h=rim_h+eps);
  if(notch_width>0)
   translate([65+d/2-1,-notch_width/2,5])cube([6,notch_width,rim_h+eps]);
 }
}

module controller_cradle(){
 keyed_accessory(154){
  for(y=[-48,48]) translate([0,y,0])
   side(33)polygon([[64,4.9],[127,4.9],[127,31],[120,34],[113,23],[92,26],[74,39],[64,38]]);
 }
}

module tablet_stand(){
 keyed_accessory(168){
  side(158)polygon([[43,4.9],[99,4.9],[63,94],[52,94]]);
  for(y=[-52,52])
   translate([99+tablet_depth,y-20,4.9])cube([6,40,15]);
 }
}

module speaker_platform(){
 keyed_accessory(126)rect_tray(126,144,4);
}

module bookend(){
 keyed_accessory(72){
  translate([0,18,0])side(7)polygon([[24,4.9],[98,4.9],[98,113],[90,113]]);
  translate([75,16,4.9])cube([23,13,108]);
 }
}

module pencil_cup(){
 keyed_accessory(76)round_tray(64,72);
}

module sticky_note_tray(){
 keyed_accessory(86)
 difference(){
  rect_tray(84,84,12);
  translate([101,-16,5])cube([9,32,13]);
 }
}

module document_holder(side_facing=false){
 keyed_accessory(side_facing?174:112)
 rotate([0,0,side_facing?90:0])
 translate(side_facing?[0,-65,0]:[0,0,0]){
  side(side_facing?143:104)polygon([[46,4.9],[66,4.9],[50,55],[43,55]]);
  translate([72,(side_facing?-69:-50),4.9])cube([5,(side_facing?138:100),18]);
 }
}

module watch_stand(){
 keyed_accessory(56)
 side(36)polygon([[52,4.9],[91,4.9],[83,36],[72,55],[57,55],[52,46],[63,35]]);
}

module glasses_tray(){
 keyed_accessory(164){
  rect_tray(164,65,8);
  translate([0,0,0])side(15)polygon([[49,4.9],[82,4.9],[67,22],[60,22]]);
 }
}

module photo_holder(){
 keyed_accessory(102){
  side(90)polygon([[60,4.9],[71,4.9],[66,21],[61,21]]);
  side(90)polygon([[73.5,4.9],[82,4.9],[82,12],[71.3,12]]);
 }
}

module nut_mount(){
 keyed_accessory(58)
 difference(){
  translate([65,0,4.9])cylinder(d=34,h=16);
  // Slide a 1/4-20 hex nut in from the front under the retaining roof.
  translate([65,0,10])cylinder(d=13.2,h=6,$fn=6);
  translate([65,-5.8,10])cube([18,11.6,6]);
  translate([65,0,6])cylinder(d=6.8,h=16);
 }
}

module cable_organizer(){
 keyed_accessory(65)
 difference(){
  translate([32,-30,4.9])cube([70,60,15]);
  for(y=[-21,-7,7,21]){
   translate([31,y,12])rotate([0,90,0])cylinder(d=8,h=72);
   translate([31,y-2.5,12])cube([72,5,9]);
  }
 }
}

if(part=="controller_cradle")controller_cradle();
else if(part=="tablet_stand")tablet_stand();
else if(part=="speaker_platform")speaker_platform();
else if(part=="bookend")bookend();
else if(part=="pencil_cup")pencil_cup();
else if(part=="sticky_note_tray")sticky_note_tray();
else if(part=="document_holder")document_holder();
else if(part=="side_document_holder")document_holder(true);
else if(part=="watch_stand")watch_stand();
else if(part=="earbud_tray")keyed_accessory(70)rect_tray(64,80,9);
else if(part=="charger_puck_tray")keyed_accessory(charger_d+10)round_tray(charger_d,4,10);
else if(part=="cup_holder")keyed_accessory(cup_d+10)round_tray(cup_d,26,18);
else if(part=="coaster")keyed_accessory(cup_d+10)round_tray(cup_d,3);
else if(part=="glasses_tray")glasses_tray();
else if(part=="photo_holder")photo_holder();
else if(part=="nut_mount")nut_mount();
else if(part=="led_puck_tray")keyed_accessory(led_d+10)round_tray(led_d,3,10);
else if(part=="cable_organizer")cable_organizer();
