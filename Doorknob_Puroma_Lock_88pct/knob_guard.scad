// Exterior-only knob cover, original cavity at exactly 88% scale.
// millimeters. 'A' and 'B' are different parts; use one each.
part = "A"; // A, B, assembly, shell
print_orientation = true;
$fn = 64;
s = 0.88;
seam = 38.20000076*s;
// Keep the entire shell and crop just the projecting zip-tie ears.
// x=0 is original shell center (original x=4.25).
module shell() {
    intersection() {
        translate([-4.25*s,0,-seam]) scale([s,s,s]) import("original_shell.stl",convexity=10);
        translate([-33.22,-50,-40]) cube([66.44,65,40.01]);
    }
}
hinge_x=-42;
hinge_r=6.5;
pin_d=4.5;
lock_x=44;
lock_y=-18.5;
lock_d=8;
lock_tab_t=6.5;
// Local z<=0 for either half before mirror.
module cy(y,len,r) { translate([hinge_x,y,0]) rotate([-90,0,0]) cylinder(h=len,r=r); }
module hinge_segment(y,len) {
    difference() {
        union() {
            cy(y,len,hinge_r);
            hull() {
                translate([-33.8,y,-7.0]) cube([4.0,len,6.6]);
                translate([hinge_x-1.5,y,-5.7]) cube([4.5,len,5.3]);
            }
        }
        cy(y-0.1,len+0.2,pin_d/2);
    }
}
module lock_tab() {
    difference(){
        hull() {
            translate([lock_x,lock_y,-lock_tab_t-.3]) cylinder(h=lock_tab_t,r=10);
            translate([29.8,lock_y-9,-lock_tab_t-.3]) cube([4.8,18,lock_tab_t]);
        }
        translate([lock_x,lock_y,-lock_tab_t-.4]) cylinder(h=lock_tab_t+.2,d=lock_d);
    }
}
module local_half(which) {
    union() {
        shell();
        lock_tab();
        if(which=="A") {
            hinge_segment(-33,8);
            hinge_segment(-13,8);
        } else {
            hinge_segment(-24.6,11.2);
        }
    }
}
module assembly_half(which){
    if(which=="A") local_half("A");
    else mirror([0,0,1]) local_half("B");
}
// Broad closed face sits on the bed; support external attachments.
module orient() { translate([0,0,5.5*s]) rotate([-90,0,0]) children(); }
if(part=="A" || part=="B") {
    if(print_orientation) orient() assembly_half(part);
    else assembly_half(part);
} else if(part=="assembly") {
    color("steelblue") assembly_half("A");
    color("orange") assembly_half("B");
} else if(part=="shell") shell();
// Optional inspection modes (closed/open intersection and illustrative padlock).
opening_angle = 90;
module open_B(a){ translate([hinge_x,0,0]) rotate([0,-a,0]) translate([-hinge_x,0,0]) assembly_half("B"); }
// Simplified padlock envelope: 6.35 mm rod, 23 mm internal width,
// 27 mm internal height, 44 x 22 x 47 body; not a manufacturer CAD file.
module mock_lock(){
    // Shackle threads through z-axis tab hole, second leg toward +x.
    // Body top at z=-12.0; rod ends at z=+13 approx.
    d=6.35; r=d/2; c=23+d; leg=15.5; top=-12;
    color("silver") union(){
        translate([lock_x,lock_y,top]) cylinder(h=leg,r=r);
        translate([lock_x+c,lock_y,top]) cylinder(h=leg,r=r);
        translate([lock_x+c/2,lock_y,top+leg]) rotate([90,0,0]) rotate_extrude(angle=180,$fn=64) translate([c/2,0,0]) circle(r=r,$fn=32);
    }
    color([.18,.18,.20]) translate([lock_x+c/2-22,lock_y-11,top-47]) cube([44,22,47]);
}
if(part=="collision") intersection(){ assembly_half("A"); open_B(opening_angle); }
if(part=="lock_collision") intersection(){ union(){assembly_half("A");assembly_half("B");} mock_lock(); }
if(part=="preview") { color([.26,.52,.69]) assembly_half("A");color([.78,.56,.27]) assembly_half("B");mock_lock(); }
if(part=="open_preview") { color([.26,.52,.69]) assembly_half("A"); color([.78,.56,.27]) open_B(opening_angle); }
module mock_hinge_pin(){
    color("silver") union(){
        cy(-35,32,2);
        cy(-36,1.8,3.6);
        translate([hinge_x,-3,0]) rotate([-90,0,0]) cylinder(h=3.2,r=3.5,$fn=6);
    }
}
if(part=="preview" || part=="open_preview") mock_hinge_pin();
