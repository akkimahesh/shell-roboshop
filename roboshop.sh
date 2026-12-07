
#!/bin/bash

SG_ID="sg-005c2a5e898e60e94"
AMI_ID="ami-0055977a6e828a4f4"
ZONAL_ID="Z04282862ZNRAIWFYIESN"
DOMAIN_NAME="fiewin.fun"

for instance in "$@"
do
    INSTANCE_ID=$(aws ec2 run-instances \
        --image-id "$AMI_ID" \
        --instance-type t3.micro \
        --security-group-ids "$SG_ID" \
        --tag-specifications "ResourceType=instance,Tags=[{Key=Name,Value=$instance}]" \
        --query 'Instances[0].InstanceId' \
        --output text
    )

    echo "Instance created: $INSTANCE_ID"

    # Wait until instance is running
    aws ec2 wait instance-running --instance-ids "$INSTANCE_ID"

    if [ "$instance" == "frontend" ]; then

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

    echo "IP Address: $IP"
    echo "DNS Record: $RECORD_NAME"

        aws route53 change-resource-record-sets \
            --hosted-zone-id "$ZONAL_ID" \
            --change-batch {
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


    echo "Record updated for $instance"

done
