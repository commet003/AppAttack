 source utilities.sh
LOG_FILE="$HOME/automated_scan.log"

>$LOG_FILE

run_nmap() {
    OUTPUT_DIR=$1
    isIoTUsage=$2
    output_file="${OUTPUT_DIR}/nmap_output.txt"
    
    echo -e "${NC}"
    read -p "Enter IP address or network range to scan (e.g., 192.168.1.0/24): " target

    if [[ "$output_to_file" == "y" ]]; then
        if [[ "$isIoTUsage" == "true" ]]; then
            nmap_output=$(nmap --top-ports 100 -v "$target" | tee "$output_file")
        else
            nmap_output=$(nmap -v "$target" | tee "$output_file")
        fi
    else
        if [[ "$isIoTUsage" == "true" ]]; then
            nmap_output=$(nmap --top-ports 100 -v "$target")
        else
            nmap_output=$(nmap -v "$target")
        fi
        echo "$nmap_output"
    fi

    generate_ai_insights "$nmap_output" "$output_to_file" "$output_file" "nmap"
    echo -e "${GREEN}Nmap scan completed.${NC}"
}

run_bandit() {
    OUTPUT_DIR=$1
    output_file="${OUTPUT_DIR}/bandit_output.txt"
    read -p "Enter the directory to scan: " directory

    if [[ "$output_to_file" == "y" ]]; then
        bandit_output=$(bandit -r "$directory" -f txt)
        echo "$bandit_output" > "$output_file"
    else
        bandit_output=$(bandit -r "$directory" -f txt)
        echo -e "${NC}"
        echo "$bandit_output"
    fi
    generate_ai_insights "generate_ai_insights "$bandit_output"" "$output_to_file" "$output_file"
    echo -e "${GREEN} Bandit operation completed.${NC}"
}

run_sonarqube() {
    OUTPUT_DIR=$1
    output_file="${OUTPUT_DIR}/sonarqube_output"

    if ! command -v docker &> /dev/null; then
        echo -e "${RED}Error: Docker is not installed. Please install Docker to run SonarQube.${NC}"
        return 1
    fi

    if sudo docker ps -a --format '{{.Names}}' | grep -w "sonarqube" > /dev/null; then
        echo -e "${YELLOW}Removing existing 'sonarqube' container...${NC}"
        sudo docker rm -f sonarqube
    fi

    echo -e "${CYAN}Running SonarQube container...${NC}"
    sudo docker run -d --name sonarqube -p 9001:9000 sonarqube

    echo -e "${GREEN}SonarQube is running at http://localhost:9001${NC}"
    echo "Default credentials:"
    echo "login: admin"
    echo "password: admin"

    read -p "Enter the SonarQube project key used during scan: " project_key

    echo -e "${CYAN}Querying SonarQube API for issues in project: $project_key${NC}"
    
    sonarqube_output=$(curl -s "http://localhost:9001/api/issues/search?componentKeys=$project_key&types=VULNERABILITY,BUG,CODE_SMELL")

    if [[ "$output_to_file" == "y" ]]; then
        echo "$sonarqube_output" > "${output_file}_api.json"
    fi

    generate_ai_insights "$sonarqube_output" "$output_to_file" "${output_file}.txt" "sonarqube"
    echo -e "${GREEN}SonarQube operation completed with real issue data.${NC}"
}

run_nikto() {
    OUTPUT_DIR=$1
    output_file="${OUTPUT_DIR}/nikto_output.txt"
    echo "Running Nikto..." >> $LOG_FILE
    read -p "Enter URL and port to scan (Example: http://localhost:4200): " url
    if [[ "$output_to_file" == "y" ]]; then
        read -p "Enter the output format (txt, html, xml): " format
        nikto_ai_output=$(nikto -h "$url" -o "$output_file" -Format "$format")
    echo "$nikto_output" > "$output_file"
    else
        nikto_ai_output=$(nikto -h "$url")
        nikto -h "$url"
    fi
    generate_ai_insights "generate_ai_insights "$nikto_output"" "$output_to_file" "$output_file"
    echo -e "${GREEN} Nikto Operation completed.${NC}"
}

run_nikto_automated() {
    OUTPUT_DIR=$1
    URL=$2

    output_file="${OUTPUT_DIR}/nikto_output.txt"

    nikto_ai_output=$(nikto -h "$URL" -o "$output_file" -Format "$format")
    generate_ai_insights "$nikto_ai_output" "$output_to_file" "$output_file"
    echo "Nikto scan completed." 
}

run_legion() {
    OUTPUT_DIR=$1
    output_file="${OUTPUT_DIR}/legion_output.txt"

    if [[ "$output_to_file" == "y" ]]; then
        sudo legion | tee "$output_file" > "$output_file_log.txt"
        legion_output=$(cat "$output_file_log.txt")
    else
        legion_output=$(sudo legion 2>&1)
        echo "$legion_output"
    fi

    generate_ai_insights "generate_ai_insights "$legion_output"" "$output_to_file" "$output_file" "$output_to_file" "$output_file"
    echo -e "${GREEN} Legion operation completed.${NC}"
}

run_owasp_zap() {
    OUTPUT_DIR=$1
    output_file="${OUTPUT_DIR}/zap_output.txt"
    echo "running OWASP ZAP..." >> $LOG_FILE
    read -p "Enter URL and port to scan (Example: http://localhost:4200): " url

    if [[ "$output_to_file" == "y" ]]; then
        zap -quickurl $url | tee "$output_file" > "$output_file_log.txt"
        zap_ai_output=$(cat "$output_file_log.txt")
    else
        zap_ai_output=$(zap -quickurl $url 2>&1)
        echo "$zap_ai_output"
    fi
   auto_zap() {
    echo "Running OWASP ZAP..." >> $LOG_FILE
    zap_output_file="$HOME/zap_scan_output.txt"
    zap_ai_output=$(zap -quickurl "http://$ip:$port" -cmd)
    echo "$zap_ai_output" > "$zap_output_file"
    echo "OWASP ZAP output saved to $zap_output_file" >> $LOG_FILE
    echo "OWASP ZAP scan completed." >> $LOG_FILE
}
    generate_ai_insights "generate_ai_insights "$zap_output"" "$output_to_file" "$output_file" "$output_to_file" "$output_file"
    echo -e "${GREEN} OWASP ZAP Operation completed.${NC}"
}

run_owasp_zap_headless() {
    OUTPUT_DIR=$1
    URL=$2
    PORT=$3
    output_file="${OUTPUT_DIR}/zap_output.txt"

    zap.sh -daemon -host $URL -port $PORT -config api.disablekey=true &
    ZAP_PID=$!
    sleep 15

    log "Triggering active scan via ZAP API..."
    curl -s "$URL:$PORT/JSON/ascan/action/scan/?url=$TARGET_URL" > /dev/null

    log "Waiting for ZAP scan to finish..."
    while true; do
        STATUS=$(curl -s "$URL:$PORT/JSON/ascan/view/status/" | grep -oE '"status":"[0-9]+"' | cut -d':' -f2 | tr -d '"')
        [ "$STATUS" == "100" ] && break
        sleep 5
    done

    log "ZAP scan completed. Exporting results..."
    curl -s "$URL:$PORT/OTHER/core/other/xmlreport/" -o "$ZAP_OUTPUT"

    generate_ai_insights "$zap_ai_output" "$output_to_file" "$output_file"

    kill "$ZAP_PID"
}

run_john() {
    OUTPUT_DIR=$1
    output_file="${OUTPUT_DIR}/john_output.txt"

    read -p "Enter the path to the password file to crack: " password_file

    if [[ "$