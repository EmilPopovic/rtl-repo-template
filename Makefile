TOP = module_top

###########
# Linting #
###########

sources.f: Bender.yml Bender.lock
	rm -f sources.f
	bender script flist-plus -t rtl -t synthesis > $@

SLANG_SUPPRESS := .bender/...,rtl/vendored/...

SLANG_LINT_FLAGS := --top $(TOP) --timescale 1ns/1ps \
                    -Wno-duplicate-definition \
                    -Wno-case-redundant-default \
                    --suppress-warnings $(SLANG_SUPPRESS) \
                    -Weverything -Werror

VERILATOR_LINT_FLAGS := --lint-only --top-module $(TOP) +define+ASSERTS_OFF

YOSYS_LINT_LOG := yosys_lint.log

.PHONY: lint
lint: lint-slang lint-synth lint-verilator

.PHONY: lint-slang
lint-slang: sources.f
	slang -f sources.f $(SLANG_LINT_FLAGS)

# Extended regex of synthesis warnings in rtl/ that are accepted
SYNTH_LINT_ALLOW := ^$$

.PHONY: lint-synth
lint-synth: sources.f
	@yosys -p "read_slang -F sources.f --top $(TOP) -Wno-unknown-warning-option; \
	           hierarchy -check -top $(TOP)" > $(YOSYS_LINT_LOG) 2>&1 \
	    || { tail -20 $(YOSYS_LINT_LOG); exit 1; }
	@if grep 'warning:' $(YOSYS_LINT_LOG) | grep '^rtl/' | grep -vE '$(SYNTH_LINT_ALLOW)' > /dev/null; then \
	    echo 'synthesis warnings in rtl/:'; \
	    grep 'warning:' $(YOSYS_LINT_LOG) | grep '^rtl/' | grep -vE '$(SYNTH_LINT_ALLOW)'; \
	    exit 1; \
	fi
	@echo 'lint-synth: no synthesis warnings in rtl/'

.PHONY: lint-verilator
lint-verilator: sources.f
	verilator $(VERILATOR_LINT_FLAGS) verilator_lint.vlt -f sources.f


##############
# Simulation #
##############

# Build every testbench in target/sim (TRACE=1 to dump FST waveforms)
.PHONY: sim
sim:
	$(MAKE) -C target/sim all

# Build and run every testbench, exits non-zero if any fails
.PHONY: directed-run
directed-run:
	$(MAKE) -C verif/directed run

.PHONY: regression
regression:
	$(MAKE) lint
	$(MAKE) directed-run


##########
# Xilinx #
##########

# Out-of-context synthesis for utilization and timing, needs Vivado on PATH
.PHONY: xilinx
xilinx:
	$(MAKE) -C target/xilinx synth


.PHONY: clean
clean:
	$(MAKE) -C target/sim clean
	$(MAKE) -C verif/directed clean
	rm -f sources.f $(YOSYS_LINT_LOG)
