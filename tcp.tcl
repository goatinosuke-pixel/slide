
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

# Create TCP sender and receiver
set tcp [new Agent/TCP]
$ns attach-agent $n0 $tcp

set sink [new Agent/TCPSink]
$ns attach-agent $n1 $sink

$ns connect $tcp $sink

# Set window size and packet size
$tcp set window_ 4
$tcp set packetSize_ 500

# Generate FTP traffic
set ftp [new Application/FTP]
$ftp attach-agent $tcp

# Set packet colour
$ns color 1 Blue
$tcp set fid_ 1

# Schedule events
$ns at 0.5 "$ftp start"
$ns at 4.0 "$ftp stop"
$ns at 5.0 "finish"

# Run simulation
$ns run
