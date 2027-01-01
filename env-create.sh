#!/bin/bash
# -------------------------------------------------------------------------------------
#
# Copyright (c) 2023, WSO2 Inc. (http://www.wso2.com). All Rights Reserved.
#
# This software is the property of WSO2 Inc. and its suppliers, if any.
# Dissemination of any information or reproduction of any material contained
# herein in any form is strictly forbidden, unless permitted by WSO2 expressly.
# You may not alter or remove any copyright or other notice from copies of this content.
#
# --------------------------------------------------------------------------------------
# =====================================================================================================================
# Functions
# =====================================================================================================================

# Show usage of the script and exit with a zero code
#
show_usage_and_exit() {
    echo
    echo "Usage: bash $(basename "$0") -c [CONFIGFILE]"
    echo "Create a deployment using the artifacts."
    echo "This script creates a deployment based on the information provided by"
    echo "a configuration file. The configuration file to use should be passed "
    echo "in as an argument. Use flag \"-h\" to see the proper usage of the "
    echo "script."
    echo
    echo "Mandatory argument:"
    echo "     -c - the configuration file to use. The script will derive all "
    echo "          other configuration file locations from the values defined"
    echo "          in this file"
    echo
    echo "     -i - Run terraform initialization"
    echo
    echo "     -h - display this help and exit"
    echo
    echo "     -l - Which layer to deploy"
    echo
    echo "Exit status:"
    echo "     0 if OK,"
    echo "     1 if minor problems (e.g. cannot access configuration file),"
    echo "     2 if connectivity problems (e.g. cannot access AZ APIs),"
    echo "     3 if Terraform and other tools fail. Refer their guides on detailed "
    echo "        exit codes."
    echo "     4 if required tools cannot be found (e.g. cannot use terraform command),"
    echo
    echo
    exit 0
}

# Colour schema for logs
RED='\033[01;31m'
GREEN='\033[01;32m'
DEFAULT='\033[00m'
BOLD='\033[1m'
YELLOW='\033[0;33m'

# Print a horizontal line across the terminal irrespective of the terminal width
# The character used is a dash '-'
#
hr() {
    printf '\e[1m%*s\e[0m\n' "${COLUMNS:-$(tput cols)}" '' | tr ' ' -
}

# Print a check mark (✔) and terminates the line
#
print_checkmark() {
    echo -en $'\e[1m \u2714\e[0m'
    echo
}

# Prints a header message between two horizontal lines
#
# $1 - Message to be printed
#
print_header() {
    echo
    echo
    hr
    echo $'\e[1m'"${1}"$'\e[0m'
    hr
    echo
}

# =====================================================================================================================
# Start Script Execution
# =====================================================================================================================

# Check for required tools
command -v terraform >/dev/null 2>&1 || {
    echo -e >&2 "${RED}Terraform cannot be found. Follow https://learn.hashicorp.com/terraform/getting-started/install.html to install Terraform."
    echo -e >&2 "Aborting...${DEFAULT}"
    exit 4
}

# Start calculating time taken to execute script
SECONDS=0

root_path=$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )

# Mandatory flag -c value will be assigned to this
main_conf_file=""
# Parse flags
while getopts c:l:hipa FLAG; do
    case $FLAG in
        c)
            main_conf_file=$OPTARG
            ;;
        l)
            layer_number=$OPTARG
            ;;
        h)
            show_usage_and_exit
            ;;
        i)
            execute_initialization=true
            ;;
        a)
            terraform_auto_approve=true
            ;;
        p)
            terraform_plan_only=true
            ;;
        \?)
            show_usage_and_exit
    esac
done

# Sanitize input
if [[ "$main_conf_file" == "" ]]; then
   echo -e "${RED}A configuration file was not specified${DEFAULT}"
   show_usage_and_exit
fi
if [[ "$layer_number" == "" ]]; then
   echo -e "${RED}A layer has not been specified${DEFAULT}"
   show_usage_and_exit
fi

# Construct the conf file path
main_conf_file="${root_path}/${main_conf_file}"

# Check if the specified config file exists
if [[ ! -f ${main_conf_file} ]]; then
   echo -e "${RED}The configuration file specified was not found: ${main_conf_file}${DEFAULT}"
   echo
   exit 1
fi

# Provided config file name without the extension (exclude the tfvars part of the file string)
conf_filename_without_ext="${main_conf_file%.*}"

# Derive the secrets file name
secret_conf_file="${conf_filename_without_ext}.secrets.tfvars"

