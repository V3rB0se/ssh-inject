package main

import (
	"bufio"
	"fmt"
	"os"
	"strings"
)

func main() {
	reader := bufio.NewReader(os.Stdin)
	fmt.Print("Server IP: ")
	host, _ := reader.ReadString('\n')
	host = strings.TrimSpace(host)
	fmt.Printf("Target: %s\n", host)
}
