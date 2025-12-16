#!/bin/bash

# --- STYLE VARIABLES ---
# \033[1m = Bold, \033[3m = Italic, \033[0m = Reset
# Colors: 36=Cyan, 33=Yellow, 32=Green, 37=White, 31=Red

RESET='\033[0m'
BOLD='\033[1m'
ITALIC='\033[3m'
UNDERLINE='\033[4m'
LINK_BLUE='\033[4;34m'      # Underlined Blue (For URLs)
HIGHLIGHT='\033[1;37m'      # Bold White (For emphasis)

# Pre-defined styles
TITLE_STYLE="\033[1;36m"    # Bold Cyan
HEADER_STYLE="\033[1;33m"   # Bold Yellow
SUBHEAD_STYLE="\033[1;37m"  # Bold White
TEXT_ITALIC="\033[3;37m"    # Italic White
ACCENT_GREEN="\033[0;32m"   # Green (for bullets/arrows)
WARN_RED="\033[1;31m"       # Bold Red



clear
echo -e "${TITLE_STYLE}==========================================================${RESET}"
echo -e "${TITLE_STYLE}      PLAGIARISM CHECKER ENGINE: INSTALLATION GUIDE       ${RESET}"
echo -e "${TITLE_STYLE}==========================================================${RESET}"
echo ""
echo -e "${HEADER_STYLE}## STEP 1: PREPARATION & SYSTEM CHECK${RESET}"
echo ""
echo -e "${ACCENT_GREEN}>>${RESET} ${ITALIC}This installation process will set up the necessary tools${RESET}"
echo -e "${ACCENT_GREEN}>>${RESET} ${ITALIC}for file conversion and core script execution.${RESET}"
echo ""
echo -e "${SUBHEAD_STYLE}1. System Requirements:${RESET}"
echo -e " ${ACCENT_GREEN}*${RESET} This script is designed for ${BOLD}Ubuntu/Debian-based Linux${RESET} systems."
echo -e " ${ACCENT_GREEN}*${RESET} A stable ${BOLD}internet connection${RESET} is required to download packages."
echo ""
echo -e "${SUBHEAD_STYLE}2. Permissions:${RESET}"
echo -e " ${ACCENT_GREEN}*${RESET} You will be prompted for your user password when '${BOLD}sudo${RESET}' is executed."
echo -e " ${ACCENT_GREEN}*${RESET} This grants temporary ${BOLD}administrator privileges${RESET} to install software."
echo ""
echo -e "${HEADER_STYLE}## STEP 2: WHAT WILL BE INSTALLED?${RESET}"
echo ""
echo -e " ${ACCENT_GREEN}*${RESET} ${BOLD}Document Converters:${RESET} Tools to read and process PDF and other file types."
echo -e " ${ACCENT_GREEN}*${RESET} ${BOLD}Script Fix:${RESET} A utility to ensure the core checking script runs correctly."
echo -e ""
echo -e "${TITLE_STYLE}----------------------------------------------------------${RESET}"
echo -e "Press ${ACCENT_GREEN}${BOLD}ENTER${RESET} to begin the installation, or ${WARN_RED}Ctrl+C${RESET} to cancel."
echo -e "${TITLE_STYLE}----------------------------------------------------------${RESET}"
read





#/////////////////////////start\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\
# --- 1. PROJECT INITIALIZATION, FOLDER AND FILE SETUP ---  \
#/////////////////////////start\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\



#>>>>>>>>>>>>>>>>>>>>>>>>>start<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<
# Create the application folder structure in the user's home directory ($HOME/USER/pdas/)
#>>>>>>>>>>>>>>>>>>>>>>>>>start<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<
	cd ~
	mkdir pdas
	cd pdas
	mkdir app_files	Reports 'Student info' 'Mail_Logs'
#<<<<<<<<<<<<<<<<<<<<<<<<<<end>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>



#>>>>>>>>>>>>>>>>>>>>>>>>>start<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<
# Create the application files(code files) to needed location <
#>>>>>>>>>>>>>>>>>>>>>>>>>start<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<



    #=========================start==============================
    # FILE:Create the script to install msmtp and configure the mail server
    #=========================start==============================
    cat > ~/pdas/app_files/install_mail_server.sh <<'OUTER'
        #!/usr/bin/env bash
        set -euo pipefail

        read -rp "Enter Sender email (From): " SENDER_EMAIL
        read -rsp "Enter Gmail App Password (will not visible on typing): " EMAIL_SERVER_PASS

        # Save to file (user home directory, 600 permissions)
        cat > ~/pdas/app_files/sendermail.txt <<EOF
        	SENDER_EMAIL="$SENDER_EMAIL"
        	EMAIL_SERVER_PASS="$EMAIL_SERVER_PASS"
EOF
        chmod 600 ~/pdas/app_files/sendermail.txt

        echo

        # Install dependencies
        sudo apt update
        sudo apt install -y msmtp msmtp-mta mailutils

        # Create user-level SMTP configuration (~/.msmtprc)
        cat > ~/.msmtprc <<EOF
        defaults
        auth           on
        tls            on
        tls_trust_file /etc/ssl/certs/ca-certificates.crt
        logfile        /home/$USER/.msmtp.log

        account        gmail
        host           smtp.gmail.com
        port           587
        from           $SENDER_EMAIL
        user           $SENDER_EMAIL
        password       $EMAIL_SERVER_PASS
        account default : gmail