# Check for existence of secrets file
if [[ ! -f ${secret_conf_file} ]]; then
   echo -e "${RED}The secrets file, ${secret_conf_file} was not found. Please follow the${DEFAULT}"
   echo -e "${RED}README to create a secrets config file to store sensitive configuration.${DEFAULT}"
   echo
   exit 1
fi

echo -e "Using configuration ${GREEN}${main_conf_file}  ${DEFAULT}"
echo -e "Using secrets configuration ${GREEN}${secret_conf_file}  ${DEFAULT}"

# Read basic values from the configuration file
deployment_project=$(grep -E "^[ ]*project[ ]+=" "$main_conf_file" | awk '{$1=$2=""; gsub(/^[ \t]+|[ \t]+$/,"",$0); print $0}' | tr -d '"')
deployment_client_name=$(grep -E "^[ ]*shorthand_client_name[ ]+=" "$main_conf_file" | awk '{$1=$2=""; gsub(/^[ \t]+|[ \t]+$/,"",$0); print $0}' | tr -d '"')

#print_header "Initializing deployment..."

echo
echo -e "Project        : ${BOLD}${deployment_project}${DEFAULT}"
echo -e "Client Name    : ${BOLD}${deployment_client_name}${DEFAULT}"
echo

# Directory where Terraform deployment is
pattern_location="${root_path}/terraform/deployments/layer-${layer_number}"
output_location=${root_path}/outputs
mkdir -p "${output_location}"

# =====================================================================================================================

# Start the creation process
pushd "${pattern_location}" > /dev/null 2>&1  || exit
   if [[ $execute_initialization == "true" ]]; then
     echo -e "${BOLD}Getting any updates for terraform modules...${DEFAULT}"
     "${root_path}/scripts/fetch_modules.sh" "${pattern_location}" || exit 3
     terraform get

     echo -e "${BOLD}Initializing Terraform remote backend...${DEFAULT}"
     terraform init

     # Collect exit code
     tf_init_ec=$?
     echo
   else
     tf_init_ec=0
   fi

   # Cannot continue without the backend being initialized
   if [ $tf_init_ec != 0 ]; then
       echo -e "${RED}Backend initialization failed.${DEFAULT}"
       echo "\`terraform init\` exit code $tf_init_ec"
       exit 3
   fi

   echo
   echo -e "${BOLD}Validating Terraform scripts files.${DEFAULT}"
   terraform validate
   tf_validate_ec=$?

   # Cannot continue if validation fails
   if [ $tf_validate_ec != 0 ]; then
      echo -e "${RED}Terraform script validation failed.${DEFAULT}"
      echo "\`terraform validation\` exit code $tf_validate_ec"
      exit 3
   fi

   echo
   echo -e "${YELLOW}Formatting Terraform source files.${DEFAULT}"
   terraform fmt

   # =====================================================================================================================
  if [[ $terraform_plan_only == "true" ]]; then
      print_header "Running Terraform Plan for Choreo ${deployment_client_name}"
      echo
      terraform plan -var-file="${secret_conf_file}" -var-file="${main_conf_file}"
      tf_plan_ec=$?

      if [ "$tf_plan_ec" != 0 ]; then
          echo -e "${RED}Terraform Plan has failed.${DEFAULT}"
          echo "Terraform Plan exit code: $tf_apply_ec"
          exit 3
      fi
    else

    if [[ $terraform_auto_approve == "true" ]]; then
          print_header "Creating Infrastructure for Choreo ${deployment_client_name} with auto approval"
          echo
          terraform apply -auto-approve -var-file="${secret_conf_file}" -var-file="${main_conf_file}"

          # Export the outputs to a JSON file
          terraform output -json > ${output_location}/output_${layer_number}.json
          tf_apply_ec=$?
      else
          print_header "Creating Infrastructure for Choreo ${deployment_client_name}"
          echo
          terraform apply -var-file="${secret_conf_file}" -var-file="${main_conf_file}"

          # Export the outputs to a JSON file
          terraform output -json > ${output_location}/output_${layer_number}.json
          tf_apply_ec=$?

      if [ "$tf_apply_ec" != 0 ]; then
          echo -e "${RED}Environment creation failed.${DEFAULT}"
          echo "Terraform apply exit code: $tf_apply_ec"
          exit 3
      fi
    fi
  fi
      popd > /dev/null 2>&1 || exit

# =====================================================================================================================

hr
echo
echo
duration=$SECONDS
echo -e "${GREEN}Completed execution in ${YELLOW}$(( duration / 60 ))m $(( duration % 60 ))s.${DEFAULT}"
