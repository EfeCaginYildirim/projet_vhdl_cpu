# simulation du programme 2
do compile.do

vsim -gprogramme=2 work.test_archi_base

add wave -divider "Unite de commande"
add wave /test_archi_base/clk
add wave /test_archi_base/processeur/CPU_state
add wave -radix hex /test_archi_base/processeur/CP
add wave -radix hex /test_archi_base/processeur/RI
add wave -divider "Unite de traitement"
add wave -radix hex /test_archi_base/processeur/B
add wave -radix hex /test_archi_base/processeur/C
add wave -radix hex /test_archi_base/processeur/Accu
add wave -radix hex /test_archi_base/processeur/Temp
add wave -radix hex /test_archi_base/processeur/Sortie_ALU
add wave /test_archi_base/processeur/Flag_Z
add wave -divider "Bus systeme"
add wave /test_archi_base/ale
add wave /test_archi_base/rd
add wave /test_archi_base/wr
add wave -radix hex /test_archi_base/D
add wave -radix hex /test_archi_base/Adr_buf
add wave /test_archi_base/csrom
add wave /test_archi_base/csram1
add wave /test_archi_base/csram2
add wave /test_archi_base/csram3
add wave -divider "Memoires"
add wave -radix hex /test_archi_base/ram1/memoire
add wave -radix hex /test_archi_base/ram2/memoire
add wave -radix hex /test_archi_base/ram3/memoire

run 70 us
wave zoom full