EOF

        # Fix permissions
        chmod 600 ~/.msmtprc

        echo "✅ Mail server configured successfully."
        echo "To test, run:"
        echo "mail -s 'SMTP Test' -aFrom:$SENDER_EMAIL tomal23105101319@diu.edu.bd"
        read
OUTER
    #--------------------------end-------------------------------



    #=========================start==============================
    # FILE:Create the script responsible for formatting, sending, and logging emails
    #=========================start==============================
    cat > ~/pdas/app_files/mail_sender.sh <<'EOF'
        #!/bin/bash
        set -euo pipefail

        TAB=$'\t'       # Define Tab character for TSV logging

        # --- LOGGING SETUP ---
        LOG_BASE_DIR="$HOME/pdas/Mail_Logs"
        CURRENT_DATE=$(date +"%Y-%m-%d")
        LOG_FILE="$LOG_BASE_DIR/$CURRENT_DATE.txt"

        # Load sender credentials
        source ~/pdas/app_files/sendermail.txt

        TO="$TO_Mail"
        CC="$THE_CC"
        BCC="$THE_BCC"
        FROM="$SENDER_EMAIL"
        SUBJECT="$THE_SUBJECT"

        BODY=$(sed -e "s/\$RECEIVER/$RECEIVER/g" \
                   -e "s/\$STUDENT_ID/$STUDENT_ID/g" \
                   -e "s/\$MATCHES_LIST/$MATCHES_LIST/g" \
                   ~/pdas/app_files/mail_body.txt)

        # Create temp file
        MAIL_FILE=$(mktemp)

        # Write email to temp file
        {
          echo "From: $FROM"
          echo "To: $TO"
          [[ -n "$CC" ]] && echo "Cc: $CC"
          [[ -n "$BCC" ]] && echo "Bcc: $BCC"
          echo "Subject: $SUBJECT"
          echo "Content-Type: text/plain; charset=UTF-8"
          echo
          echo "$BODY"
        } > "$MAIL_FILE"

        # Send mail via msmtp
        msmtp --debug --from="$FROM" -t < "$MAIL_FILE"

        # Cleanup
        rm "$MAIL_FILE"


        #  LOGGING when one mail is sended
        #+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-

        #Create log directory if it doesn't exist
        mkdir -p "$LOG_BASE_DIR"

        #Check if the log file for today exists. If not, create it and add the header.
        if [[ ! -f "$LOG_FILE" ]]; then
        	 #Use ${TAB} to properly separate the $TAB variable from the following header text
            echo "Timestamp${TAB}Date${TAB}Time${TAB}StudentID${TAB}RecipientMail${TAB}MailSubject" > "$LOG_FILE"
        fi

        #Generate timestamp components
        CURRENT_DATETIME=$(date +"%Y-%m-%d %H:%M:%S")
        CURRENT_DATE_ONLY=$(date +"%Y-%m-%d")
        CURRENT_TIME_ONLY=$(date +"%H:%M:%S")

        #Append the log entry to the TSV file
        echo -e "$CURRENT_DATETIME$TAB$CURRENT_DATE_ONLY$TAB$CURRENT_TIME_ONLY$TAB$STUDENT_ID$TAB$TO_Mail$TAB$SUBJECT" >> "$LOG_FILE"

        echo ">> Mail log recorded to $LOG_FILE"
