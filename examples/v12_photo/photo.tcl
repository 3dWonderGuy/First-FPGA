# Turns a picture (.bmp) into photo.mem, the text file that the circuit reads.
# In Vivado's Tcl Console:
#     source /path/to/photo.tcl
#     photo_to_mem /path/to/picture.bmp /path/to/photo.mem
proc photo_to_mem {bmp mem} {
    set f [open $bmp rb]; set d [read $f]; close $f
    if {[string range $d 0 1] ne "BM"} { error "This is not a .bmp file" }
    binary scan $d @10i start
    binary scan $d @18iissi width height planes bits packed
    if {$bits != 24 && $bits != 32} { error "Save it as a 24-bit .bmp. This one has $bits bits" }
    if {$packed != 0 && $packed != 3} { error "This .bmp is compressed. Save it without compression" }
    set bytes [expr {$bits / 8}]
    set line  [expr {($width * $bytes + 3) / 4 * 4}]
    set tall  [expr {abs($height)}]

    # 16 steps of each colour are few. This pattern mixes neighbours, so that you see more
    set mix {0 8 2 10  12 4 14 6  3 11 1 9  15 7 13 5}
    set f [open $mem w]
    for {set y 0} {$y < 240} {incr y} {
        set row [expr {$y * $tall / 240}]
        if {$height > 0} { set row [expr {$tall - 1 - $row}] }   ;# most files begin at the bottom
        for {set x 0} {$x < 320} {incr x} {
            set at [expr {$start + $row * $line + ($x * $width / 320) * $bytes}]
            binary scan $d @${at}cu3 bgr
            lassign $bgr b g r
            set m [expr {[lindex $mix [expr {($y % 4) * 4 + $x % 4}]] * 17 + 8}]
            puts -nonewline $f [format %x%x%x [expr {($r*16 + $m) / 272}] [expr {($g*16 + $m) / 272}] [expr {($b*16 + $m) / 272}]]
            if {$x % 4 == 3} { puts $f "" }                          ;# four dots in each line
        }
    }
    close $f
    puts "Done: $width x $tall dots became 320 x 240 in $mem"
}
