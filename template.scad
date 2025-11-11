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

$fn=10;
e=0.01;
pitch=19.05;
mount_size=14;

// User Params
$margin=2; // extra space around edges of plate
$corner_rad=3; // plate corner radius
$plate_thickness=1; // thickness of main plate part
$tot_thickness = 9; // total thickness of the whole part. for pcbs: 5 mm, for handwiring, more than 8.5
$bottom_cutout=18; // side length of cutout under each switch. is scaled by keycap width/height

// helpers
bottom_clearance=$tot_thickness-$plate_thickness;
tot_width  = $margin*2+({{plate.w}}-1)*pitch+$bottom_cutout;
tot_height = $margin*2+({{plate.h}}-1)*pitch+$bottom_cutout;
cutout_diff = ($bottom_cutout-mount_size)/2;

translate([0,tot_height,0])
difference() {
    // main body
    translate([0,-{{plate.h}}*pitch,0])
        cube_r(tot_width,tot_height,$tot_thickness,$corner_rad);
{% for key in keys %}
    {%- set w = key[2] %}
    {%- set h = key[3] %}
    {%- set x =  key[0]+(w-1)/2 %}
    {%- set y = -1-key[1]-(h-1)/2 %}
    // switch at {{x}}, {{y}} size is {{w}}x{{h}}
    // switch cutout
    translate([$margin+{{x}}*pitch+cutout_diff, $margin+{{y}}*pitch+cutout_diff, bottom_clearance])
        cube([mount_size,mount_size,$plate_thickness+e]);

    // bottom clerance
    translate([$margin+{{x-(w-1)/2}}*pitch, $margin+{{y-(h-1)/2}}*pitch, -e])
        cube_r($bottom_cutout*{{w}},$bottom_cutout*{{h}},bottom_clearance+2*e,2);
{% endfor %}
}