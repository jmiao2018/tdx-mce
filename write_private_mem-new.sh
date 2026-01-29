#!/usr/bin/env bash
set -ue

[ `id -u` -ne "0" ] && echo "Must run with root privilege" && exit 0
[ "$#" -ne "1" ] && echo -e "Usage: ${0##.*/} va \n\tva - virtual address" && exit 0

DEBUG_FS=`cat /proc/mounts | grep debugfs | cut -d ' ' -f2 | head -1`
TRACE_FILE="${DEBUG_FS}/tracing/trace"

# Enable the trace event
#echo 1 > /sys/kernel/debug/tracing/events/kvmmmu/kvm_mmu_set_spte/enable
#echo 65536 >  /sys/kernel/debug/tracing/buffer_size_kb
let "GPA = $1 & 0xfffffffffffff000"
let "offset = $1 & 0xfff"

# Make sure GPA is hex format leading with '0x'
GPA=$(printf "0x%x" $GPA)
let "GFN = $GPA >> 12"

# Remove the leading '0x'
GFN=$(printf "%x" $GFN)
echo "GPA=$GPA GFN=$GFN"
grep -P "gfn $GFN spte [[:xdigit:]]+" $TRACE_FILE
PADDR=$(grep -Po "gfn $GFN spte [[:xdigit:]]+" $TRACE_FILE | cut -d" " -f 4)

# Only 51~12 bits are valid, 11~0 bits are flags
#PADDR=$((16#$PADDR & 0xFFFFFFFFFF000))

PADDR=$(echo "obase=16; ibase=16; $PADDR & FFFFFFFFFF000" | bc)
echo $PADDR	
PADDR=$(printf "0x%x" $PADDR)
[ -z "$PADDR" ] && echo "failed to find physical address for virtual address $1" && exit 1

let "PADDR |= $offset"
PADDR=$(printf "0x%x" $PADDR)
echo "PADDR=$PADDR"

./devmem2 $PADDR w
printf "Start to inject physical address 0x%x ...\n" $PADDR
echo "Start doing error injection!"

./devmem2 $PADDR w 0xcdcdcdcd
echo "Done"
