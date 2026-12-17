BIN_NAME       := niri-screenshot-daemon
TARGET_RELEASE := target/release/$(BIN_NAME)

CARGO       ?= cargo
INSTALL     ?= install
EXTRA_USERS ?=

.PHONY: all build check test clippy fmt fmt-check install clean

all: build

## Compilation
build:
	$(CARGO) build --release

check:
	$(CARGO) check --workspace

## Strict testing & clippy pedantic
test:
	$(CARGO) test --workspace
	$(CARGO) clippy --workspace --all-targets --all-features -- -D warnings -D clippy::all -D clippy::pedantic

clippy:
	$(CARGO) clippy --workspace --all-targets --all-features -- -D warnings -D clippy::all -D clippy::pedantic

fmt:
	$(CARGO) fmt

fmt-check:
	$(CARGO) fmt --check

## Installation: copies binary to current user's $HOME/bin, and optionally to EXTRA_USERS
install: build
	@echo "==> Installing for current user ($(USER)) to $(HOME)/bin..."
	$(INSTALL) -Dm755 $(TARGET_RELEASE) $(HOME)/bin/$(BIN_NAME)
	@if [ -n "$(EXTRA_USERS)" ]; then \
		echo "==> Staging binary to /tmp for multi-user distribution..."; \
		TMP_BIN=$$(mktemp /tmp/$(BIN_NAME).XXXXXX) && \
		$(INSTALL) -m755 $(TARGET_RELEASE) "$$TMP_BIN" && \
		for u in $(EXTRA_USERS); do \
			echo "==> Installing for user $$u to /home/$$u/bin..." && \
			sudo -u "$$u" $(INSTALL) -Dm755 "$$TMP_BIN" "/home/$$u/bin/$(BIN_NAME)" && \
			sudo -u "$$u" ls -l "/home/$$u/bin/$(BIN_NAME)"; \
		done; \
		rm -f "$$TMP_BIN"; \
	fi
	@echo "==> Verifying installation:"
	@ls -l $(HOME)/bin/$(BIN_NAME)
	@echo "==> Installation complete."

clean:
	$(CARGO) clean

