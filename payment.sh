#!/bin/bash

RED='\e[31m'
GREEN='\e[32m'
YELLOW='\e[33m'
NC='\e[0m' # No Color (Reset)
USER=$(id -u)
LOGS_FOLDER="/tmp/shellscript"
LOGS_FILE="$LOGS_FOLDER/$0.log"
SCRIPT_DIR="$PWD"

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

dnf install python3 gcc python3-devel -y &>>$LOGS_FILE
VALIDATE $? "Installing Pyhton"

id roboshop &>>$LOGS_FILE
if [ $? -ne 0 ]; then
    useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop &>>$LOGS_FILE
    VALIDATE $? "Create User"
else
    echo "user exist"
fi

mkdir -p /app
VALIDATE $? "Create app directory"

curl -L -o /tmp/payment.zip https://roboshop-artifacts.s3.amazonaws.com/payment-v3.zip 
VALIDATE $? "Download user code"

cd /app
VALIDATE $? "Moving to app directory"

sudo rm -rf *
VALIDATE $? "Clean the app directory"

unzip /tmp/payment.zip &>>$LOGS_FILE
VALIDATE $? "Unzip code"

go mod init dispatch &>>$LOGS_FILE
go get &>>$LOGS_FILE
go build &>>$LOGS_FILE
VALIDATE $? "Installing dependancies"

cp $SCRIPT_DIR/payment.service /etc/systemd/system/payment.service
VALIDATE $? "copying service file"

systemctl daemon-reload
VALIDATE $? "daemon-reload"

systemctl enable payment
VALIDATE $? "Enable payment"

systemctl start payment 
VALIDATE $? "Start payment"