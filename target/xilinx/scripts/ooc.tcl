# Out-of-context synthesis and implementation of $TOP.
# Driven by target/xilinx/Makefile through environment variables.

set outdir $::env(OUTDIR)
set top    $::env(TOP)
set part   $::env(PART)
set stage  $::env(STAGE)
set period $::env(CLK_PERIOD_NS)
set clk    $::env(CLK_PORT)

file mkdir $outdir/reports

# Split the bender flist into include dirs, defines and sources
set incdirs {}
set defines {}
set files   {}
set fh [open $::env(FLIST)]
foreach line [split [read $fh] "\n"] {
    set line [string trim $line]
    if {$line eq ""} continue
    if {[string match "+incdir+*" $line]} {
        lappend incdirs [string range $line 8 end]
    } elseif {[string match "+define+*" $line]} {
        lappend defines [string range $line 8 end]
    } else {
        lappend files $line
    }
}
close $fh

create_project -in_memory -part $part
read_verilog -sv $files

# Clock on the top-level port, HD.CLK_SRC tells the out-of-context flow the
# clock arrives from a global buffer, as it would in a full design
set xdc [open $outdir/ooc_clock.xdc w]
puts $xdc "create_clock -name clk -period $period \[get_ports $clk\]"
puts $xdc "set_property HD.CLK_SRC BUFGCTRL_X0Y0 \[get_ports $clk\]"
close $xdc
read_xdc -mode out_of_context $outdir/ooc_clock.xdc
foreach f $::env(XDC) { read_xdc -mode out_of_context $f }

set synth_args [list -top $top -part $part -mode out_of_context]
if {[llength $incdirs]} { lappend synth_args -include_dirs $incdirs }
foreach d $defines      { lappend synth_args -verilog_define $d }
synth_design {*}$synth_args

write_checkpoint -force $outdir/post_synth.dcp
report_utilization    -file $outdir/reports/synth_util.rpt
report_timing_summary -file $outdir/reports/synth_timing.rpt

if {$stage eq "impl"} {
    opt_design
    place_design
    phys_opt_design
    route_design
    write_checkpoint -force $outdir/post_route.dcp
    report_utilization    -file $outdir/reports/util.rpt
    report_timing_summary -file $outdir/reports/timing.rpt
}

# Summary: resources and the clock the design would close at
set luts [llength [get_cells -hierarchical -quiet -filter {PRIMITIVE_GROUP == LUT}]]
set ffs  [llength [get_cells -hierarchical -quiet -filter {PRIMITIVE_GROUP == FLOP_LATCH}]]
set brams [llength [get_cells -hierarchical -quiet -filter {PRIMITIVE_GROUP == BLOCKRAM}]]
set dsps [llength [get_cells -hierarchical -quiet -filter {PRIMITIVE_SUBGROUP == DSP}]]

set path [get_timing_paths -quiet -delay_type max]
if {[llength $path]} {
    set wns  [get_property SLACK $path]
    set fmax [format "%.1f" [expr {1000.0 / ($period - $wns)}]]
} else {
    set wns  "n/a"
    set fmax "n/a"
}

set fh [open $outdir/reports/summary.txt w]
puts $fh "$top  part $part  stage $stage"
puts $fh "LUT $luts  FF $ffs  BRAM $brams  DSP $dsps"
puts $fh "clock $period ns  WNS $wns ns  Fmax $fmax MHz"
if {$stage eq "synth"} { puts $fh "(post-synthesis timing is an estimate, run impl for real numbers)" }
close $fh

set fh [open $outdir/reports/summary.txt]
puts [read $fh]
close $fh
