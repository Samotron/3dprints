// Original modular desk shelf; millimetres. Print the end frames flat.
/* [Output] */
part = "plate"; // [plate,frame,test,assembly]
/* [Shelf] */
rail_length = 590;
rail_d = 21;
rail_clearance = 0.45; // diametral allowance, tune after test
pitch = 50;
rail_count = 4;
rail_top = 85;
frame_thickness = 18;
end_margin = 17;
ring_wall = 4.5;
foot_width = 42;
plate_gap = 6;
/* [Hidden] */
$fn=96;
bore=rail_d+rail_clearance;
axis_y=rail_top-rail_d/2;
frame_depth=2*end_margin+(rail_count-1)*pitch;
frame_height=axis_y+bore/2+ring_wall;
band_bottom=axis_y-bore/2-ring_wall;
assert(rail_count>=2 && pitch>bore+2*ring_wall);
assert(2*end_margin>=bore+2*ring_wall);
assert(rail_length>2*frame_thickness+20);
module profile(){
    difference(){
        union(){
            translate([0,band_bottom]) square([frame_depth,frame_height-band_bottom]);
            polygon([[0,0],[foot_width,0],[foot_width,7],[27,7],[34,band_bottom+2],[0,band_bottom+2]]);
            translate([frame_depth,0]) mirror([1,0,0]) polygon([[0,0],[foot_width,0],[foot_width,7],[27,7],[34,band_bottom+2],[0,band_bottom+2]]);
        }
        for(i=[0:rail_count-1]) translate([end_margin+i*pitch,axis_y]) circle(d=bore);
    }
}
module frame(){
    difference(){
        linear_extrude(frame_thickness) profile();
        // Small radial pilot holes for optional 3 x 12 mm screws into dowels.
        for(i=[0:rail_count-1]) translate([end_margin+i*pitch,frame_height+0.1,frame_thickness/2]) rotate([90,0,0]) cylinder(d=3.2,h=ring_wall+1);
    }
}
module test(){
    difference(){
        cylinder(d=bore+2*ring_wall,h=9);
        translate([0,0,-1]) cylinder(d=bore,h=11);
    }
}
module assembly(){
    // assembly axes: depth X, height Y, shelf width Z
    color("#35383c") {translate([0,0,5]) frame(); translate([0,0,rail_length-5-frame_thickness]) frame();}
    color("#c5a477") for(i=[0:rail_count-1]) translate([end_margin+i*pitch,axis_y,0]) cylinder(d=rail_d,h=rail_length);
}
if(part=="frame") frame();
else if(part=="test") test();
else if(part=="plate") {frame(); translate([0,frame_height+plate_gap,0]) frame();}
else if(part=="assembly") assembly();
