SWIFTC ?= swiftc
SWIFTFLAGS ?= -O

.PHONY: all test
all: ApproveProbe SkyApprove SkyHello

ApproveProbe: ProbeCore.swift ApproveProbe.swift
	$(SWIFTC) $(SWIFTFLAGS) $^ -o $@

SkyApprove: ProbeCore.swift ApproveAction.swift SkyApprove.swift
	$(SWIFTC) $(SWIFTFLAGS) $^ -o $@

SkyHello: SkyHello.swift DesktopMessages.swift Receipt.swift Monitor.swift
	$(SWIFTC) $(SWIFTFLAGS) $^ -o $@

test: all
	./test.sh
	./test-approve.sh
	./test-hello.sh
	./test-focus.sh
	./test-stale.sh
	./test-desktop.sh
