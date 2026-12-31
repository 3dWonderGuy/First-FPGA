# Prints the boot mode the board started in: 0 = JTAG, 1 = QSPI, 5 = SD.
connect
after 1000
targets -set -nocase -filter {name =~ "APU*"}
puts "BOOT_MODE [expr {[mrd -force -value 0xF800025C] & 7}]"
disconnect
exit
