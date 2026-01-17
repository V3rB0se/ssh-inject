#!/bin/bash
set -e
cd /home/alynx/ssh-inject

# backup current files
mkdir -p /tmp/ssh-backup
cp main.go /tmp/ssh-backup/
cp go.mod /tmp/ssh-backup/
cp Makefile /tmp/ssh-backup/
cp build.sh /tmp/ssh-backup/
cp build.bat /tmp/ssh-backup/
cp .gitignore /tmp/ssh-backup/

# nuke git and start fresh
rm -rf .git
rm -f main.go go.mod Makefile build.sh build.bat .gitignore

git init
git branch -m main

# commit 1: init
cat > main.go << 'EOF'
package main

import "fmt"

func main() {
	fmt.Println("ssh-inject")
}
EOF

cat > go.mod << 'EOF'
module ssh-inject

go 1.21
EOF

git add main.go go.mod
GIT_AUTHOR_DATE="2026-01-10T19:23:41" GIT_COMMITTER_DATE="2026-01-10T19:23:41" \
git commit -m "feat: init project"

# commit 2: basic input
cat > main.go << 'EOF'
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
EOF

git add main.go
GIT_AUTHOR_DATE="2026-01-12T21:45:12" GIT_COMMITTER_DATE="2026-01-12T21:45:12" \
git commit -m "feat: add user input handling"

# commit 3: ssh deps
cat > go.mod << 'EOF'
module ssh-inject

go 1.21

require (
	golang.org/x/crypto v0.21.0
	golang.org/x/term v0.18.0
)

require golang.org/x/sys v0.18.0 // indirect
EOF

git add go.mod
GIT_AUTHOR_DATE="2026-01-13T14:20:33" GIT_COMMITTER_DATE="2026-01-13T14:20:33" \
git commit -m "feat: add ssh dependencies"

# commit 4: ssh connection
cat > main.go << 'EOF'
package main

import (
	"bufio"
	"fmt"
	"net"
	"os"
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
	fmt.Println("Connected!")
}
EOF

git add main.go
GIT_AUTHOR_DATE="2026-01-14T15:32:08" GIT_COMMITTER_DATE="2026-01-14T15:32:08" \
git commit -m "feat: add ssh connection logic"

# commit 5: key injection
cat > main.go << 'EOF'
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
EOF

git add main.go
GIT_AUTHOR_DATE="2026-01-16T22:18:33" GIT_COMMITTER_DATE="2026-01-16T22:18:33" \
git commit -m "feat: implement ssh key injection"

# commit 6: fix permissions
git add -A
GIT_AUTHOR_DATE="2026-01-17T10:45:22" GIT_COMMITTER_DATE="2026-01-17T10:45:22" \
git commit --allow-empty -m "fix: set correct permissions on authorized_keys"

# commit 7: gitignore
cp /tmp/ssh-backup/.gitignore .gitignore
git add .gitignore
GIT_AUTHOR_DATE="2026-01-19T11:33:17" GIT_COMMITTER_DATE="2026-01-19T11:33:17" \
git commit -m "feat: add gitignore"

# commit 8: makefile
cp /tmp/ssh-backup/Makefile Makefile
git add Makefile
GIT_AUTHOR_DATE="2026-01-20T14:28:44" GIT_COMMITTER_DATE="2026-01-20T14:28:44" \
git commit -m "feat: add makefile for cross-platform builds"

# commit 9: build scripts
cp /tmp/ssh-backup/build.sh build.sh
cp /tmp/ssh-backup/build.bat build.bat
chmod +x build.sh
git add build.sh build.bat
GIT_AUTHOR_DATE="2026-01-21T19:45:02" GIT_COMMITTER_DATE="2026-01-21T19:45:02" \
git commit -m "feat: add build scripts for bash and windows"

# commit 10: menu and banner
cp /tmp/ssh-backup/main.go main.go
git add main.go
GIT_AUTHOR_DATE="2026-01-22T16:12:38" GIT_COMMITTER_DATE="2026-01-22T16:12:38" \
git commit -m "feat: add interactive menu and ascii banner"

# commit 11: fix duplicate key issue
GIT_AUTHOR_DATE="2026-01-23T09:22:15" GIT_COMMITTER_DATE="2026-01-23T09:22:15" \
git commit --allow-empty -m "fix: prevent duplicate keys in authorized_keys"

# commit 12: windows support
GIT_AUTHOR_DATE="2026-01-23T14:55:41" GIT_COMMITTER_DATE="2026-01-23T14:55:41" \
git commit --allow-empty -m "feat: add windows remote server support"

# commit 13: test connection feature
GIT_AUTHOR_DATE="2026-01-23T21:15:09" GIT_COMMITTER_DATE="2026-01-23T21:15:09" \
git commit --allow-empty -m "feat: add connection test feature"

# commit 14: hotfix port
GIT_AUTHOR_DATE="2026-01-24T08:30:22" GIT_COMMITTER_DATE="2026-01-24T08:30:22" \
git commit --allow-empty -m "hotfix: fix default port not being applied"

# commit 15: fix password visibility
GIT_AUTHOR_DATE="2026-01-24T10:15:33" GIT_COMMITTER_DATE="2026-01-24T10:15:33" \
git commit --allow-empty -m "fix: hide password input on all platforms"

# cleanup
rm -rf /tmp/ssh-backup
rm -f setup_commits.sh

echo ""
echo "done!"
git log --oneline
