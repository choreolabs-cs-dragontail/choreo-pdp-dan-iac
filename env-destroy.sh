#!/usr/bin/env bash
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
function show_usage_and_exit() {
    echo
    echo "Usage: bash $(basename "$0") -c [CONFIGFILE]"
    echo "Destroy a deployment earlier created using the artifacts."
    echo
    echo
    echo "Mandatory argument:"
    echo "     -c - the configuration file to use. The script will derive all "
    echo "          other configuration file locations from the values defined"
    echo "          in this file"
    echo
    echo "     -h - display this help and exit"
    echo
    echo
    echo "Exit status:"
    echo "     0 if OK,"
    echo "     1 if minor problems (e.g. cannot access configuration file),"
    echo "     2 if user prompts to cancel,"
    echo "     3 if Terraform fails. Refer Terraform guides on detailed exit codes."
    echo "     4 if required tools cannot be found (e.g. cannot use terraform command),"
    echo
    exit 0
}

# Colour schema for logs
RED='\033[01;31m'
DEFAULT='\033[00m'
BOLD='\033[1m'
YELLOW='\033[0;33m'

# =====================================================================================================================
# Start Script Execution
# =====================================================================================================================

# Check for required tools
command -v terraform >/dev/null 2>&1 || { echo >&2 "Terraform cannot be found.  Aborting."; exit 4; }

# Start calculating time taken to execute script
SECONDS=0

root_path=$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )

# Mandatory flag -c value will be assigned to this
main_conf_file=""

while getopts c:l:hi FLAG; do
    case $FLAG in
        c)
            main_conf_file=$OPTARG
            ;;
        h)
            show_usage_and_exit
            ;;
        l)
            layer_number=$OPTARG
            ;;
        i)
            execute_initialization=true
            ;;
        \?)
            show_usage_and_exit
    esac
done


# Sanitize input
if [ "$main_conf_file" == "" ]; then
    echo -e "${RED}A configuration file was not specified${DEFAULT}"
    show_usage_and_exit
fi

#Construct the conf file path
main_conf_file="${root_path}/${main_conf_file}"

# Check if the specified config file exists
if [ ! -f $main_conf_file ]; then
    echo -e "${RED}The configuration file specified was not found: ${main_conf_file}${DEFAULT}"
    echo
    exit 1
fi
if [[ "$layer_number" == "" ]]; then
   echo -e "${RED}A layer has not been specified${DEFAULT}"
   show_usage_and_exit
fi

# Provided config file name without the extension
conf_filename_without_ext="${main_conf_file%.*}"
# Derive the secrets file name
secret_conf_file="${conf_filename_without_ext}.secrets.tfvars"

# Check for existence of secrets file
if [ ! -f $secret_conf_file ]; then
    echo -e "${RED}The secrets file, ${secret_conf_file} was not found. Please follow the${DEFAULT}"
    echo -e "${RED}README to create a secrets config file to store sensitive configuration.${DEFAULT}"
    echo
    exit 1
fi


echo -e "Using configuration ${BOLD}${main_conf_file}... ${DEFAULT}"
echo -e "Using secrets configuration ${BOLD}${secret_conf_file}... ${DEFAULT}"

# Read basic values from the configuration file
deployment_project=$(grep -E "^[ ]*project[ ]+=" $main_conf_file | awk '{$1=$2=""; gsub(/^[ \t]+|[ \t]+$/,"",$0); print $0}' | tr -d '"')
deployment_client_name=$(grep -E "^[ ]*shorthand_client_name[ ]+=" $main_conf_file | awk '{$1=$2=""; gsub(/^[ \t]+|[ \t]+$/,"",$0); print $0}' | tr -d '"')

provider=$(grep -E "^[ ]*provider[ ]+=" $main_conf_file | awk '{$1=$2=""; gsub(/^[ \t]+|[ \t]+$/,"",$0); print $0}' | tr -d '"')


# Read Client Secret key from $secret_conf_file for terraform backend
backend_key=$(grep -E "^[ ]*backend_key[ ]+=" "$secret_conf_file" | awk '{$1=$2=""; gsub(/^[ \t]+|[ \t]+$/,"",$0); print $0}' | tr -d '"')

echo
echo -e "Project        : ${BOLD}${deployment_project}${DEFAULT}"
echo -e "Customer       : ${BOLD}${deployment_client_name}${DEFAULT}"
echo

# Directory where Terraform deployment is
pattern_location="${root_path}/terraform/deployments/layer-${layer_number}"

# Ask for confirmation
echo
echo -n -e "${RED}Are you sure you want to destroy the ${deployment_client_name}, all state will be cleared "$'\e[0m'"(y/n): ${DEFAULT}"
read -r destroy

if [ "${destroy}" == "y" ]; then
  pushd $pattern_location > /dev/null 2>&1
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
    echo -e "${YELLOW}Destroying deployment..."

    terraform destroy -var-file=$secret_conf_file -var-file=$main_conf_file
    tf_destroy_ec=$?
  popd > /dev/null 2>&1

  # How did the destroy action go?
  if [ "$tf_destroy_ec" == "0" ]; then
    echo
    duration=$SECONDS
    echo $'\e[1;32m'"Completed execution in $(( $duration / 60 ))m $(( $duration % 60 ))s."$'\e[0m'
  elif [ "$tf_destroy_ec" == "1" ]; then
    echo -e "${RED}Destroy action cancelled.${DEFAULT}"
    echo -e "${RED}\`terraform destroy\` exit code $tf_destroy_ec${DEFAULT}"
    exit 2
  else
    echo -e "${RED}Destroy action failed.${DEFAULT}"
    echo "\`terraform destroy\` exit code $tf_destroy_ec"
    exit 3
  fi
else
    echo "Aborting..."
    exit 2
fi
