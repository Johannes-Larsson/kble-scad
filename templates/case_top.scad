include <../lib/cube_r.scad>
include <../lib/keyswitch.scad>

$fn=30;
e=0.01;
pitch=19.05;
mount_size=14;

// User Params
$margin=3; // extra space around edges of plate
mount_margin=$margin+3; // cut in this much for plate mounting
$corner_rad=5; // plate corner radius
$wire_relief=5; // depth of cut on bottom for handwiring
$plate_thickness=1.5; // thickness of main plate part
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

        // cut away edges to produce only plate
        difference() {
            translate([-e,-e,-e])
            cube_r(tot_width+e*2,tot_height+e*2,bottom_clearance,$corner_rad);
            translate([mount_margin,mount_margin,-e])
                cube_r(tot_width-mount_margin*2, tot_height-mount_margin*2, bottom_clearance+e, 1);
        }

        translate([$margin,$margin,0]) {
{% for key in keys %}
    {%- set w = key[2] %}
    {%- set h = key[3] %}
    {%- set x = key[0]+(w-1)/2 %}
    {%- set y = key[1]-(h-1)/2 %}
            keyswitch({{x}},{{y}},{{w}},{{h}});
{% endfor %}
        }

        // wire cutout
        translate([$margin,$margin,-e])
            cube_r(tot_width-$margin*2, tot_height-$margin*2,$wire_relief+e,2);
    
    }
}

{% for s in screws %}
    {%- set x = s[0] %}
    {%- set y = s[1] %}
translate([{{x}}*pitch+$margin,{{y}}*pitch+$margin,0])
    difference() {
        cylinder(r=2.5,h=$tot_thickness);
        cylinder(r=1.5,h=$tot_thickness-$plate_thickness);
    }
{% endfor %}

// shadow line
depth = 1;
height = 1;
translate([0,0,$tot_thickness-$plate_thickness-height+e]) {
    difference() {
        cube_r(tot_width, tot_height, height+e, $corner_rad);

        translate([depth,depth,0])
            cube_r(tot_width-depth*2, tot_height-depth*2, height+e, $corner_rad);
    }
}
