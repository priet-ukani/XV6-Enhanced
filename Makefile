XV6_DIR := initial-xv6/src
SCHEDULER ?= RR
TOOLPREFIX ?= riscv64-unknown-elf-

.PHONY: xv6 qemu clean help

xv6:
	$(MAKE) -C $(XV6_DIR) TOOLPREFIX=$(TOOLPREFIX) SCHEDULER=$(SCHEDULER) kernel/kernel fs.img

qemu: xv6
	$(MAKE) -C $(XV6_DIR) TOOLPREFIX=$(TOOLPREFIX) SCHEDULER=$(SCHEDULER) qemu

clean:
	$(MAKE) -C $(XV6_DIR) clean

help:
	@echo "make xv6 SCHEDULER=RR|FCFS|MLFQ  Build the kernel and filesystem image"
	@echo "make qemu SCHEDULER=RR|FCFS|MLFQ Run xv6 in QEMU"
	@echo "make clean                     Remove generated build output"
