# make PS5_PAYLOAD_SDK=/path/to/ps5-payload-sdk
ifndef PS5_PAYLOAD_SDK
    $(error PS5_PAYLOAD_SDK is undefined)
endif
include $(PS5_PAYLOAD_SDK)/toolchain/prospero.mk

SIZES := 512 2048 4096 6144 8192
ELFS  := $(SIZES:%=setvram-%.elf)

all: $(ELFS)

setvram-%.elf: setvram.c
	$(CC) -Wall -Wextra -Werror -O2 -DVRAM_MB=$* -o $@ $<
	$(STRIP) $@

clean:
	rm -f $(ELFS)
