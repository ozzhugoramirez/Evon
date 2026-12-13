.PHONY: build install-std bootstrap run clean install-path

EVON_DIR    := $(HOME)/.evon
BIN_DIR     := $(EVON_DIR)/bin
STD_LIB     := $(EVON_DIR)/lib/std
STD_BACKUP  := $(EVON_DIR)/lib/.std_backup
STD_LOCK    := $(EVON_DIR)/lib/std.lock
BINARY_NAME := evon
ENTRY_FILE  := main.evon

build:
	@echo "[BUILD] Compiling self-hosted compiler ($(BINARY_NAME))..."
	$(BINARY_NAME) build $(ENTRY_FILE) -o ./$(BINARY_NAME)
	@mkdir -p $(BIN_DIR)
	@install -m 755 ./$(BINARY_NAME) $(BIN_DIR)/$(BINARY_NAME)
	@$(MAKE) install-std
	@echo "[OK] Installed $(BIN_DIR)/$(BINARY_NAME)"

install-std:
	@echo "[STD] Installing and locking official standard library..."
	@chmod -R u+w $(STD_LIB) $(STD_BACKUP) $(STD_LOCK) 2>/dev/null || true
	@rm -rf $(STD_LIB) $(STD_BACKUP)
	@mkdir -p $(STD_LIB) $(STD_BACKUP)
	@if [ -d "std" ]; then cp -r std/* $(STD_LIB)/ && cp -r std/* $(STD_BACKUP)/; fi
	@$(BIN_DIR)/$(BINARY_NAME) std lock
	@chmod -R a-w $(STD_LIB) $(STD_BACKUP) $(STD_LOCK)
	@echo "[OK] Standard library locked (read-only) at $(STD_LIB)"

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