EOF
    #--------------------------end-------------------------------



    #=========================start==============================
    # FILE:Create the script that computes similarity and generates the report matrix
    #=========================start==============================
    cat > ~/pdas/app_files/plagarism_checker_engine.sh <<'EOF'
    	#!/bin/bash
    
        #Plagiarism Checker Engine Requires: pandoc, bash, pdftotext (for PDF files)
    
        # Set the locale to C to ensure predictable behavior for string manipulation
        export LC_ALL=C

        # Validate input
        if [ -z "$1" ]; then
            echo "Usage: $0 <folder_path> [semester] [section]"
            echo "  <folder_path>: Path to the folder containing documents (.doc, .docx, .pdf)."
            echo "  [semester] [section]: Optional labels for the output filename."
            exit 1
        fi

        # Expand folder path (handle ~)
        DIR="${1/#\~/$HOME}"

        # Semester and Section for output filename
        SEMESTER="${2:-semester}"
        SECTION="${3:-section}"

        # Define TMPDIR and output TSV (using .txt extension)
        TMPDIR="$HOME/pdas/tmp_plag"
        mkdir -p "$TMPDIR"
        mkdir -p "$HOME/pdas/Reports"

        # Output file path, using .txt for Tab Separated Values
        OUTPUT="$HOME/pdas/Reports/${SEMESTER}_${SECTION}.txt"

        # Define the Tab Separator character for cleaner echo commands
        TAB=$'\t'

        # Clean TMPDIR
        rm -rf "$TMPDIR"/*
        echo "Extracting files from $DIR ..."

        #+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-
        # Convert files to text
        # Requires 'pandoc' for doc/docx, 'pdftotext' for pdf
        shopt -s nullglob
        for file in "$DIR"/*; do
            fname=$(basename "$file")
            base="${fname%.*}"
            ext="${fname##*.}"
            ext=$(echo "$ext" | tr '[:upper:]' '[:lower:]')

            if [[ "$ext" == "doc" || "$ext" == "docx" ]]; then
                pandoc "$file" -t plain -o "$TMPDIR/$base.txt" 2>/dev/null
                if [ $? -eq 0 ]; then
                    echo "Extracted DOC/DOCX: $fname"
                else
                    echo "Warning: Failed to extract $fname using pandoc."
                fi
            elif [[ "$ext" == "pdf" ]]; then
                if command -v pdftotext >/dev/null; then
                    pdftotext "$file" "$TMPDIR/$base.txt"
                    if [ $? -eq 0 ]; then
                         echo "Extracted PDF: $fname"
                    else
                         echo "Warning: Failed to extract $fname using pdftotext."
                    fi
                else
                    echo "Error: 'pdftotext' not found. Cannot process PDF files."
                fi
            fi
        done

        echo "Extraction complete."

        #+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-
        # Load all text files
        FILES=("$TMPDIR"/*.txt)
        COUNT=${#FILES[@]}

        if [ "$COUNT" -eq 0 ]; then
            echo "No convertible files found (.doc, .docx, .pdf, or conversion failed)."
            exit 1
        fi

        echo "Found $COUNT text files for comparison."

        #((((((((((((((((((((((((((((start))))))))))))))))))))))))))))
        # Function to compute similarity (Jaccard Index scaled and bucketed)
        # -----------------------------
        compute_similarity() {
            f1="$1"
            f2="$2"

            # Normalize: lower-case, split by non-alphabetic chars, sort, and count unique words
            tr '[:upper:]' '[:lower:]' < "$f1" | tr -c 'a-zA-Z' '\n' | sort | uniq > "$TMPDIR/a_words"
            tr '[:upper:]' '[:lower:]' < "$f2" | tr -c 'a-zA-Z' '\n' | sort | uniq > "$TMPDIR/b_words"

            # Count common words (comm -12) and total unique words (union)
            COMMON=$(comm -12 "$TMPDIR/a_words" "$TMPDIR/b_words" | wc -l)
            TOTAL=$(cat "$TMPDIR/a_words" "$TMPDIR/b_words" | sort | uniq | wc -l)

            if [ "$TOTAL" -eq 0 ]; then
                echo 0
                return
            fi

            # Jaccard Similarity: (Intersection / Union) * 100
            RAW=$(echo "scale=4; ($COMMON/$TOTAL)*100" | bc)
            
            # Bucket the result to the nearest 5% (as per original logic)
            BUCKET=$(printf "%.0f\n" "$(echo "($RAW + 2.5) / 5" | bc -l)") # Add 2.5 for standard rounding to nearest 5
            BUCKET=$((BUCKET*5))

            # Ensure the percentage does not exceed 100
            if [ "$BUCKET" -gt 100 ]; then
                BUCKET=100
            fi
            
            echo "$BUCKET"
        }
        #)))))))))))))))))))))))))))))end(((((((((((((((((((((((((((((

        #+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-
        # Build TSV header (using Tab as delimiter)
        echo -n "File" > "$OUTPUT"
        for f in "${FILES[@]}"; do
            name=$(basename "$f" .txt)
            # Use the defined TAB character
            echo -n "${TAB}${name}" >> "$OUTPUT"
        done
        echo "" >> "$OUTPUT" # Newline after header

        #+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-
        # Build plagiarism matrix (using Tab as delimiter)
        for f1 in "${FILES[@]}"; do
            name1=$(basename "$f1" .txt)
            echo -n "$name1" >> "$OUTPUT"

            for f2 in "${FILES[@]}"; do
                if [ "$f1" = "$f2" ]; then
                    # Use the defined TAB character
                    echo -n "${TAB}100%" >> "$OUTPUT"
                else
                    perc=$(compute_similarity "$f1" "$f2")
                    # Use the defined TAB character
                    echo -n "${TAB}${perc}%" >> "$OUTPUT"
                fi
            done

            echo "" >> "$OUTPUT" # Newline after each row
        done

        #clear
        #echo -e "   \n\e[32mPlagiarism check completed successfully!\e[0m"
        #echo "TSV report saved at: $OUTPUT"

        # to delete temporary files 
        rm -rf "$TMPDIR"
EOF
    #--------------------------end-------------------------------



    #=========================start==============================
    # FILE:Create the script that combines the plagiarism report with student info and sends mails
    #=========================start==============================
    cat > ~/pdas/app_files/student_info_scrapper_engine.sh <<'EOF'
        #!/bin/bash

        # STUDENT INFO SCRAPER ENGINE (TAB-DELIMITED FILES AND CUSTOM OUTPUT)
        # This script processes a plagiarism report (TSV) and a student info file (TSV).

        # Input Arguments
        REPORT_FILE="$1"	# $1: The main Plagiarism report matrix 
        STUDENT_INFO_TSV="$2"	# $2: The student information file 

        # Define the Tab character for consistent use with IFS and awk
        TAB=$'\t'

        # Set the minimum plagiarism threshold (0% by default, can be changed)
        MINIMUM_PLAG_PERCENT=0

        # ==============================================================================
        # 1. Validation and Setup
        # ==============================================================================
        if [[ ! -f "$REPORT_FILE" ]]; then
            echo -e "\033[0;31mEngine Error: Report file not found: $REPORT_FILE \033[0m"
            exit 1
        fi

        if [[ ! -f "$STUDENT_INFO_TSV" ]]; then
            echo "\033[0;31mEngine Error: Student info TSV file not found: $STUDENT_INFO_TSV\033[0m"
            exit 1
        fi

        echo ">> Student Info Scraper Engine Started..."

        # ==============================================================================
        # 2. Helper Function: Get student details from the TSV file (Student Info)
        # ==============================================================================
        get_student_details() {
            local sid="$1"
            local file="$2"

            # Use awk with the Tab as the Field Separator (-F"$TAB")
            awk -F"$TAB" -v id="$sid" '
                {
                    # Clean up potential Windows carriage returns
                    gsub(/\r/, "") 
                    #Remove trailing spaces and tabs from the ID field ($4) 
                    sub(/[[:space:]]+$/, "", $4); 
                }
                # Check if the Student ID column ($4) matches the target ID
                $4 == id {
                    # Print Name ($2) | Mail ($3) | Phone ($5) | Section ($6)
                    print $2 "|" $3 "|" $5 "|" $6;
                    exit;
                }
            ' "$file"
        }

        # ==============================================================================
        # 3. Read Matrix Header (Student IDs)
        # ==============================================================================
        IFS="$TAB" read -r -a MATRIX_HEADERS <<< "$(head -n 1 "$REPORT_FILE")"

        # ==============================================================================
        # 4. Main Loop: Traverse each data row in the report matrix
        # ==============================================================================
        while IFS="$TAB" read -r -a ROW_DATA; do

            #Aggressively clean the student ID read from the report file 
            # to ensure no hidden characters (like 100% or \r) remain in the ID.
            student_id=$(echo "${ROW_DATA[0]}" | tr -d '\r' | xargs)

            # Get all student info fields using the helper function
            IFS='|' read -r st_name st_mail st_phone st_section \
                <<< "$(get_student_details "$student_id" "$STUDENT_INFO_TSV")"

            if [[ -z "$st_name" ]]; then
                echo "\033[0;31m⚠ Warning: Student ID $student_id not found in student-info TSV. Skipping.\033[0m"
                continue
            fi

            # Initialize the list to an empty string for safety
            matches_list=""

            # Iterate through the columns of the current row (starting at index 1)
            for i in "${!ROW_DATA[@]}"; do
                
                # We start loop index 'i' at 0, but skip the first column (i=0) inside the loop, 
                # as it is the current student ID, and we handle the self-match check explicitly.
                if [[ $i -eq 0 ]]; then 
                    continue 
                fi
                
                match_id="${MATRIX_HEADERS[$i]}"
                pct="${ROW_DATA[$i]}"

                #Aggressively clean the percentage value (pct) to remove all 
                # leading/trailing whitespace and carriage returns (\r) that may be 
                # attached to the last field in the file.
                pct=$(echo "$pct" | tr -d '\r' | xargs)

                # Extract the numeric percentage value for comparison
                pct_value=$(echo "$pct" | tr -d '%' | awk '{print int($0)}')

                # 1. Skip self-match (the current ID against itself)
                # This check is vital since the report file has the self-match data in the second column (i=1)
                if [[ "$student_id" == "$match_id" ]]; then
                    continue
                fi

                # 2. Skip if the percentage is less than the minimum threshold
                if [[ -z "$pct_value" || "$pct_value" -lt "$MINIMUM_PLAG_PERCENT" ]]; then
                    continue
                fi

                # Append to the matches list using a custom separator (comma and tab)
                # We append with a space after the comma to match the requested output style
                matches_list+="${match_id}(${pct}), ${TAB}"
            done

            #Use sed for robust cleanup of the trailing comma, space, and tab separator.
            # This prevents the list from being corrupted or cut short.
            # We look for ", " followed by zero or more tabs at the end of the string.
            matches_list=$(echo "$matches_list" | sed 's/,[\t ]*$//')


            # --------------------------------------------------------
            # GENERATE CUSTOM OUTPUT FORMAT testing purpose
            # --------------------------------------------------------
            #echo ""
            #echo "student id: $student_id"
            #echo "student name: $st_name"
            #echo "Student mail: $st_mail"
            #echo "student number: $st_phone"
            #echo "plag_found_with: $matches_list"
            
            # --------------------------------------------------------
            # MAIL SENDER EXPORT
            # --------------------------------------------------------
            export RECEIVER="$st_name"
            export TO_Mail="$st_mail"
            export STUDENT_ID="$student_id"
            export MATCHES_LIST="$matches_list"

            echo " >> Sending mail..."
            bash "$HOME/pdas/app_files/mail_sender.sh"

            echo "Mail sent."
            echo "--------------------------------------------------------"
            
        # Process the report file starting from the second line (excluding header)
        done < <(tail -n +2 "$REPORT_FILE")

        echo ">> \e[32mMail Send successfully!\e[0m"
        read -r -p "Press Enter to return..."
EOF
    #--------------------------end-------------------------------



    #=========================start==============================
    # Create the template for the email content
    #=========================start==============================
    cat > ~/pdas/app_files/mail_body.txt <<'EOF'
Dear $RECEIVER,

Plagiarism Detected: ID $STUDENT_ID
This email is to inform you that we have reviewed your recent submission. Unfortunately, our plagiarism detection system found significant similarities between your document and other student submissions.

The specific matches found in your document are as follows:
$MATCHES_LIST

Academic integrity is a core value of our institution. However, I am providing you with an opportunity to rectify this. You are required to revise your work to ensure it is completely original and resubmit it within 7 days.

I hope you treat this matter with the seriousness it deserves and correct your work accordingly.

Kind regards,

Md. Taufiq Hasan
Lecturer, Daffodil International University
EOF
    #--------------------------end-------------------------------



    #=========================start==============================
    # Create the main application script with the menu and control flow
    #=========================start==============================
    cat > ~/pdas/plagiarism_DAS.sh<<'EOF'
        #!/bin/bash

        #===============================================
        # --- 1. Define Color and Style Variables ---
        TITLE_COLOR='\033[1;36m'  # Bold Cyan
        OPTION_COLOR='\033[0;33m' # Yellow
        PROMPT_COLOR='\033[1;37m' # Bold White
        BORDER_COLOR='\033[0;90m' # Bright Black/Gray
        NC='\033[0m'              # No Color (to reset)

        SUCCESS_COLOR='\033[1;32m'    # Bold Green (For success messages)
        ERROR_COLOR='\033[1;31m'      # Bold Red (For serious errors)
        HIGHLIGHT_COLOR='\033[0;35m'  # Magenta (Good for emphasizing specific data)
        INFO_COLOR='\033[0;34m'       # Blue (For informational messages)
        BRIGHT_YELLOW='\033[1;93m'    # Brighter Yellow (For warnings/status)
        BG_WHITE_FG_BLACK='\033[7;30m' # Reversed/Highlighted (Black text on White background)


        # --- 2. Define Border Characters (Unicode/UTF-8) ---
        TLC="${BORDER_COLOR}┌" # Top Left Corner
        H="${BORDER_COLOR}─"   # Horizontal Line
        TRC="${BORDER_COLOR}┐" # Top Right Corner
        V="${BORDER_COLOR}│"   # Vertical Line
        BLC="${BORDER_COLOR}└" # Bottom Left Corner
        BRC="${BORDER_COLOR}┘" # Bottom Right Corner

        # --- 3. Menu Setup Variables ---
        # Define the overall width of the content area (excluding the corners)
        WIDTH=45 
        # Create a solid horizontal line string of the defined WIDTH using $H
        LINE_H="──────────────────────────────────────────────────"

        #===========================================================

        # --- Function to draw the menu and handle input ---
        draw_menu_func() {
            clear # Clear the screen before drawing the menu
            
            echo -e "${BORDER_COLOR}${TLC}${LINE_H}${TRC} ${NC}" #Top Border: ┌───────────────────┐

            echo -e "${V}  ${TITLE_COLOR}Plagiarism Detector and Alert System Dashboard${NC}  ${V}"  #Title Line (Centered and Bold Cyan)
            echo -e "${V}                     ${TITLE_COLOR}Dashboard${NC}                    ${V}"

            
            echo -e "${V}${LINE_H}${V}" #Separator Line: │───────────────────│

            # 4. Menu Options (Left-aligned and Yellow)
            echo -e "${V} ${OPTION_COLOR}    1. Check Files for plagiarism${NC}                ${V}"
            echo -e "${V} ${OPTION_COLOR}    2. View Plagiarism Reports${NC}                   ${V}"
            echo -e "${V} ${OPTION_COLOR}    3. View Student Information${NC}                  ${V}"
            echo -e "${V} ${OPTION_COLOR}    4. Show Mail Reports${NC}                         ${V}"
            echo -e "${V} ${OPTION_COLOR}    5. Send mail${NC}                                 ${V}"
            echo -e "${V} ${OPTION_COLOR}    0. Exit${NC}                                      ${V}"

            echo -e "${BLC}${LINE_H}${BRC}" #Bottom Border: └───────────────────┘

            echo -e "${PROMPT_COLOR}  Please choose an option: ${NC}\c"   #Prompt (Bold White)
        }

        #===========================================================
        plagarism_checker_func() {
            path_folder_plag_check="$1"
            semester="$2"
            section="$3"

            ENGINE="$HOME/pdas/app_files/plagarism_checker_engine.sh"

            echo "Starting plagiarism check for folder: $path_folder_plag_check"
            bash "$ENGINE" "$path_folder_plag_check" "$semester" "$section"
        }

        #==========================================================================================

        #==========================================================================================

        mail_sender_func() {
            plag_report_file_name="$HOME/pdas/Reports/$1"
            path_folder_student_info="$HOME/pdas/Student info/$2"
        #echo "TEST: $1 & $2"
            # mail sending code here
             ENGINE="$HOME/pdas/app_files/student_info_scrapper_engine.sh"

            read -p " Enter Mail Subject: " mail_sub
            read -p " Enter CC(if any): " cc
            read -p " Enter BCC(if any): " bcc

            export THE_CC="$cc"
            export THE_BCC="$bcc"
            export THE_SUBJECT="$mail_sub"



            echo "Export student info and Mailing start...."
            bash "$ENGINE" "$plag_report_file_name" "$path_folder_student_info" 
            

        }

        #===============================================================================================
        view_tsv_as_table_func() {
            clear

            
            local FILE_PATH="$1"

            echo "--- Attempting to read file: $FILE_PATH ---"
            
            # Check if the file exists
            if [ ! -f "$FILE_PATH" ]; then
                echo "Error: File not found at path: $FILE_PATH" >&2
                return 2
            fi
            
            # Check if the file is empty
            if [ ! -s "$FILE_PATH" ]; then
                echo "Error: File is empty: $FILE_PATH" >&2
                return 3
            fi

            # Use 'cat' to output the file content, pipe it to 'column' for tabular formatting.
            # -t: Create a table
            # -s $'\t': Specify the field separator as a Tab character (TSV)
            # The 'tr -d "\r"' is added to handle files created on Windows/DOS systems, 
            # ensuring correct line breaks in a Unix environment.
            cat "$FILE_PATH" | tr -d '\r' | column -t -s $'\t'
            
            echo "--------------------------------------------------------"
        }
        #===============================================================================================





        while true; do

        draw_menu_func  #to show all the options
        read choice

        case "$choice" in

            1)
             clear # Clear the screen 
            
             echo -e "${TLC}${LINE_H}${TRC}" #Top Border: ┌───────────────────┐
             echo -e "${V} ${TITLE_COLOR}    1. Check Files for plagiarism${NC}                ${V}"
             echo -e "${BLC}${LINE_H}${BRC}"    #bottom border

            # print the "value inside colon" and scan after variable
            read -p "   Enter the Semester: " semester
                read -p "   Enter the Section: " section
            read -p "   Enter directory of folder to check plagiarism: " path_folder_plag_check
            

            # Call plagiarism checker function
            plagarism_checker_func "$path_folder_plag_check" "$semester" "$section"
            
            file_name="${semester}_${section}.txt"  #Plagiarism report file name
                
                echo "-----------------------------------------"
            
            while true; do
                clear # Clear the screen 
                
                 echo -e "${TLC}${LINE_H}${TRC}" #Top Border: ┌───────────────────┐
                 echo -e "${V} ${TITLE_COLOR}    1. Check Files for plagiarism${NC}                ${V}"
                 echo -e "${V}${LINE_H}${V}"    #Separator Line: │───────────────────│
                 echo -e "${V}                                                  ${V}"
                 echo -e "${V}   \e[32mPlagiarism check completed successfully!\e[0m       ${V}"
                     echo -e "${V}   TSV report saved at:                           ${V}"
                     echo -e "${V}      Home/username/pdas/Reports/${file_name}    ${V}"
                 echo -e "${V}                                                  ${V}"
                   
                     echo -e "${V}   ${OPTION_COLOR}1. Show Plagiarism Report                 ${NC}     ${V}"
                     echo -e "${V}   ${OPTION_COLOR}2. Send Mail to the Students              ${NC}     ${V}"
                     echo -e "${V}   ${OPTION_COLOR}0. Exit                             ${NC}           ${V}"
                     echo -e "${BLC}${LINE_H}${BRC}"    #Bottom Border: └───────────────────┘        

                     echo -e "${PROMPT_COLOR}Please choose an option: ${NC}\c"    #Prompt (Bold White)         
                      read option

                    case "$option" in 
                        1)
                    clear # Clear the screen 
                
                    echo -e "${TLC}${LINE_H}${TRC}" #Top Border: ┌───────────────────┐
                    echo -e "${V} ${TITLE_COLOR}    1>1. Show Plagiarism Report ${NC}                ${V}"
                    echo -e "${BLC}${LINE_H}${BRC}" #Bottom Corner: 

                    #visit the Reports folder to access the file
                            cd ~ || exit
                            cd pdas/Reports || exit

                        # Example to open the file:
                                # xdg-open "$file_name"
                        #cat "$file_name"
                    PLAG_REPORT_FILE_PATH="$HOME/pdas/Reports/$file_name"
                    view_tsv_as_table_func "$PLAG_REPORT_FILE_PATH"
                    read  #to hold the screen

                        ;;
                        2)
                     clear # Clear the screen 
                
                     echo -e "${TLC}${LINE_H}${TRC}" #Top Border: ┌───────────────────┐
                     echo -e "${V} ${TITLE_COLOR}    1>2. Send Mail to the Students${NC}               ${V}"
                     echo -e "${BLC}${LINE_H}${BRC}"    #Bottom Corner: 
                    
                    #visit the student info folder to access the file
                        cd ~ || exit
                            cd "pdas/Student info" || exit
                            ls
                           
                    read -p "   Enter student file name (student.csv): " file_name2
            # path_folder_student_info=~/pdas/"Student info"
                            
                            # Call mail sender function
                            mail_sender_func "$file_name" "$file_name2" #file_name=Plag_report & file_name2=student info
                    

                        ;;
                    0) break 
                        #echo ""
                    ;;

                        *)
                            echo "\033[0;31m   Invalid input! Please select 1 or 2.\033[0m"
                        ;;
                    esac
              done
            ;;
            2)
            clear # Clear the screen 
            
            echo -e "${TLC}${LINE_H}${TRC}" #Top Border: ┌───────────────────┐
            echo -e "${V} ${TITLE_COLOR}    2. View Plagiarism Report ${NC}                ${V}"
            echo -e "${BLC}${LINE_H}${BRC}" #Bottom Corner: 

            #visit the Reports folder to access the file
                cd ~ || exit
                cd pdas/Reports || exit
            ls
            read -p "Enter Report File Name to Open: " file_name_report
                    
            if [ -f "$file_name_report" ]; then
                PLAG_REPORT_FILE_PATH="$HOME/pdas/Reports/$file_name_report"
                view_tsv_as_table_func "$PLAG_REPORT_FILE_PATH"
            else
                echo "File not found: $file_name_report"
            fi
            read temp   #to hold the screen

            ;;

            3)
            clear # Clear the screen 
            
            echo -e "${TLC}${LINE_H}${TRC}" #Top Border: ┌───────────────────┐
            echo -e "${V} ${TITLE_COLOR}    3. View Student Information ${NC}                ${V}"
            echo -e "${BLC}${LINE_H}${BRC}" #Bottom Corner: 

            #visit the Student info folder to access the file
                cd ~ || exit
                cd "pdas/Student info" || exit
            ls
            read -p "Enter Student Info File Name to view: " file_name_student_info
                    
            if [ -f "$file_name_student_info" ]; then
                
                STUDENT_INFO_FILE_PATH="$HOME/pdas/Student info/$file_name_student_info"
                view_tsv_as_table_func "$STUDENT_INFO_FILE_PATH"
            else
                echo "File not found: $file_name_student_info"
            fi
            read temp   #to hold the screen
            ;;

            4)
            clear # Clear the screen 
            
            echo -e "${TLC}${LINE_H}${TRC}" #Top Border: ┌───────────────────┐
            echo -e "${V} ${TITLE_COLOR}    4. Show Mail Reports  ${NC}                       ${V}"
            echo -e "${BLC}${LINE_H}${BRC}" #Bottom Corner: 

            #visit the Mail Log to access the file
                cd ~ || exit
                cd "pdas/Mail_Logs" || exit
            ls
            read -p "Enter the Log File Name to View: " file_name_log
                    
            if [ -f "$file_name_log" ]; then
                LOG_FILE_PATH="$HOME/pdas/Mail_Logs/$file_name_log"
                view_tsv_as_table_func "$LOG_FILE_PATH"
            else
                echo "File not found: $file_name_log"
            fi
            read temp   #to hold the screen
            ;;
            
            5)
            clear # Clear the screen 
            
            echo -e "${TLC}${LINE_H}${TRC}" #Top Border: ┌───────────────────┐
            echo -e "${V} ${TITLE_COLOR}    5. Send mail     ${NC}                            ${V}"
            echo -e "${BLC}${LINE_H}${BRC}" #Bottom Corner: 

                cd ~ || exit
                cd "pdas/Reports" || exit
                ls
            read -p "Enter report file name to open: " file_name_report
            file_name_report=$(echo "$file_name_report" | tr -d '\r')   # Remove CR

            cd ~ || exit
                cd "pdas/Student info" || exit
                ls
            read -p "Enter student file name (student.csv):" file_name_student_info
            file_name_student_info=$(echo "$file_name_student_info" | tr -d '\r')   # Remove CR
               
            mail_sender_func "$file_name_report" "$file_name_student_info"
            ;;

            0)
                echo "Thank you for staying with Us.Goodbye!"
            clear
                exit 0

            ;;

            *)
                echo "Invalid option! Choose 1/2/3/4/5"
            ;;
        esac

        done
EOF
    #--------------------------end-------------------------------
#\\\\\\\\\\\\\\\\\\\\\\\\\\end///////////////////////////////







#/////////////////////////start\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\
# --- 2.INSTALLATION & SETUP ---                            \
#/////////////////////////start\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\



# Show the instruction of getting Gmail app password
	# --- DISPLAY THE GMAIL INSTRUCTIONS ---
    clear
    echo ""
    echo -e "${TITLE_STYLE}==========================================================${RESET}"
    echo -e "${HEADER_STYLE}          INSTRUCTIONS: GET A GMAIL APP PASSWORD       ${RESET}"
    echo -e "${TITLE_STYLE}==========================================================${RESET}"
    echo ""
    echo -e "${WARN_RED}⚠  IMPORTANT WARNING:${RESET}"
    echo -e "${WARN_RED}   You CANNOT use your normal Gmail password.${RESET}"
    echo ""
    echo -e "${ITALIC}Instead, follow these steps:${RESET}"
    echo ""
    echo -e " ${ACCENT_GREEN}1.${RESET} Go to: ${LINK_BLUE}https://myaccount.google.com/apppasswords${RESET}"
    echo ""
    echo -e " ${ACCENT_GREEN}2.${RESET} Settings:"
    echo -e "    Select app ${BOLD}→${RESET} \"${HIGHLIGHT}Mail${RESET}\""
    echo -e "    Device     ${BOLD}→${RESET} \"${HIGHLIGHT}Other${RESET}\" ${ITALIC}(Name it: \"Ubuntu Mail\")${RESET}"
    echo ""
    echo -e " ${ACCENT_GREEN}3.${RESET} Copy the ${HEADER_STYLE}16-digit password${RESET} Google shows you."
    echo -e "    ${ITALIC}(It will look like: xxxx xxxx xxxx xxxx)${RESET}"
    echo ""
    echo -e " ${ACCENT_GREEN}4.${RESET} You will paste that password in the next prompt."
    echo ""
    echo -e "${TITLE_STYLE}----------------------------------------------------------${RESET}"
    echo -e "Press ${ACCENT_GREEN}${BOLD}ENTER${RESET} when you have your 16-digit password ready."
    echo -e "${TITLE_STYLE}----------------------------------------------------------${RESET}"
    read

# Run the install mail server file
	bash ~/pdas/app_files/install_mail_server.sh


# --- Prompt user to edit mail body ---
clear
echo ""
echo -e "${TITLE_STYLE}==========================================================${RESET}"
echo -e "${TITLE_STYLE}          📧  DEFAULT EMAIL TEMPLATE EDITOR  📧           ${RESET}"
echo -e "${TITLE_STYLE}==========================================================${RESET}"
echo ""
echo -e "${ACCENT_GREEN}>>${RESET} ${ITALIC}This operation opens the${RESET} ${WARN_RED}**LIVE**${RESET} ${ITALIC}email template file.${RESET}"
echo -e "${ACCENT_GREEN}>>${RESET} ${HEADER_STYLE}ACTION:${RESET} You will edit the default body text."
echo ""
echo -e "${TITLE_STYLE}----------------------------------------------------------${RESET}"
echo -e "${HEADER_STYLE}### NANO EDITOR INSTRUCTIONS ###${RESET}"
echo -e " ${ACCENT_GREEN}*${RESET} ${BOLD}View:${RESET}              The current default email body will load."
echo -e " ${ACCENT_GREEN}*${RESET} ${BOLD}SAVE & EXIT:${RESET}       Press ${HIGHLIGHT}Ctrl+O${RESET} (Write Out) ${BOLD}→${RESET} ${HIGHLIGHT}Enter${RESET} ${BOLD}→${RESET} ${HIGHLIGHT}Ctrl+X${RESET}."
echo -e " ${ACCENT_GREEN}*${RESET} ${BOLD}EXIT WITHOUT SAVE:${RESET} Press ${HIGHLIGHT}Ctrl+X${RESET} ${BOLD}→${RESET} ${HIGHLIGHT}N${RESET}."
echo -e "${TITLE_STYLE}----------------------------------------------------------${RESET}"
echo ""
echo -e "Press ${ACCENT_GREEN}${BOLD}ANY KEY${RESET} to proceed to the editor..."
read
nano ~/pdas/app_files/mail_body.txt


#+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-

#pandoc is a universal document converter
echo "Installing pandoc......"

sudo apt install pandoc
sudo apt install poppler-utils   # for pdf convertion

sudo apt install dos2unix   # if not installed
dos2unix ~/pdas/app_files/plagarism_checker_engine.sh


#+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-
#Give all the files executing access
chmod +x ~/pdas/app_files/plagarism_checker_engine.sh
chmod +x ~/pdas/app_files/student_info_scrapper_engine.sh
chmod +x ~/pdas/app_files/mail_sender.sh
chmod +x ~/pdas/app_files/install_mail_server.sh
chmod +x ~/pdas/app_files/gmail_app_password.txt
chmod +x ~/pdas/app_files/mail_body.txt
chmod +x ~/pdas/plagiarism_DAS.sh



#+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-
#install a desktop icon to use application
cat > ~/Desktop/Plagiarism_DAS.desktop <<'EOF'

    [Desktop Entry]
    Type=Application
    Name=Plagiarism Detector & Alert System
    Exec=/home/yourusername/pdas/plagiarism_DAS.sh
    Icon=utilities-terminal
    Terminal=true
EOF

chmod +x ~/Desktop/Plagiarism_DAS.desktop






#+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-+-
# success  message show


# --- SUCCESS & LAUNCH DISPLAY ---
    clear
    echo ""
    echo -e "${TITLE_STYLE}==========================================================${RESET}"
    echo -e "${ACCENT_GREEN}     🎉  SUCCESS! APPLICATION INSTALLED SUCCESSFULLY  🎉 ${RESET}"
    echo -e "${TITLE_STYLE}==========================================================${RESET}"
    echo ""
    echo -e "${ACCENT_GREEN}>>${RESET} The Plagiarism Detection System (pDAS) is now ${BOLD}ready${RESET}."
    echo ""
    echo -e "${HEADER_STYLE}## STEP 3: LAUNCHING THE APPLICATION${RESET}"
    echo ""
    echo -e "${ITALIC}The command is:${RESET}"
    echo ""
    echo -e "    ${HIGHLIGHT}bash ~/pdas/plagiarism_DAS.sh${RESET}"
    echo ""
    echo -e "${TITLE_STYLE}----------------------------------------------------------${RESET}"
    echo -e "Press ${ACCENT_GREEN}${BOLD}ENTER${RESET} to launch the application now."
    echo -e "${TITLE_STYLE}----------------------------------------------------------${RESET}"
    read

bash ~/pdas/plagiarism_DAS.sh