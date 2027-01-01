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
export AWS_DEFAULT_OUTPUT="json"
# Helper function to print help
# Helper function to display usage
show_usage() {
    echo
    echo "Usage: bash $(basename "${0}") --onboard-usernames true \\"
    echo "                                  --offboard-usernames [WSO2_PDP_MANAGEMENT_KEY_VAULT_NAME] \\"
    echo "                                  --customer-access-key-id [CUSTOMER_ACCESS_KEY_ID] \\"
    echo "                                  --customer-secret-access-key-id [CUSTOMER_SECRET_ACCESS_KEY_ID] \\"
    echo "                                  --region [CUSTOMER_DEPLOYMENT_REGION] \\"
    echo "                                  --customer-short-hand-name [CUSTOMER_SHORT_HAND_NAME] \\"
    echo
    echo "Mandatory argument:"
    echo "          --customer-access-key-id        - Customer Access Key ID"
    echo "          --customer-secret-access-key-id - Customer Secret Access Key ID"
    echo "          --region                        - Customer Deployment region"
    echo "          --customer-short-hand-name      - Customer Short hand name"
    echo "          --data-file | -d                - Data file location"
    echo
    echo "Optional arguments:"
    echo "     -a | --onboard-usernames                    - Users to be onboarded"
    echo "     -r | --offboard-usernames                   - Users to be removed"
    echo "     -x | --admin-flag                           - Flag for specifying Admin Users"
    echo
    echo "    bash $(basename "${0}") --onboard-usernames  user1,user2,user3 \\"
    echo "                                  --offboard-usernames user4,user5,user6 \\"
    echo "                                  --customer-access-key-id [CUSTOMER_ACCESS_KEY_ID] \\"
    echo "                                  --customer-secret-access-key-id [CUSTOMER_SECRET_ACCESS_KEY_ID] "
    echo
    echo "Exit status:"
    echo "     0 If OK,"
    echo "     1 Invalid parameters"
    echo "     2 Required tools not installed"
    echo "     3 Authentication failure"
    echo "     4 Application failure"
    echo
}

# yq function to read key k in yaml file f and return its value, Log a warning if value is null
# Usage: read_yaml <file> <key>
yq_return_value() {
    local f="${1}"
    local k="${2}"
    local v
    # Throw error if file doesn't exist
    if [ ! -f "${f}" ]; then
        echo -e "${RED}Yaml File ${f} does not exist${DEFAULT}"
        echo
        exit 4
    fi
    v=$(yq eval ".${k}" "${f}")
    if [ -z "${v}" ]; then
        echo -e "${YELLOW}[Warning] : ${k} is not set in ${f}${DEFAULT}"
        echo
    fi
    echo "${v}"
}


# Set params
DEFAULT="\e[39m"
RED="\e[31m"
YELLOW="\e[33m"

onboard_usernames=""
offboard_usernames=""
customer_access_key_id=""
customer_secret_access_key_id=""
region=""
customer_short_hand_name=""
pdp_data_file=""
admin_flag=false

# Check for required parameters
if ! VALID_ARGS=$(getopt -o a:r:d:hx -l onboard-usernames:,offboard-usernames:,customer-access-key-id:,customer-secret-access-key-id:,region:,customer-short-hand-name:,data-file:,help,admin-flag -- "${@}" 2>/dev/null); then
    echo
    echo -e "${RED}Invalid Arguments${DEFAULT}"
    show_usage
    exit 1;
fi

# If eksctl is not installed, exit with error code 2
if ! command -v eksctl &>/dev/null; then
    echo
    echo -e "${RED}eksctl is not installed${DEFAULT}"
    exit 2;
fi
# If aws cli is not installed, exit with error code 2
if ! command -v aws &>/dev/null; then
    echo
    echo -e "${RED}aws cli is not installed${DEFAULT}"
    exit 2;
fi

# Set parameters
eval set -- "${VALID_ARGS}"

