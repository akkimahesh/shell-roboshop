#!/bin/bash

RED='\e[31m'
GREEN='\e[32m'
YELLOW='\e[33m'
NC='\e[0m' # No Color (Reset)
USER=$(id -u)
LOGS_FOLDER="/tmp/shellscript"
LOGS_FILE="$LOGS_FOLDER/$0.log"
SCRIPT_DIR="$PWD" #it print path of script.
MONGODB_HOST="user.fiewin.fun"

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
dnf module disable nodejs -y &>>$LOGS_FILE
VALIDATE $? "Disabling current nodejs version"

dnf module enable nodejs:18 -y &>>$LOGS_FILE
VALIDATE $? "Enabling 18 nodejs version"

dnf install nodejs -y &>>$LOGS_FILE
VALIDATE $? "Installing Nodejs"

id roboshop &>>$LOGS_FILE
if [ $? -ne 0 ]; then
    useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop &>>$LOGS_FILE
    VALIDATE $? "Create User"
else
    echo "user exist"
fi

mkdir -p /app
VALIDATE $? "Create app directory"

curl -L -o /tmp/cart-v3.zip https://roboshop-artifacts.s3.amazonaws.com/cart-v3.zip
VALIDATE $? "Download user code"

cd /app
VALIDATE $? "Moving to app directory"

sudo rm -rf *
VALIDATE $? "Clean the app directory"

unzip /tmp/cart-v3.zip &>>$LOGS_FILE
VALIDATE $? "Unzip code"

npm install &>>$LOGS_FILE
VALIDATE $? "Installing dependancies"

cp $SCRIPT_DIR/cart.service /etc/systemd/system/cart.service
VALIDATE $? "copying service file"

systemctl daemon-reload
VALIDATE $? "daemon-reload"

systemctl enable catalogue
VALIDATE $? "Enable cart"

systemctl start catalogue
VALIDATE $? "Start cart"