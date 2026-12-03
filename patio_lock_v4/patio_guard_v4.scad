/* V4 photo-informed prototype with independent indexed end stops. Millimeters.
  A/B split at y=0. x from edge of thumbturn housing toward grip; z=0 estimated thumbturn pivot.
  Not security rated; not for occupied doors/escape routes. Actual geometry is unmeasured.
  Select size="M"/"L"/"S", part="A"/"B"/"assembly"/"exploded"/"demo"/"couponA"/"couponB".
  For STL print exports, print_pose=true puts door-facing edges down (supports and brim needed).
*/
size="M";
part="assembly";
print_pose=false;
print_angle=40;
$fn=48;
wall=4.5;
seam=0.65;
s=seam/2;
// Aperture across x; shifts range to cover inferred gap and grip width.
Xinner=size=="S"?30:size=="L"?23:27;
Xouter=size=="S"?62:size=="L"?71:65;
Yhole=size=="S"?13:size=="L"?20:16.5;
Yclear=size=="L"?25:22;
Yout=Yclear+wall;
Xhi=Xouter+wall;
Xthroat=1.5;
ztop=55;
zbottom=-33;
clo=30;
chi=51;
collar_h=chi-clo;
Xh=Xhi+6.5;
hr=6;
hole_pin=4.6;
hinge_gap=0.85;
k=(collar_h-2*hinge_gap)/3;
// Padlock ears: stacked horizontal plates; one from each shell half.
// Position outside the positive-y exterior so the lock hangs beside the housing.
tab_x=13;
tab_y=Yout+17;
tab_t=5;
tab_gap=0.65;
shackle_hole=8;
tab_halfw=11.5;
tab_low=ztop+1;
tab_high=tab_low+tab_t+tab_gap;
// Upper and lower end caps intentionally leave grip openings; lower edge shortened for handle curvature.
cap_bottom_x=10;
eps=0.08;
module bx(x1,x2,y1,y2,z1,z2){translate([x1,y1,z1])cube([x2-x1,y2-y1,z2-z1]);}
module collar_band(z1=clo,z2=chi){
 // Rectangular fit envelope, generous because depth and curvature are unknown.
 bx(Xinner-wall,Xinner,s,Yout,z1,z2);
 bx(Xouter,Xhi,s,Yout,z1,z2);
 bx(Xinner,Xouter,Yhole,Yout,z1,z2);
}
module knuckle(z1,z2){difference(){union(){
 translate([Xh,0,z1])cylinder(h=z2-z1,r=hr);
 bx(Xhi-1,Xh+0.7,s,s+wall,z1,z2);
 }translate([Xh,0,z1-eps])cylinder(h=z2-z1+2*eps,d=hole_pin);}}
module side_lug_A(){difference(){union(){
 // Lower ear, supported directly by positive-side shell.
 hull(){bx(Xthroat,tab_x+tab_halfw,Yout-wall,Yout+1,tab_low,tab_low+tab_t);
 translate([tab_x,tab_y,tab_low])cylinder(h=tab_t,r=tab_halfw);}
 hull(){bx(Xthroat,tab_x+tab_halfw,Yout-wall,Yout,ztop-wall,ztop);
 bx(Xthroat,tab_x+tab_halfw,Yout-wall,Yout+1,tab_low,tab_low+0.6);}
 }translate([tab_x,tab_y,tab_low-eps])cylinder(h=tab_t+2*eps,d=shackle_hole);}}
module side_lug_B(){difference(){union(){
 // Upper ear, connected to the negative shell by a bridge above the cover.
 hull(){bx(Xthroat,tab_x+tab_halfw,-Yout,-Yout+wall,tab_high,tab_high+tab_t);
 translate([tab_x,tab_y,tab_high])cylinder(h=tab_t,r=tab_halfw);}
 hull(){bx(Xthroat,tab_x+tab_halfw,-Yout,-Yout+wall,ztop-wall,ztop);
 bx(Xthroat,tab_x+tab_halfw,-Yout,-Yout+wall,tab_high,tab_high+0.6);}
 }translate([tab_x,tab_y,tab_high-eps])cylinder(h=tab_t+2*eps,d=shackle_hole);}}
module positive_half(which=0){union(){
 // Large continuous outer face; outside of grip closed, door-side throat open.
 bx(Xthroat,Xhi,Yclear,Yout,zbottom,ztop);
 bx(Xouter,Xhi,s,Yout,zbottom,ztop);
 // End shields. The lower cap is short to leave clearance for the lower curved grip.
 bx(Xthroat,20,s,Yout,ztop-wall,ztop);
 bx(Xthroat,cap_bottom_x,s,Yout,zbottom,zbottom+wall);
 collar_band();
 if(which==0){knuckle(clo,clo+k);knuckle(chi-k,chi);}else{knuckle(clo+k+hinge_gap,chi-k-hinge_gap);}
 }}
