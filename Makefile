SPCOMP ?= spcomp
INCLUDE_DIR ?= /path/to/sourcemod/addons/sourcemod/scripting/include
SOURCE := scripting/tfbots_renowned.sp
OUTPUT := build/tfbots_renowned.smx

.PHONY: all clean

all: $(OUTPUT)

$(OUTPUT): $(SOURCE)
	@mkdir -p build
	$(SPCOMP) -i$(INCLUDE_DIR) -o$@ $<

clean:
	rm -rf build
