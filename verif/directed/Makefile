SIM   := ../../target/sim
TESTS := $(basename $(notdir $(wildcard $(SIM)/cpp/tb_*.cpp $(SIM)/rtl/tb_*.sv)))

.PHONY: run
run:
	$(MAKE) -C $(SIM) all
	@fail=0; \
	for t in $(TESTS); do \
	    if $(SIM)/build/$$t/$$t > $$t.log 2>&1; then echo "PASS  $$t"; \
	    else echo "FAIL  $$t (see $$t.log)"; fail=1; fi; \
	done; \
	exit $$fail

.PHONY: clean
clean:
	rm -f *.log *.fst
