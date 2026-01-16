package main

import (
	"bufio"
	"fmt"
	"net"
	"os"
	"path/filepath"
	"strings"
	"time"

	"golang.org/x/crypto/ssh"
	"golang.org/x/term"
)

func main() {
	reader := bufio.NewReader(os.Stdin)

	fmt.Print("Server: ")
	host, _ := reader.ReadString('\n')
	host = strings.TrimSpace(host)

	fmt.Print("User: ")
	user, _ := reader.ReadString('\n')
	user = strings.TrimSpace(user)

	fmt.Print("Password: ")
	pass, _ := term.ReadPassword(int(os.Stdin.Fd()))
	fmt.Println()

	home, _ := os.UserHomeDir()
	pubKey, _ := os.ReadFile(filepath.Join(home, ".ssh", "id_rsa.pub"))

	config := &ssh.ClientConfig{
		User: user,
		Auth: []ssh.AuthMethod{ssh.Password(string(pass))},
		HostKeyCallback: ssh.InsecureIgnoreHostKey(),
		Timeout: 30 * time.Second,
	}

	client, err := ssh.Dial("tcp", net.JoinHostPort(host, "22"), config)
	if err != nil {
		fmt.Println("Connection failed:", err)
		return
	}
	defer client.Close()

	session, _ := client.NewSession()
	defer session.Close()

	cmd := fmt.Sprintf("mkdir -p ~/.ssh && echo '%s' >> ~/.ssh/authorized_keys", strings.TrimSpace(string(pubKey)))
	session.Run(cmd)
	fmt.Println("Key injected!")
}
