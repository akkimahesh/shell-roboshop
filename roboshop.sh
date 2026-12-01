#!/bin/bash

SG_ID="sg-005c2a5e898e60e94"
AMI_ID="ami-0055977a6e828a4f4"

aws ec2 run-instances \
 --image-id $AMI_ID \
 --count 1 \
 --instance-type t3.micro \
 --security-group-ids $SG_ID \
 --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=roboshop}]'