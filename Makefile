.PHONY: build bootstrap run clean install-path

EVON_DIR    := $(HOME)/.evon
BIN_DIR     := $(EVON_DIR)/bin
STD_LIB     := $(EVON_DIR)/lib/std
BINARY_NAME := evon
ENTRY_FILE  := main.evon

build:
	@echo "[BUILD] Compiling self-hosted compiler ($(BINARY_NAME))..."
	$(BINARY_NAME) build $(ENTRY_FILE) -o ./$(BINARY_NAME)
	@mkdir -p $(BIN_DIR) $(STD_LIB)
	@if [ -d "std" ]; then cp -r std/* $(STD_LIB)/; fi
	@install -m 755 ./$(BINARY_NAME) $(BIN_DIR)/$(BINARY_NAME)
	@echo "[OK] Installed $(BIN_DIR)/$(BINARY_NAME)"

bootstrap:
	@echo "[BOOTSTRAP] Stage 1 -> Stage 2..."
	$(BINARY_NAME) build $(ENTRY_FILE) -o ./$(BINARY_NAME)_stage2
	@echo "[BOOTSTRAP] Stage 2 -> Stage 3..."
	./$(BINARY_NAME)_stage2 build $(ENTRY_FILE) -o ./$(BINARY_NAME)_stage3
	@echo "[VERIFY] Checking LLVM IR determinism..."
	@diff -q ./$(BINARY_NAME)_stage2.ll ./$(BINARY_NAME)_stage3.ll
	@echo "[OK] Self-hosting fixed point verified."

run: build
	./$(BINARY_NAME)

clean:
	@echo "[CLEAN] Removing build artifacts..."
	@rm -f $(BINARY_NAME) $(BINARY_NAME).ll
	@rm -f $(BINARY_NAME)_stage2 $(BINARY_NAME)_stage2.ll
	@rm -f $(BINARY_NAME)_stage3 $(BINARY_NAME)_stage3.ll
	@rm -f .evon_run.ll .evon_run_bin programa_self salida_self.ll
	@rm -rf .evon/build/

install-path:
	@echo "Add ~/.evon/bin to your PATH:"
	@echo 'export PATH="$$HOME/.evon/bin:$$PATH"'