// Indexable external stop rails. The M5 stop screws are independent on each half;
// they do not fasten the halves together. Do NOT put a single through bolt across both.
stop_x=22;
stop_y=Yclear+8;
stop_d=5.6;
top_positions=[92,100,108,116,124,132];
bottom_positions=[-44,-52,-60,-68,-76];
module stop_rail(){difference(){union(){
 // upper dogleg clears the original side-mounted locking lug
 bx(29,54,Yclear,stop_y,47,69.5);
 hull(){bx(29,54,Yclear,stop_y,69,70);bx(9,35,Yclear,stop_y,81,82);}
 bx(9,35,Yclear,stop_y,81,139);
 // lower extension seats against existing wall, with an overlap of 7 mm
 bx(9,35,Yclear,stop_y,-83,-26);
 }for(z=concat(top_positions,bottom_positions))
 translate([stop_x,stop_y+eps,z])rotate([90,0,0])cylinder(d=stop_d,h=8+2*eps);
 }}
module A(){union(){positive_half(0);side_lug_A();stop_rail();}}
module B(){union(){mirror([0,1,0])positive_half(1);side_lug_B();mirror([0,1,0])stop_rail();}}
// Optional nonstructural protective sleeves. Add rubber or heat-shrink to avoid marking.
// Length chosen to keep ends on their own side of the split; hardware must be measured.
sleeve_d=12; sleeve_len=17;
module sleeve(){difference(){cylinder(d=sleeve_d,h=sleeve_len);translate([0,0,-eps])cylinder(d=5.5,h=sleeve_len+2*eps);}}
// Default positions only for illustrative handle, not prescribed for the actual door.
stop_top=124;stop_bottom=-68;
module ref_stops(){for(z=[stop_top,stop_bottom])for(sign=[-1,1]){
 // M5 x 30 screw including plain washer and an inner nut shown schematically.
 color("silver")translate([stop_x,sign*(stop_y+1),z])rotate([sign*90,0,0])cylinder(d=5,h=30);
 color("silver")translate([stop_x,sign*(stop_y+1),z])rotate([-sign*90,0,0])cylinder(d=9.5,h=3);
 color("silver")translate([stop_x,sign*Yclear,z])rotate([sign*90,0,0])cylinder(d=9.2,h=4,$fn=6);
 color("#4a4a4a")translate([stop_x,sign*(Yclear-4),z])rotate([sign*90,0,0])sleeve();
 }}
module outA(){if(print_pose)rotate([0,0,print_angle])translate([0,0,-Xthroat])rotate([0,-90,0])A();else A();}
module outB(){if(print_pose)rotate([0,0,print_angle])translate([0,0,-Xthroat])rotate([0,-90,0])B();else B();}
module fit_coupon(which=0){if(which==0)collar_band(0,8);else mirror([0,1,0])collar_band(0,8);}
module ref_handle(){
 // Purely illustrative, not part of printable STL. Model is not a scan of the handle.
 color([.88,.86,.80,.65]){
 translate([-25,-12,-84])cube([25,24,179]);
 // Circular-arc approximation; roughly 175 mm tall, 60 mm projection past base edge.
 for(a=[-90:4:86])hull(){for(b=[a,a+4])translate([-5+58*cos(b),0,31+80*sin(b)])scale([11.5,11,11.5])sphere(r=1,$fn=20);}
 hull(){translate([0,0,0])sphere(r=4.5);translate([21,0,-24])sphere(r=5.5);}
 }}
module ref_lock(){
 // Illustrative shackle plane y-z; one leg through aligned vertical holes.
 d=6.35; pitch=29.5; r=pitch/2; bz=tab_low-2; cz=tab_high+tab_t+2;
 color("silver"){
 for(yy=[tab_y,tab_y+pitch])translate([tab_x,yy,bz])cylinder(d=d,h=cz-bz);
 for(a=[0:6:174])hull(){for(b=[a,a+6])translate([tab_x,tab_y+r-r*cos(b),cz+r*sin(b)])sphere(d=d,$fn=20);}
 }
 color([.16,.17,.19])translate([tab_x-11,tab_y-7,bz-50])cube([22,44,50]);
 }
if(part=="A")outA();
else if(part=="B")outB();
else if(part=="couponA")fit_coupon(0);
else if(part=="couponB")fit_coupon(1);
else if(part=="sleeve")sleeve();
else if(part=="stop_handle_intersection")intersection(){ref_stops();ref_handle();}
else if(part=="intersection")intersection(){A();B();}
else if(part=="handle_intersection")intersection(){union(){A();B();}ref_handle();}
else if(part=="lock_intersection")intersection(){union(){A();B();}ref_lock();}
else if(part=="exploded"){
 color("#497E9A")translate([0,18,0])A();
 color("#D5AD6D")translate([0,-18,0])B();
}
else{
 if(part=="demo"){ref_handle();ref_lock();ref_stops();}
 color("#497E9A")A(); color("#D5AD6D")B();
}
