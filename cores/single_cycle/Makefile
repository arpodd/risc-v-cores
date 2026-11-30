# Makefile for cores/single_cycle (QuestaSim)
#
# Usage:
#   make sim                 compile + run in batch mode (default testbench)
#   make wave                compile + open the GUI with all signals in the wave window
#   make sim TB=regfile_tb   pick a testbench by its top module name
#   make clean               remove build outputs
#
# Run from this core's directory: paths in files.f are relative to here.
# Convention: testbench module <name>_tb lives in tb/<name>_tb.sv

TB      ?= regfile_tb
TB_SRC  := tb/$(TB).sv
RTL_F   := files.f
LIB     := work
LOG     := sim.log

# Under WSL, Windows programs must be called with .exe; elsewhere the plain name works.
ifneq ($(findstring microsoft,$(shell uname -r 2>/dev/null | tr A-Z a-z)),)
EXE := .exe
endif
VLIB := vlib$(EXE)
VLOG := vlog$(EXE)
VSIM := vsim$(EXE)

VLOG_FLAGS := -sv -timescale 1ns/1ps -lint
VSIM_FLAGS := -voptargs=+acc

.PHONY: all compile sim wave clean

all: sim

$(LIB):
	$(VLIB) $(LIB)

compile: $(LIB)
	$(VLOG) $(VLOG_FLAGS) -work $(LIB) -f $(RTL_F) $(TB_SRC)

# vsim exits 0 even after $fatal/$error, so the log is checked to decide pass/fail.
sim: compile
	$(VSIM) -c $(VSIM_FLAGS) -l $(LOG) $(LIB).$(TB) -do "log -r /*; run -all; quit -f"
	@if grep -qE '\*\* (Error|Fatal)' $(LOG); then \
		echo "TEST FAILED: $(TB) (see $(LOG))"; exit 1; \
	else \
		echo "TEST PASSED: $(TB)"; \
	fi

wave: compile
	$(VSIM) $(VSIM_FLAGS) $(LIB).$(TB) -do "add wave -r /*; run -all"

clean:
	rm -rf $(LIB) transcript *.wlf $(LOG)
