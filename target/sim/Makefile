# cpp/tb_<top>.cpp  C++ testbench, built against module <top>
# rtl/tb_<name>.sv  SystemVerilog testbench, module tb_<name> is the top
# rtl/*.sv          other files here (sim wrappers, models) go into every testbench
#
# Binaries land in build/<tb>/<tb>. TRACE=1 dumps FST waveforms.
# Building also writes build/compile_commands.json for VS Code IntelliSense.

CPP_TBS := $(basename $(notdir $(wildcard cpp/tb_*.cpp)))
SV_TBS  := $(basename $(notdir $(wildcard rtl/tb_*.sv)))
SIM_RTL := $(filter-out rtl/tb_%,$(wildcard rtl/*.sv))

VFLAGS := --timescale 1ns/1ps -j 0 --assert -Wno-fatal ../../verilator_lint.vlt
ifeq ($(TRACE),1)
VFLAGS += --trace-fst +define+TRACE
endif

.PHONY: all clean compile_commands $(CPP_TBS) $(SV_TBS)
all: $(CPP_TBS) $(SV_TBS)

sources.f: ../../Bender.yml ../../Bender.lock
	mkdir -p build
	bender script flist-plus -t rtl -t simulation > $@

$(CPP_TBS): sources.f compile_commands
	verilator --cc --exe --build $(VFLAGS) --top-module $(@:tb_%=%) --Mdir build/$@ -o $@ \
		-f sources.f $(SIM_RTL) cpp/$@.cpp

$(SV_TBS): sources.f
	verilator --binary $(VFLAGS) --top-module $@ --Mdir build/$@ -o $@ \
		-f sources.f $(SIM_RTL) rtl/$@.sv

# Records the absolute path of the nix compiler, so IntelliSense does not depend
# on the environment VS Code was started with
CXX_PATH := $(shell command -v $(CXX))
VL_ROOT  := $(shell verilator --getenv VERILATOR_ROOT)
VM_TRACE := $(if $(filter 1,$(TRACE)),1,0)

compile_commands: sources.f
	@{ echo '['; sep=' '; for t in $(CPP_TBS); do \
	    echo "$$sep{\"directory\": \"$(CURDIR)\", \"file\": \"$(CURDIR)/cpp/$$t.cpp\", \"command\": \"$(CXX_PATH) -std=gnu++17 -DVM_TRACE=$(VM_TRACE) -I$(CURDIR)/build/$$t -I$(VL_ROOT)/include -I$(VL_ROOT)/include/vltstd -c cpp/$$t.cpp\"}"; \
	    sep=','; \
	done; echo ']'; } > build/compile_commands.json

clean:
	rm -rf build sources.f *.fst
