# AnyKernel3 Ramdisk Mod Script
# osm0sis @ xda-developers

## AnyKernel setup
# begin properties
properties() { '
kernel.string=Doranobii LXC Kernel
do.devicecheck=1
do.modules=0
do.systemless=1
do.cleanup=1
do.cleanuponabort=0
device.name1=ugglite
device.name2=ugg
device.name3=ulysse
device.name4=
device.name5=
supported.versions=
supported.patchlevels=
'; } # end properties

# shell variables
block=/dev/block/bootdevice/by-name/boot;
is_slot_device=0;
ramdisk_compression=auto;

## AnyKernel methods (DO NOT CHANGE)
. tools/ak3-core.sh;

## AnyKernel file attributes
set_perm_recursive 0 0 755 644 $ramdisk/*;
set_perm_recursive 0 0 750 750 $ramdisk/init* $ramdisk/sbin;

# ================= KERNEL UI =================
ui_print " "
ui_print " ======================================="
ui_print "        D O R A N O B I I  L X C"
ui_print " ======================================="
ui_print "  Version    : 1"
ui_print "  Build Date : 2025-12-31T20:04:37+07:00"
ui_print "  Author     : Wildan Hermawan"
ui_print "  GitHub     : github.com/Kaioxen"
ui_print "  SELinux    : Permissive (TESTING)"
ui_print " ======================================="
ui_print "  Thanks     : @KudProject & AnyKernel"
ui_print " "

## AnyKernel install
dump_boot;

# begin ramdisk changes

# init.rc
backup_file init.rc;
replace_string init.rc "cpuctl cpu,timer_slack" \
"mount cgroup none /dev/cpuctl cpu" \
"mount cgroup none /dev/cpuctl cpu,timer_slack";

# init.tuna.rc
backup_file init.tuna.rc;
insert_line init.tuna.rc "nodiratime barrier=0" after "mount_all /fstab.tuna" \
"\tmount ext4 /dev/block/platform/omap/omap_hsmmc.0/by-name/userdata /data remount nosuid nodev noatime nodiratime barrier=0";
append_file init.tuna.rc "bootscript" init.tuna;

# fstab.tuna
backup_file fstab.tuna;
patch_fstab fstab.tuna /system ext4 options \
"noatime,barrier=1" \
"noatime,nodiratime,barrier=0";
patch_fstab fstab.tuna /cache ext4 options \
"barrier=1" \
"barrier=0,nomblk_io_submit";
patch_fstab fstab.tuna /data ext4 options \
"data=ordered" \
"nomblk_io_submit,data=writeback";
append_file fstab.tuna "usbdisk" fstab;

# end ramdisk changes

write_boot;

# bye
ui_print " "
ui_print " ===== Installation Completed ====="
ui_print " "
## end install
