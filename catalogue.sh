#!/bin/bash

RED='\e[31m'
GREEN='\e[32m'
YELLOW='\e[33m'
NC='\e[0m' # No Color (Reset)
USER=$(id -u)
LOGS_FOLDER="/tmp/shellscript"
LOGS_FILE="$LOGS_FOLDER/$0.log"
SCRIPT_DIR="$PWD"
MONGODB_HOST="mongodb.fiewin.fun"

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

curl -o /tmp/catalogue-v3.zip https://roboshop-artifacts.s3.amazonaws.com/catalogue-v3.zip
VALIDATE $? "Download catalogue code"

cd /app
VALIDATE $? "Moving to app directory"

sudo rm -rf *
VALIDATE $? "Clean the app directory"

unzip /tmp/catalogue-v3.zip &>>$LOGS_FILE
VALIDATE $? "Unzip code"

npm install &>>$LOGS_FILE
VALIDATE $? "Installing dependancies"

cp $SCRIPT_DIR/catalogue.service /etc/systemd/system/catalogue.service
VALIDATE $? "copying service file"

systemctl daemon-reload
VALIDATE $? "daemon-reload"

systemctl enable catalogue
VALIDATE $? "Enable catalogue"

systemctl start catalogue
VALIDATE $? "Start catalogue"

cp $SCRIPT_DIR/mongo.repo /etc/yum.repos.d/mongo.repo
dnf install mongodb-mongosh -y &>>$LOGS_FILE

INDEX=$(mongosh --host $MONGODB_HOST --quiet  --eval 'db.getMongo().getDBNames().indexOf("catalogue")')

if [ $INDEX -le 0 ]; then
    mongosh --host $MONGODB_HOST </app/db/master-data.js
    VALIDATE $? "Loading products"
else
    echo -e "Products already loaded ... $Y SKIPPING $N"
fi

systemctl restart catalogue
VALIDATE $? "Restarting catalogue"