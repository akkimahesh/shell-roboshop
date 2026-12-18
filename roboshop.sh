#!/bin/bash

SG_ID="sg-005c2a5e898e60e94"
AMI_ID="ami-0055977a6e828a4f4"
ZONAL_ID="Z04282862ZNRAIWFYIESN"
DOMAIN_NAME="fiewin.fun"

if [ $# -eq 0 ]; then
    echo "Usage: $0 <instance-name> [<instance-name> ...]"
    exit 1
fi

for instance in "$@"
do
    case "$instance" in
        catalogue|cart|user|rabbitmq)
            INSTANCE_TYPE="t2.small"
            ;;
        *)
            INSTANCE_TYPE="t3.micro"
            ;;
    esac

    echo "Creating $instance ($INSTANCE_TYPE)..."
    INSTANCE_ID=$(aws ec2 run-instances \
        --image-id "$AMI_ID" \
        --instance-type $INSTANCE_TYPE \
        --security-group-ids "$SG_ID" \
        --tag-specifications "ResourceType=instance,Tags=[{Key=Name,Value=$instance}]" \
        --query 'Instances[0].InstanceId' \
        --output text)

    echo "Instance created: $INSTANCE_ID"

    # Wait until instance is running
    aws ec2 wait instance-running --instance-ids "$INSTANCE_ID"

    if [ "$instance" = "frontend" ]; then
        IP=$(aws ec2 describe-instances \
            --instance-ids "$INSTANCE_ID" \
            --query 'Reservations[0].Instances[0].PublicIpAddress' \
            --output text)
        RECORD_NAME="$DOMAIN_NAME"
    else
        IP=$(aws ec2 describe-instances \
            --instance-ids "$INSTANCE_ID" \
            --query 'Reservations[0].Instances[0].PrivateIpAddress' \
            --output text)
        RECORD_NAME="$instance.$DOMAIN_NAME"
    fi

    if [ -z "$IP" ] || [ "$IP" = "None" ]; then
        echo "Error: Could not retrieve IP address for $instance ($INSTANCE_ID)" >&2
        exit 1
    fi

    echo "IP Address: $IP"
    echo "DNS Record: $RECORD_NAME"

    CHANGE_BATCH=$(cat <<EOF
{
    "Comment": "Update A record IP address",
    "Changes": [
        {
            "Action": "UPSERT",
            "ResourceRecordSet": {
                "Name": "$RECORD_NAME",
                "Type": "A",
                "TTL": 60,
                "ResourceRecords": [
                    {
                        "Value": "$IP"
                    }
                ]
            }
        }
    ]
}
EOF
)

    aws route53 change-resource-record-sets \
        --hosted-zone-id "$ZONAL_ID" \
        --change-batch "$CHANGE_BATCH"

    echo "Record updated for $instance"
done