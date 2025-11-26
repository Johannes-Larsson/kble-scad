include <../lib/cube_r.scad>

$fn=30;
e=0.01;
pitch=19.05;
mount_size=14;

// User Params
$margin=3; // extra space around edges of plate. will also be wall thickness of case
$corner_rad=5; // plate corner radius
$tot_thickness = 10; // total thickness of the inside cavity. for pcbs: 5 mm, for handwiring, more than 8.5
$bottom_thickness=2; // thickness of case bottom

// this is for M3 countersunk screws
$screw_head_rad=6.25/2;
$thread_clearance_r=3.5/2;

// helpers
tot_width  = $margin*2+({{plate.w}})*pitch;
tot_height = $margin*2+({{plate.h}})*pitch;

difference() {
    difference() {
        // main body
        cube_r(tot_width,tot_height,$tot_thickness+$bottom_thickness,$corner_rad);

        // cut inner space
        translate([$margin, $margin, $bottom_thickness])
            cube_r(tot_width-$margin*2, tot_height-$margin*2, $tot_thickness+e, $corner_rad);
        
        // shadow line
        depth = 1.5;
        height = 2;
        difference() {
            translate([0,0,$tot_thickness+$bottom_thickness-height])
                cube_r(tot_width, tot_height, height+e, $corner_rad);

            translate([depth,depth,$tot_thickness+$bottom_thickness-height])
                cube_r(tot_width-depth*2, tot_height-depth*2, height+e*2, $corner_rad);
        }

{% for s in screws %}
    {%- set x = s[0] %}
    {%- set y = s[1] %}
        translate([{{x}}*pitch+$margin,{{y}}*pitch+$margin,-e])
            cylinder(r1=$screw_head_rad,r2=$thread_clearance_r,h=$bottom_thickness+2*e);
{% endfor %}
    }
}