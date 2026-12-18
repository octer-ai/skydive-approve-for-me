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
	./Tests/control.zsh
	./test.sh
	./test-approve.sh
	./test-hello.sh
	./test-focus.sh
	./test-stale.sh
	./test-desktop.sh

.PHONY: start stop status start-approve start-reply stop-approve stop-reply
start: all
	./scripts/control.zsh start

stop status:
	./scripts/control.zsh $@

start-approve: SkyApprove
	./scripts/control.zsh start SkyApprove

start-reply: SkyHello
	./scripts/control.zsh start SkyHello

stop-approve:
	./scripts/control.zsh stop SkyApprove

stop-reply:
	./scripts/control.zsh stop SkyHello
