TOP = module_top

###########
# Linting #
###########

sources.f: Bender.yml Bender.lock
	rm sources.f || true
	bender script flist-plus -t rtl -t synthesis > $@

SLANG_SUPRESS := .bender/...,rtl/vendored/...

SLANG_LINT_FLAGS := --top $(TOP) --timescale 1ns/1ps \
                    -Wno-duplicate-definition \
					-Wno-case-redundant-default \
                    --suppress-warnings $(SLANG_SUPPRESS) \
                    -Weverything -Werror

VERILATOR_LINT_FLAGS := --lint-only --top-module $(TOP) +define+ASSERTS_OFF

YOSYS_LINT_LOG := yosys_lint.log

.PHONY: lint
lint: lint-slang lint-synth lint-verilator lint-zsbl

.PHONY: lint-slang
lint-slang: sources.f
	slang -f sources.f $(SLANG_LINT_FLAGS)

SYNTH_LINT_ALLOW := 

.PHONY: lint-synth
lint-synth: sources.f
	@yosys -p "plugin -i slang; \
	           read_slang -F sources.f --top $(TOP) -Wno-unknown-warning-option; \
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

.PHONY: sim
sim:
	make -C target/sim all

.PHONY: directed-run
directed-run:
	make -C verif/directed run

.PHONY: regression
regression:
	make lint
	make -C verif/directed run

.PHONY: clean
clean:
	make -C target/sim clean
	rm -f sources.f
