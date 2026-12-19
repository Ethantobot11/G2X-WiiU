# -----------------------------------------------------------------------------
# G2X-WiiU - builds a Haxe project into a Wii U .rpx and .wuhb
#
#   make            -> .rpx + .wuhb
#   make rpx        -> .rpx only
#   make wuhb       -> .wuhb (with romfs content when the folder exists)
#   make clean
#
# The .rpx is produced by hxcpp (see build.hxml), the .wuhb is packed here
# with wuhbtool so romfs content can be included.
# -----------------------------------------------------------------------------

HAXE        ?= haxe
HXML        ?= build.hxml
BUILD       ?= build
TARGET      ?= Main

APP_NAME    ?= G2X App
APP_SHORT   ?= G2X
APP_AUTHOR  ?= Ethantobot
ROMFS       ?= romfs
ICON        ?= icon.png
TV_SPLASH   ?= tv.png
DRC_SPLASH  ?= drc.png

RPX         := $(BUILD)/$(TARGET).rpx
WUHB        := $(BUILD)/$(TARGET).wuhb

WUHB_FLAGS  := --name "$(APP_NAME)" --short-name "$(APP_SHORT)" --author "$(APP_AUTHOR)"
ifneq (,$(wildcard $(ICON)))
WUHB_FLAGS  += --icon=$(ICON)
endif
ifneq (,$(wildcard $(TV_SPLASH)))
WUHB_FLAGS  += --tv-image=$(TV_SPLASH)
endif
ifneq (,$(wildcard $(DRC_SPLASH)))
WUHB_FLAGS  += --drc-image=$(DRC_SPLASH)
endif
ifneq (,$(wildcard $(ROMFS)))
WUHB_FLAGS  += --content=$(ROMFS)
endif

.PHONY: all rpx wuhb clean

all: rpx wuhb

rpx:
	$(HAXE) $(HXML)

wuhb: rpx
	wuhbtool $(RPX) $(WUHB) $(WUHB_FLAGS)
	@echo built ... $(WUHB)

clean:
	rm -rf $(BUILD)
