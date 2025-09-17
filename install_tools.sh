install_hydra() {
    if ! command -v hydra &> /dev/null; then
        echo -e "${CYAN}Installing Hydra...${NC}"
        sudo apt update && sudo apt install -y hydra
        if [ $? -eq 0 ]; then
            echo -e "${GREEN}Hydra installed successfully!${NC}"
        else
            echo -e "${RED}Failed to install Hydra.${NC}"
            exit 1
        fi
    else
        echo -e "${GREEN}Hydra is already installed.${NC}"
    fi
}

install_dirb() {
    if ! command -v dirb &> /dev/null; then
        echo -e "${CYAN}Installing Dirb...${NC}"
        sudo apt update && sudo apt install -y dirb
        if [ $? -eq 0 ]; then
            echo -e "${GREEN}Dirb installed successfully!${NC}"
        else
            echo -e "${RED}Failed to install Dirb.${NC}"
            exit 1
        fi
    else
        echo -e "${GREEN}Dirb is already installed.${NC}"
    fi
}

install_wpscan() {
    if ! command -v wpscan &> /dev/null; then
        echo -e "${CYAN}Installing WPScan...${NC}"
        sudo apt update && sudo apt install -y wpscan
        if [ $? -eq 0 ]; then
            echo -e "${GREEN}WPScan installed successfully!${NC}"
        else
            echo -e "${RED}Failed to install WPScan.${NC}"
            exit 1
        fi
    else
        echo -e "${GREEN}WPScan is already installed.${NC}"
    fi
}