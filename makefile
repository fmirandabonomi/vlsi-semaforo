.PREFIXES:
.PHONY: all clean
FLAGS = --std=08

CFILE = work-obj08.cf

all: out/semaforo_tb.ghw


src_verilog/%.v : build/$(CFILE)
	cd build && ghdl -m $(FLAGS) $(*F)
	cd build && ghdl --syn

RESULTS = $(strip $(wildcard build/* out/*))

ifneq ($(RESULTS),)
clean:
	rm $(RESULTS)
else
clean:
endif

out/%.ghw : build/$(CFILE) | out
	cd build && ghdl -m $(FLAGS) $(*F)
	cd build && ghdl -r $(FLAGS) $(*F) --wave=../$@ >$(*F).log

build/$(CFILE): src/*.vhd test/*.vhd | build
	cd build && ghdl -i $(FLAGS) ../src/*.vhd ../test/*.vhd 

build:
	mkdir -p build
out:
	mkdir -p out
