module keyswitch(x,y,w,h) {
    tolerance = 0.05;
    real_mount_size = mount_size + tolerance;

    mount_diff = (pitch-real_mount_size)/2;
    cutout_diff = (pitch-$bottom_cutout)/2;

    translate([x*pitch,y*pitch,0]) {
        // switch cutout
        translate([mount_diff, mount_diff, bottom_clearance])
            cube([real_mount_size,real_mount_size,$plate_thickness+e]);

        // bottom clerance
        translate([-(w-1)/2*pitch+cutout_diff, -(h-1)/2*pitch+cutout_diff, -e])
            cube_r($bottom_cutout*w,$bottom_cutout*h,bottom_clearance+2*e,2);
    }
}
