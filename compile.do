# compilation du projet
if {[file exists work]} { vdel -lib work -all }
vlib work
vmap work work

vcom -93 -work work CPU_archi.vhd
vcom -93 -work work Devices_base.vhd
vcom -93 -work work Full_archi_base.vhd
