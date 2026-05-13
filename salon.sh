#!/bin/bash

PSQL="psql -X --username=freecodecamp --dbname=salon --no-align --tuples-only -c "

echo -e "\n~~~~~ MY SALON ~~~~~\n"

SALON_MENU() {

  if [[ $1 ]]
  then
    echo -e "$1\n"
  else
    echo -e "Welcome to My Salon, how can I help you?\n"
  fi

  # GET AVAILABLE SERVICES & LIST
  AVAILABLE_SERVICES=$($PSQL "SELECT service_id, name FROM services ORDER BY service_id;")
  echo "$AVAILABLE_SERVICES" | while IFS="|" read SERVICE_ID SERVICE_NAME
  do
    echo "$SERVICE_ID) $SERVICE_NAME"
  done

  # READ SERVICE INPUT
  read SERVICE_ID_SELECTED

  # CHECK IF THAT'S A NUMBER
  if [[ -z $SERVICE_ID_SELECTED || ! $SERVICE_ID_SELECTED =~ ^[0-9]+$ ]]
  then
    SALON_MENU "Please, enter a valid option."
    return
  fi

  # CHECK IF SERVICE EXISTS
  SELECTED_SERVICE=$($PSQL "SELECT name FROM services WHERE service_id='$SERVICE_ID_SELECTED'")
  # IF NOT EXISTS
  if [[ -z $SELECTED_SERVICE ]]
  then
    SALON_MENU "I could not find that service. What would you like today?"
    return
  fi

  # GET CUSTOMER PHONE
  echo -e "\nWhat's your phone number?"
  read CUSTOMER_PHONE
  # CHECK IF CUSTOMER PHONE IS EMPTY OR HAVE/CONTAINS LETTER/s
  if [[ -z $CUSTOMER_PHONE || $CUSTOMER_PHONE =~ [a-zA-Z] ]]
  then
    SALON_MENU "Please, enter a valid phone."
    return
  fi
  
  # GET NAME IF PHONE ALREADY EXISTS
  CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone='$CUSTOMER_PHONE'")

  if [[ -z $CUSTOMER_NAME ]]
  then
    # CUSTOMER REGISTER
    echo -e "\nI don't have a record for that phone number, what's your name?"
    read CUSTOMER_NAME
    # IF CUSTOMER_NAME IS EMPTY OR HAVE/CONTAINS NUMBER/s
    if [[ -z $CUSTOMER_NAME ]]
    then
      SALON_MENU "Please, enter a valid name."
      return
    fi
    # INSERT NEW CUSTOMER
    INSERT_CUSTOMER_RESULT=$($PSQL "INSERT INTO customers(phone, name) VALUES('$CUSTOMER_PHONE', '$CUSTOMER_NAME')")
  fi

  #GET SERVICE TIME
  echo -e "\nWhat time would you like your $SELECTED_SERVICE, $CUSTOMER_NAME?"
  read SERVICE_TIME

  # GET CUSTOMER ID
  CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")

  # INSERT ALL APPOINTMENT INFO
  INSERT_APPOINTMENT_RESULT=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES('$CUSTOMER_ID', '$SERVICE_ID_SELECTED', '$SERVICE_TIME')")
  echo -e "\nI have put you down for a $SELECTED_SERVICE at $SERVICE_TIME, $CUSTOMER_NAME." 

}

SALON_MENU
