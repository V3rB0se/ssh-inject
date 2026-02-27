#!/bin/bash
# build script for ssh-inject
# use this if you dont have make installed or prefer bash

set -e

BINARY_NAME="ssh-inject"
VERSION="1.0.0"
BUILD_DIR="build"
LDFLAGS="-s -w -X main.Version=$VERSION"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

show_banner() {
    echo -e "${GREEN}"
    echo "  ╔═══════════════════════════════════════════╗"
    echo "  ║       SSH-Inject Build Script             ║"
    echo "  ╚═══════════════════════════════════════════╝"
    echo -e "${NC}"
}

build() {
    echo -e "${YELLOW}building...${NC}"
    go build -ldflags "$LDFLAGS" -o "$BINARY_NAME" .
    chmod +x "$BINARY_NAME"
    echo -e "${GREEN}done -> ./$BINARY_NAME${NC}"
}

build_all() {
    echo -e "${YELLOW}building for all platforms...${NC}"
    mkdir -p "$BUILD_DIR"

    # all the platforms i want to support
    platforms=(
        "linux/amd64"
        "linux/arm64"
        "linux/arm"
        "darwin/amd64"
        "darwin/arm64"
        "windows/amd64"
        "windows/arm64"
    )

    for platform in "${platforms[@]}"; do
        GOOS="${platform%/*}"
        GOARCH="${platform#*/}"
        output="$BUILD_DIR/$BINARY_NAME-$GOOS-$GOARCH"

        if [ "$GOOS" = "windows" ]; then
            output="$output.exe"
        fi

        echo -e "${YELLOW}  $GOOS/$GOARCH${NC}"
        if [ "$GOARCH" = "arm" ]; then
            GOOS=$GOOS GOARCH=$GOARCH GOARM=7 go build -ldflags "$LDFLAGS" -o "$output" .
        else
            GOOS=$GOOS GOARCH=$GOARCH go build -ldflags "$LDFLAGS" -o "$output" .
        fi
    done

    echo ""
    echo -e "${GREEN}all done, check ./$BUILD_DIR/${NC}"
    ls -la "$BUILD_DIR"
}

do_install() {
    build
    echo -e "${YELLOW}installing to /usr/local/bin...${NC}"
    sudo cp "$BINARY_NAME" "/usr/local/bin/$BINARY_NAME"
    sudo chmod +x "/usr/local/bin/$BINARY_NAME"
    echo -e "${GREEN}done, run: $BINARY_NAME${NC}"
}

do_uninstall() {
    echo -e "${YELLOW}removing...${NC}"
    sudo rm -f "/usr/local/bin/$BINARY_NAME"
    echo -e "${GREEN}gone${NC}"
}

clean() {
    rm -f "$BINARY_NAME"
    rm -f "$BINARY_NAME.exe"
    rm -rf "$BUILD_DIR"
    echo -e "${GREEN}cleaned${NC}"
}

deps() {
    echo -e "${YELLOW}getting deps...${NC}"
    go mod download
    go mod tidy
    echo -e "${GREEN}done${NC}"
}

show_banner

case "${1:-build}" in
    build)
        build
        ;;
    all)
        build_all
        ;;
    install)
        do_install
        ;;
    uninstall)
        do_uninstall
        ;;
    clean)
        clean
        ;;
    deps)
        deps
        ;;
    *)
        echo "usage: $0 {build|all|install|uninstall|clean|deps}"
        echo ""
        echo "  build      - build for current os (default)"
        echo "  all        - build for linux, mac, windows"
        echo "  install    - build and copy to /usr/local/bin"
        echo "  uninstall  - remove from /usr/local/bin"
        echo "  clean      - delete build files"
        echo "  deps       - download go deps"
        exit 1
        ;;
esac