# Read arguments
while :
do
    case "${1}" in
        -a | --onboard-usernames)
            onboard_usernames="${2}"
            shift 2
            ;;
        -r | --offboard-usernames)
            offboard_usernames="${2}"
            shift 2
            ;;
        --customer-access-key-id)
            customer_access_key_id="${2}"
            shift 2
            ;;
        --customer-secret-access-key-id)
            customer_secret_access_key_id="${2}"
            shift 2
            ;;
        --region)
            region="${2}"
            shift 2
            ;;
        --customer-short-hand-name)
            customer_short_hand_name="${2}"
            shift 2
            ;;
        --data-file | -d)
            pdp_data_file="${2}"
            shift 2
            ;;
        --help | -h)
            show_usage
            exit 0
            ;;
        --admin-flag | -x)
            admin_flag=true
            ;;
        --)
            shift
            break
            ;;
        *)
            echo
            echo -e "${RED}Invalid Arguments${DEFAULT}"
            show_usage
            exit 1
            ;;
    esac
done

# Validate mandatory arguments customer access key
if [[ -z "${customer_access_key_id}" ]]; then
    echo
    echo -e "${RED}Please provide the customer access key id${DEFAULT}"
    show_usage
    exit 1
fi
# Validate mandatory arguments customer secret access key
if [[ -z "${customer_secret_access_key_id}" ]]; then
    echo
    echo -e "${RED}Please provide the customer secret access key id${DEFAULT}"
    show_usage
    exit 1
fi
# Validate mandatory arguments customer region
if [[ -z "${region}" ]]; then
    echo
    echo -e "${RED}Please provide the customer region${DEFAULT}"
    show_usage
    exit 1
fi
# Validate mandatory arguments customer short hand name
if [[ -z "${customer_short_hand_name}" ]]; then
    echo
    echo -e "${RED}Please provide the customer short hand name${DEFAULT}"
    show_usage
    exit 1
fi

# Throw error if both onboard usernames and offboard usernames are empty
if [[ -z "${onboard_usernames}" ]] && [[ -z "${offboard_usernames}" ]]; then
    echo
    echo -e "${RED}Please provide the onboard usernames or offboard usernames${DEFAULT}"
    show_usage
    exit 1
fi

# Set AWS account
aws configure set aws_access_key_id "${customer_access_key_id}"
aws configure set aws_secret_access_key "${customer_secret_access_key_id}"
aws configure set default.region "${region}"

