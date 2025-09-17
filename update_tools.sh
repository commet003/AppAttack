install_go() {
    if command -v go &> /dev/null; then
        version=$(go version | awk '{print $3}')
    else
        version=""
    fi
    release=$(wget -qO- "https://golang.org/VERSION?m=text")
    if [[ $version == "$release" ]]; then
        echo "Go is already up-to-date."
        return
    fi
    git clone https://github.com/udhos/update-golang &> /dev/null
    cd update-golang  || exit 1
    {
        sudo ./update-golang.sh &> /dev/null
    } || {
        echo "Failed to update Go."
        return
    }
    echo "export PATH=\$PATH:${HOME}/apps/go/bin" >> ~/.bashrc
    source ~/.bashrc
    source /etc/profile.d/golang_path.sh  # Update current shell's PATH

    version=$(go version | awk '{print $3}' 2>/dev/null) || true
    if [ -n "$version