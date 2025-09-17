if [[ -L "$0" ]]; then
    SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"
else
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fi

source "$SCRIPT_DIR/colours.sh"
source "$SCRIPT_DIR/menus.sh"
source "$SCRIPT_DIR/install_tools.sh"
source "$SCRIPT_DIR/update_tools.sh"
source "$SCRIPT_DIR/run_tools.sh"
source "$SCRIPT_DIR/utilities.sh"
source "$SCRIPT_DIR/step_by_step.sh"
source "$SCRIPT_DIR/automate.sh"

main() {
    echo "" > "$LOG_FILE"
    
    check_and_install_dependencies
    
    read -p "Do you want to output results to a file? (y/n): " output_to_file
    if [[ "$output_to_file" == "y" ]]; then
        read -p "Enter the output directory path: " OUTPUT_DIR
        if [[ ! -d "$OUTPUT_DIR" ]]; then
            mkdir -p "$OUTPUT_DIR"
        fi
    else
        OUTPUT_DIR=""
    fi
    
    while true; do
        display_main_menu
        read -p "Choose an option: " main_choice
        case $main_choice in
            1) handle_penetration_testing_tools "$OUTPUT_DIR" ;;
            2) handle_secure_code_review_tools "$OUTPUT_DIR" ;;
            3) handle_iot_security_tools "$OUTPUT_DIR" ;;
            4) handle_step_by_step_guide ;;
            5) handle_automated_processes_menu ;;
            6) test_menu ;;  # Added test menu option
            7) echo -e "${YELLOW}Exiting...${NC}"
                log_message "Script ended"
                exit 0 ;;
            *) echo -e "${RED}Invalid choice, please try again.${NC}"
                log_message "Invalid user input" ;;
        esac
    done
}

check_and_install_dependencies() {
    echo -e "${CYAN}Checking and installing dependencies...${NC}"
    
    if ! command -v npm &> /dev/null; then
        install_npm
    fi
    
    if ! command -v go &> /dev/null; then
        install_go
    fi

    install_osv_scanner
    install_snyk_cli
    install_brakeman
    install_bandit
    install_nmap
    install_ncrack
    install_nikto
    install_legion
    install_owasp_zap
    install_generate_ai_insights_dependencies
    install_john
    install_sqlmap
    install_metasploit
    install_sonarqube
    install_wapiti
    install_tshark
    install_binwalk
    install_hashcat
    install_aircrack
    install_miranda
    install_umap
    install_bettercap
    install_scapy
    install_wifiphisher
    install_reaver
    install_hydra
    install_dirb
    install_wpscan
    
    check_updates
}
main