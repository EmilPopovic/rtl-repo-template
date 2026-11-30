# Out-of-context Vivado implementation of the top module, for utilization and
# timing numbers. Vivado is not provided by the nix shell and must be on PATH.
#
#   make synth            synthesis only, quick utilization estimate
#   make impl             place and route, real timing
#   make report           print the summary of the last run
#   make impl PART=xc7a35tcpg236-1 CLK_PERIOD_NS=5

REPO_ROOT     := $(abspath ../..)
BUILD         ?= build
PART          ?= xc7z020clg400-1
TOP           ?= module_top
CLK_PORT      ?= clk_i
CLK_PERIOD_NS ?= 10.0
VIVADO        ?= vivado

FLIST := $(BUILD)/sources.f
XDC   := $(wildcard constraints/*.xdc)

VIV_ENV = OUTDIR=$(CURDIR)/$(BUILD) FLIST=$(CURDIR)/$(FLIST) PART=$(PART) TOP=$(TOP) \
          CLK_PORT=$(CLK_PORT) CLK_PERIOD_NS=$(CLK_PERIOD_NS) XDC="$(abspath $(XDC))"

.PHONY: all
all: impl

$(BUILD):
	mkdir -p $@

$(FLIST): $(REPO_ROOT)/Bender.yml $(REPO_ROOT)/Bender.lock | $(BUILD)
	cd $(REPO_ROOT) && bender script flist-plus -t rtl -t synthesis -t fpga -t xilinx \
		> $(CURDIR)/$@

.PHONY: synth impl
synth impl: $(FLIST) $(XDC) | $(BUILD)
	$(VIV_ENV) STAGE=$@ $(VIVADO) -mode batch -notrace -nojournal \
		-log $(BUILD)/vivado_$@.log -source scripts/ooc.tcl

.PHONY: report
report:
	@cat $(BUILD)/reports/summary.txt

.PHONY: clean
clean:
	rm -rf $(BUILD) .Xil clockInfo.txt
