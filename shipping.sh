#!/bin/bash

RED='\e[31m'
GREEN='\e[32m'
YELLOW='\e[33m'
NC='\e[0m' # No Color (Reset)
USER=$(id -u)
LOGS_FOLDER="/tmp/shellscript"
LOGS_FILE="$LOGS_FOLDER/$0.log"
SCRIPT_DIR="$PWD"
MYSQL_HOST="mysql.fiewin.fun"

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
dnf install maven -y &>>$LOGS_FILE
VALIDATE $? "Installing Maven"

id roboshop &>>$LOGS_FILE
if [ $? -ne 0 ]; then
    useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop &>>$LOGS_FILE
    VALIDATE $? "Create User"
else
    echo "user exist"
fi

mkdir -p /app
VALIDATE $? "Create app directory"

curl -L -o /tmp/shipping.zip https://roboshop-artifacts.s3.amazonaws.com/shipping-v3.zip 
VALIDATE $? "Download shipping code"

cd /app
VALIDATE $? "Moving to app directory"

sudo rm -rf *
VALIDATE $? "Clean the app directory"

unzip /tmp/shipping.zip &>>$LOGS_FILE
VALIDATE $? "Unzip code"

mvn clean package &>>$LOGS_FILE
VALIDATE $? "Installing dependancies"

mv target/shipping-1.0.jar shipping.jar 
VALIDATE $? "Rename Artifact"

cp $SCRIPT_DIR/shipping.service /etc/systemd/system/shipping.service
VALIDATE $? "copying service file"

systemctl daemon-reload
VALIDATE $? "daemon-reload"

systemctl enable shipping 
VALIDATE $? "Enable shipping"

systemctl start shipping 
VALIDATE $? "Start catalogueshipping"

dnf install mysql -y &>>$LOGS_FILE
VALIDATE $? "Install mysql-client"

echo "Enter Password:: "
read -s PASSWORD

mysql -h $MYSQL_HOST -uroot -p$PASSWORD -e 'use cities'

if [ $? -ne 0 ]; then
    mysql -h $MYSQL_HOST -uroot -p$PASSWORD < /app/db/schema.sql &>>$LOGS_FILE
    mysql -h $MYSQL_HOST -uroot -p$PASSWORD < /app/db/app-user.sql &>>$LOGS_FILE
    mysql -h $MYSQL_HOST -uroot -p$PASSWORD < /app/db/master-data.sql &>>$LOGS_FILE
    VALIDATE $? "Load Data"
else
    echo -e "data is already loaded ... $Y SKIPPING $N"
fi

systemctl restart shipping
VALIDATE $? "Restart Shipping"