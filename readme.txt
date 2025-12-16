# PDAS Application

## Overview
PDAS is a comprehensive Bash-based automation tool designed for educators and teaching assistants on Ubuntu/Debian systems. It streamlines the process of checking student assignments for plagiarism, generating reports, and automatically emailing students with alert notifications.

## Prerequisites
Before running the installer, ensure you have a terminal emulator and the `dos2unix` utility installed on your system.

## Installation Instructions

Follow these steps to install the application on your system.
1. Take the installer file to ~/Home/USER/
2. Go to command line/Terminal
3. Run below script
	cd ~
	# Install dos2unix if you don't have it
	sudo apt update && sudo apt install -y dos2unix

	# Convert and run the script
	dos2unix PDAS_installer.sh
	bash PDAS_installer.sh	

4. Follow the instructions.






Copyright © 2025 Karnel Krew. All Rights Reserved.