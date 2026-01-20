# Makefile for ssh-inject
# just run `make` to build, `make install` to put it in /usr/local/bin

BINARY_NAME=ssh-inject
VERSION=1.0.0
BUILD_DIR=build

# strip debug info to make binary smaller
LDFLAGS=-ldflags "-s -w -X main.Version=$(VERSION)"

.PHONY: all build clean install uninstall build-all

all: build

build:
	@echo "Building..."
	go build $(LDFLAGS) -o $(BINARY_NAME) .
	@echo "Done -> ./$(BINARY_NAME)"

# cross compile for everything
build-all: clean
	@echo "Building for all platforms..."
	@mkdir -p $(BUILD_DIR)

	@echo "  linux/amd64"
	GOOS=linux GOARCH=amd64 go build $(LDFLAGS) -o $(BUILD_DIR)/$(BINARY_NAME)-linux-amd64 .

	@echo "  linux/arm64"
	GOOS=linux GOARCH=arm64 go build $(LDFLAGS) -o $(BUILD_DIR)/$(BINARY_NAME)-linux-arm64 .

	@echo "  darwin/amd64"
	GOOS=darwin GOARCH=amd64 go build $(LDFLAGS) -o $(BUILD_DIR)/$(BINARY_NAME)-darwin-amd64 .

	@echo "  darwin/arm64 (m1/m2)"
	GOOS=darwin GOARCH=arm64 go build $(LDFLAGS) -o $(BUILD_DIR)/$(BINARY_NAME)-darwin-arm64 .

	@echo "  windows/amd64"
	GOOS=windows GOARCH=amd64 go build $(LDFLAGS) -o $(BUILD_DIR)/$(BINARY_NAME)-windows-amd64.exe .

	@echo "  windows/arm64"
	GOOS=windows GOARCH=arm64 go build $(LDFLAGS) -o $(BUILD_DIR)/$(BINARY_NAME)-windows-arm64.exe .

	@echo ""
	@echo "all done, check ./$(BUILD_DIR)/"
	@ls -la $(BUILD_DIR)/

install: build
	@echo "Installing to /usr/local/bin..."
	@sudo cp $(BINARY_NAME) /usr/local/bin/$(BINARY_NAME)
	@sudo chmod +x /usr/local/bin/$(BINARY_NAME)
	@echo "done, run: $(BINARY_NAME)"

uninstall:
	@echo "Removing..."
	@sudo rm -f /usr/local/bin/$(BINARY_NAME)
	@echo "gone"

clean:
	@rm -f $(BINARY_NAME)
	@rm -f $(BINARY_NAME).exe
	@rm -rf $(BUILD_DIR)
	@echo "cleaned"

run:
	go run .

deps:
	go mod download
	go mod tidy
