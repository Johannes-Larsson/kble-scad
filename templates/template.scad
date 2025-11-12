module cube_r(x,y,z,r,center=false) {
    if (!center)  {
        translate([r,0,0])
            cube([x-2*r,y,z],center=false);
        translate([0,r,0])
            cube([x,y-2*r,z],center=false);

        translate([r,r,0])
            cylinder(h=z,r=r);
        translate([x-r,r,0])
            cylinder(h=z,r=r);
        translate([r,y-r,0])
            cylinder(h=z,r=r);
        translate([x-r,y-r,0])
            cylinder(h=z,r=r);
    } else {
        cube([x-2*r,y,z],center=true);
        cube([x,y-2*r,z],center=true);

        translate([-x/2+r,-y/2+r,-z/2])
            cylinder(h=z,r=r);
        translate([x/2-r,-y/2+r,-z/2])
            cylinder(h=z,r=r);
        translate([-x/2+r,y/2-r,-z/2])
            cylinder(h=z,r=r);
        translate([x/2-r,y/2-r,-z/2])
            cylinder(h=z,r=r);
    }
}

module keyswitch(x,y,w,h) {
    mount_diff = (pitch-mount_size)/2;
    cutout_diff = (pitch-$bottom_cutout)/2;

    translate([x*pitch,y*pitch,0]) {
        // switch cutout
        translate([mount_diff, mount_diff, bottom_clearance])
            cube([mount_size,mount_size,$plate_thickness+e]);

        // bottom clerance
        translate([-(w-1)/2*pitch+cutout_diff, -(h-1)/2*pitch+cutout_diff, -e])
            cube_r($bottom_cutout*w,$bottom_cutout*h,bottom_clearance+2*e,2);
    }
}

$fn=10;
e=0.01;
pitch=19.05;
mount_size=14;

// User Params
$margin=2; // extra space around edges of plate
$corner_rad=5; // plate corner radius
$wire_relief=5; // depth of cut on bottom for handwiring
$plate_thickness=1; // thickness of main plate part
$tot_thickness = 10; // total thickness of the whole part. for pcbs: 5 mm, for handwiring, more than 8.5
$bottom_cutout=18; // side length of cutout under each switch. is scaled by keycap width/height

// helpers
bottom_clearance=$tot_thickness-$plate_thickness;
tot_width  = $margin*2+({{plate.w}})*pitch;
tot_height = $margin*2+({{plate.h}})*pitch;

difference() {
    difference() {
        // main body
        cube_r(tot_width,tot_height,$tot_thickness,$corner_rad);

        translate([$margin,$margin,0]) {
{% for key in keys %}
    {%- set w = key[2] %}
    {%- set h = key[3] %}
    {%- set x = key[0]+(w-1)/2 %}
    {%- set y = key[1]-(h-1)/2 %}
            keyswitch({{x}},{{y}},{{w}},{{h}});
{% endfor %}
        }
    }
    // wire cutout
    translate([$margin,$margin,-e])
        cube_r(tot_width-$margin*2, tot_height-$margin*2,$wire_relief+e,2);
}