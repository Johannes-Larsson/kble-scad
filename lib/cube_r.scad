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
