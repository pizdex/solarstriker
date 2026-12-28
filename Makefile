ASM  := rgbasm
LINK := rgblink
GFX  := rgbgfx
FIX  := rgbfix
MD5  := md5sum -c
MKDIR := mkdir

ASMFLAGS :=

SCANINC := tools/scan_includes

BUILD_DIR := build

SOURCES := \
	home.asm \
	main.asm \
	wram.asm

OBJS := $(patsubst %.asm,$(BUILD_DIR)/%.o,$(SOURCES))

ROM := $(BUILD_DIR)/solarstriker.gb
MAP := $(BUILD_DIR)/solarstriker.map
SYM := $(BUILD_DIR)/solarstriker.sym

ROM_TITLE := SOLARSTRIKER

.PHONY: all tools clean compare
.SECONDEXPANSION:
.PRECIOUS:
.SECONDARY:

all: $(ROM)

tools:
	@$(MAKE) -C tools/

compare: $(ROM)
	$(MD5) rom.md5

clean:
	$(RM) -r $(BUILD_DIR)
	$(MAKE) clean -C tools/

$(BUILD_DIR):
	$(MKDIR) -p $@

# The dep rules have to be explicit or else missing files won't be reported.
# As a side effect, they're evaluated immediately instead of when the rule is invoked.
# It doesn't look like $(shell) can be deferred so there might not be a better way.
define DEP
$1: $2 $$(shell tools/scan_includes $2) | $(BUILD_DIR)
	$$(ASM) $$(ASMFLAGS) -o $$@ $$<
endef

# Build tools when building the rom.
# This has to happen before the rules are processed, since that's when scan_includes is run.
ifeq (,$(filter clean tools,$(MAKECMDGOALS)))

$(info $(shell $(MAKE) -C tools))
$(foreach obj, $(OBJS), $(eval $(call DEP,$(obj),$(patsubst $(BUILD_DIR)/%.o,%.asm,$(obj)))))

endif

$(ROM): $(OBJS)
	$(LINK) -n $(SYM) -m $(MAP) -d -p 0xFF -o $@ $(OBJS)
	$(FIX) -v -t $(ROM_TITLE) -l 0x01 -m 0x01 -p 0 $@
