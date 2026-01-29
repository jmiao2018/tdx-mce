echo 1 > /sys/kernel/debug/tracing/events/kvmmmu/kvm_mmu_set_spte/enable
echo 65536 >  /sys/kernel/debug/tracing/buffer_size_kb
echo 1 > /sys/kernel/debug/tracing/tracing_on
echo > /sys/kernel/debug/tracing/trace

