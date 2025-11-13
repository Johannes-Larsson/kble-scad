module keyswitch(x,y,w,h) {
    mount_diff = (pitch-mount_size)/2;
    cutout_diff = (pitch-$bottom_cutout)/2;

    clearance_height = 0.5; // add this much clearance on top and bottom of switch
    clearance_width = 4; // cut this much clearance towards center

    translate([x*pitch,y*pitch,0]) {
        // switch cutout
        translate([mount_diff, mount_diff, bottom_clearance])
            cube([mount_size,mount_size,$plate_thickness+e]);

        // clearance cutouts around switch mount hole
        translate([mount_diff, mount_diff-clearance_height, bottom_clearance])
            cube([clearance_width,mount_size+2*clearance_height,$plate_thickness+e]);
        translate([mount_diff+mount_size-clearance_width, mount_diff-clearance_height, bottom_clearance])
            cube([clearance_width,mount_size+2*clearance_height,$plate_thickness+e]);

        // bottom clerance
        translate([-(w-1)/2*pitch+cutout_diff, -(h-1)/2*pitch+cutout_diff, -e])
            cube_r($bottom_cutout*w,$bottom_cutout*h,bottom_clearance+2*e,2);
    }
}
