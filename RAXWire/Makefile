AS = as
LD = ld

BUILD = build
BIN_DIR = binaries

LISTENER_BIN = $(BIN_DIR)/listener
LISTENER_OBJ = $(BUILD)/listener.o
LISTENER_SRCS = listener/listen.s listener/shell/shell.s

THE_BIN = $(BIN_DIR)/sender
THE_OBJ = $(BUILD)/sender.o
THE_SRC = sender/sender.s

.PHONY: all clean listener

all: $(LISTENER_BIN) $(THE_BIN)

listener: $(LISTENER_BIN)

$(LISTENER_BIN): $(LISTENER_SRCS) | $(BUILD) $(BIN_DIR)
	$(AS) $(LISTENER_SRCS) -o $(LISTENER_OBJ)
	$(LD) -e main $(LISTENER_OBJ) -o $(LISTENER_BIN)
	chmod +x $(LISTENER_BIN)

$(THE_BIN): $(THE_SRC) | $(BUILD) $(BIN_DIR)
	$(AS) $(THE_SRC) -o $(THE_OBJ)
	$(LD) -e sender $(THE_OBJ) -o $(THE_BIN)
	chmod +x $(THE_BIN)

$(BUILD):
	mkdir -p $(BUILD)

$(BIN_DIR):
	mkdir -p $(BIN_DIR)

clean:
	rm -rf $(BUILD) $(BIN_DIR)
