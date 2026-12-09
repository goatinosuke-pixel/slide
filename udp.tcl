
# Create simulator
set ns [new Simulator]

# Create trace files
set nf [open out.nam w]
$ns namtrace-all $nf
set tf [open out.tr w]
$ns trace-all $tf

# Finish procedure
proc finish {} {
    global ns nf tf
    $ns flush-trace
    close $nf
    close $tf
    exec nam out.nam &
    exit 0
}

# Create nodes
set n0 [$ns node]
set n1 [$ns node]

# Create link
$ns duplex-link $n0 $n1 1Mb 100ms DropTail

# Create DATA flow
set udp [new Agent/UDP]
$ns attach-agent $n0 $udp

set sink [new Agent/LossMonitor]
$ns attach-agent $n1 $sink

$ns connect $udp $sink

# Create reverse ACK flow
set ack [new Agent/UDP]
$ns attach-agent $n1 $ack

set receiver [new Agent/LossMonitor]
$ns attach-agent $n0 $receiver

$ns connect $ack $receiver

# Set DATA and ACK colours
$ns color 1 Blue
$ns color 2 Green
$udp set fid_ 1
$ack set fid_ 2

# Initialize window and counters
set window 4
set sent 0
set received 0

# Send multiple packets within window
proc sendData {} {
    global ns udp sink ack receiver
    global window sent received

    while {$received < [$sink set npkts_]} {
        $ack send 40
        incr received
    }

    set acknowledged [$receiver set npkts_]

    while {$sent < 10 && $sent - $acknowledged < $window} {
        $udp send 500
        incr sent
    }

    if {$acknowledged < 10} {
        $ns at [expr {[$ns now] + 0.01}] "sendData"
    }
}

# Schedule events
$ns at 0.5 "sendData"
$ns at 5.0 "finish"

# Run simulation
$ns run
