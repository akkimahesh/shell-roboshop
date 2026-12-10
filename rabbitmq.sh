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
cp rabbitmq.repo /etc/yum.repos.d/rabbitmq.repo
VALIDATE $? "Copying repo file"

dnf install rabbitmq-server -y &>>$LOGS_FILE
VALIDATE $? "Installing"

systemctl enable rabbitmq-server &>>$LOGS_FILE
systemctl start rabbitmq-server
VALIDATE $? "starting"

# RabbitMQ comes with a default username / password as guest/guest. But this user cannot be used to connect. Hence, we need to create one user for the application.

echo "Please enter PASSWORD :: "
read -s PASSWORD
rabbitmqctl add_user roboshop $PASSWORD
VALIDATE $? "Setup username and password"

rabbitmqctl set_permissions -p / roboshop ".*" ".*" ".*"
VALIDATE $? "Setup permissions"

# *:5672 means RabbitMQ is listening on port 5672 across all network interfaces (both IPv4 and IPv6) on your server.