# For each user create an iam account in aws
if [[ -n "${onboard_usernames}" ]]; then
    IFS=',' read -ra onboard_usernames_array <<< "${onboard_usernames}"
    for onboard_username in "${onboard_usernames_array[@]}"; do
        # Create user and retrieve arn
        user_arn=$(aws iam create-user --user-name "${onboard_username}" | jq -r '.User.Arn')

        echo "User ARN is ${user_arn}"

        # Create console password and silently exit
        password=$(openssl rand -base64 12)
        aws iam create-login-profile --user-name "${onboard_username}" --password-reset-required --password "${password}" > /dev/null 2>&1
        # Add Logging information to csv file
        echo "${onboard_username},${password}" >> "${onboard_username}_logging_info.csv"

        # Create SSM Document
        # Replace place holder in /templates/ssm-document-template.json and create temp file

        sed "s/<user_name>/${onboard_username}/g" ../templates/ssm-document-template.json > temp_ssm_document.json

        aws ssm create-document --content file://temp_ssm_document.json --name "${onboard_username}_choreo_pdp_bastion_ssm_doc" --document-type Session --document-format JSON > /dev/null 2>&1
        rm temp_ssm_document.json

        # Create user account in Bastion with home directory
        sudo useradd -m "${onboard_username}"

        environment_counter=0

        cp ../templates/ms-team-member-template.json temp-template.json

        while true
        do
            if [ -z "$(yq_return_value "${pdp_data_file}" "environments[${environment_counter}].name")" ] || [ "$(yq_return_value "${pdp_data_file}" "environments[${environment_counter}].name")" == "null" ]
            then
                break
            fi

            cluster_name=$(yq_return_value "${pdp_data_file}" "environments[${environment_counter}].cluster_name")

            # Get the cluster arn from the cluster name
            cluster_arn=$(aws eks describe-cluster --name "${cluster_name}" --region "${region}" | jq -r '.cluster.arn')

            # append the cluster arn to the fourth element of statements in temp-template.json using jq inplace
            jq --arg cluster_arn "${cluster_arn}" '.Statement[4].Resource += [$cluster_arn]' temp-template.json > temp.json
            rm temp-template.json
            mv temp.json temp-template.json

            aws eks update-kubeconfig --region "${region}" --name "${cluster_name}"

            # Add user to kubeconfig
            # Check if admin access is required
            if [[ "${admin_flag}" == false ]]; then
                eksctl create iamidentitymapping --cluster "${cluster_name}" --region="${region}" --arn "${user_arn}" --username "${onboard_username}" --group choreo-ms-group --no-duplicate-arns
            else
                eksctl create iamidentitymapping --cluster "${cluster_name}" --region="${region}" --arn "${user_arn}" --username "${onboard_username}" --group choreo-admin-group --no-duplicate-arns
            fi

            # append environment counter
            environment_counter=$((environment_counter+1))
        done

        # replace the placeholder <user_name> in temp-template.json with the onboard_username inplace
        sed -i "s/<user_name>/${onboard_username}/g" temp-template.json
        # replace the region in place
        sed -i "s/<region>/${region}/g" temp-template.json

        # Get the account id
        account_id=$(aws sts get-caller-identity | jq -r '.Account')
        # replace the account id in place
        sed -i "s/<account_id>/${account_id}/g" temp-template.json

        # get the vm id from the name
        bastion_instance_id=$(curl -s http://169.254.169.254/latest/meta-data/instance-id)
        # replace the vm id in place
        sed -i "s/<instance_id>/${bastion_instance_id}/g" temp-template.json

        # Create policy using json file and save arn
        policy_arn=$(aws iam create-policy --policy-name "${onboard_username}_choreo_pdp_policy" --policy-document file://temp-template.json | jq -r '.Policy.Arn')
        # remove temp file
        rm temp-template.json
        # Attach policy to user
        aws iam attach-user-policy --user-name "${onboard_username}" --policy-arn "${policy_arn}"

    done
fi

# For each unboard user
if [[ -n "${offboard_usernames}" ]]; then
    IFS=',' read -ra offboard_usernames_array <<< "${offboard_usernames}"
    for offboard_username in "${offboard_usernames_array[@]}"; do
        # Delete user and save arn
        user_arn=$(aws iam get-user --user-name "${offboard_username}" | jq -r '.User.Arn')

        echo "User ARN is ${user_arn}"

        aws iam delete-login-profile --user-name "${offboard_username}"
        # Delete user account in Bastion with home directory
        sudo userdel -r "${offboard_username}"

        # Delete SSM Document
        aws ssm delete-document --name "${offboard_username}_choreo_pdp_bastion_ssm_doc"

        # Get policy arn from name
        policy_arn=$(aws iam list-policies | jq -r --arg policy_name "${offboard_username}_choreo_pdp_policy" '.Policies[] | select(.PolicyName==$policy_name) | .Arn')

        # Detatch policy from user
        aws iam detach-user-policy --user-name "${offboard_username}" --policy-arn "${policy_arn}"


        environment_counter=0

        while true
        do
            if [ -z "$(yq_return_value "${pdp_data_file}" "environments[${environment_counter}].name")" ] || [ "$(yq_return_value "${pdp_data_file}" "environments[${environment_counter}].name")" == "null" ]
            then
                break
            fi

            cluster_name=$(yq_return_value "${pdp_data_file}" "environments[${environment_counter}].cluster_name")

            aws eks update-kubeconfig --region "${region}" --name "${cluster_name}"

            # Add user to kubeconfig
            eksctl delete iamidentitymapping --cluster  "${cluster_name}" --region="${region}" --arn "${user_arn}"


            # append environment counter
            environment_counter=$((environment_counter+1))

        done

        # Delete old versions if exist for the policy
        aws iam list-policy-versions --policy-arn "${policy_arn}" | jq -r '.Versions[].VersionId' | while read -r version; do aws iam delete-policy-version --policy-arn "${policy_arn}" --version-id "${version}"; done

        # Delete policy
        aws iam delete-policy --policy-arn "${policy_arn}"

        # Delete all access keys for a user
        aws iam list-access-keys --user-name "${offboard_username}" | jq -r '.AccessKeyMetadata[].AccessKeyId' | while read -r key; do aws iam delete-access-key --user-name "${offboard_username}" --access-key-id "${key}"; done

        # Delete user
        aws iam delete-user --user-name "${offboard_username}"

    done
fi
