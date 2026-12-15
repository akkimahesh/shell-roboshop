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
dnf module disable redis -y &>>$LOGS_FILE
VALIDATE $? "Disable default redis"

dnf module enable redis:7 -y &>>$LOGS_FILE
VALIDATE $? "Enable redis 7 version"

dnf install redis -y &>>$LOGS_FILE
VALIDATE $? "Installing"

sed -i 's/127.0.0.1/0.0.0.0/g' /etc/redis/redis.conf
# sed -i '/TEXT_TO_BE_REPLACED/c\This line is removed by the admin.' /tmp/foo
sudo sed -i '/protected-mode/c\protected-mode no' /etc/redis/redis.conf #line replace 
VALIDATE $? "file editing"

systemctl enable redis
systemctl start redis
VALIDATE $? "starting"