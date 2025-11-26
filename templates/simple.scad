include <../lib/cube_r.scad>
include <../lib/keyswitch.scad>

$fn=20;
e=0.01;
pitch=19.05;
mount_size=14;

// User Params
$margin=2; // extra space around edges of plate
$corner_rad=5; // plate corner radius
$wire_relief=0; // depth of cut on bottom for handwiring
$plate_thickness=1.5; // thickness of main plate part
$tot_thickness = 5; // total thickness of the whole part. for pcbs: 5 mm, for handwiring, more than 8.5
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