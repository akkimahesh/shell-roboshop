#!/bin/bash

RED='\e[31m'
GREEN='\e[32m'
YELLOW='\e[33m'
NC='\e[0m' # No Color (Reset)
USER=$(id -u)
LOGS_FOLDER="/tmp/shellscript"
LOGS_FILE="$LOGS_FOLDER/$0.log"

mkdir -p $LOGS_FOLDER

if [ $USER -ne 0 ]
then
    echo -e "please run this Script as a $RED root User $NC" | tee -a "$LOGS_FILE"
    exit 1
else
    echo -e "Perfect you're in  $GREEN Root user $NC" | tee -a "$LOGS_FILE"
fi

VALIDATE(){
    if [ $1 -ne 0  ]
    then
        echo -e "$2...$RED Failed $NC" | tee -a "$LOGS_FILE"
        exit 1
    else
        echo -e "$2...$GREEN Success $NC" | tee -a "$LOGS_FILE"
    fi
 }
done

cp mongo.repo /etc/yum.repos.d/mongo.repo
VALIDATE $? "Copying repo file"

dnf install mongodb-org -y
VALIDATE $? "Installing"

systemctl enable mongod
VALIDATE $? "enabling"

systemctl start mongod
VALIDATE $? "starting"

sed 's/127.0.0.1/0.0.0.0/g' /etc/mongod.conf
VALIDATE $? "file editing"

systemctl restart mongod
VALIDATE $? "restarting"