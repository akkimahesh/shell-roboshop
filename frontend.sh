#!/bin/bash

RED='\e[31m'
GREEN='\e[32m'
YELLOW='\e[33m'
NC='\e[0m' # No Color (Reset)
USER=$(id -u)
LOGS_FOLDER="/tmp/shellscript"
LOGS_FILE="$LOGS_FOLDER/$0.log"
SCRIPT_DIR="$PWD" #it print path of script.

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

dnf module disable nginx -y &>>$LOGS_FILE
VALIDATE $? "Disabling nginx version"

dnf module enable nginx:1.24 -y &>>$LOGS_FILE
VALIDATE $? "Enabling nginx:1.24 version"

dnf install nginx -y &>>$LOGS_FILE
VALIDATE $? "Installing nginx"

systemctl enable nginx 
systemctl start nginx 
VALIDATE $? "start nginx"

rm -rf /usr/share/nginx/html/* 
VALIDATE $? "Removed default nginx page"

curl -o /tmp/frontend.zip https://roboshop-artifacts.s3.amazonaws.com/frontend-v3.zip
VALIDATE $? "Download frontend code"

cd /usr/share/nginx/html 
VALIDATE $? "Moving to app directory"

sudo rm -rf *
VALIDATE $? "Clean the app directory"

unzip /tmp/frontend.zip &>>$LOGS_FILE
VALIDATE $? "Unzip code"

rm -rf /etc/nginx/nginx.conf

cp $SCRIPT_DIR/nginx.conf /etc/nginx/nginx.conf
VALIDATE $? "copying nginx conf"

systemctl restart nginx 
VALIDATE $? "Start nginx"