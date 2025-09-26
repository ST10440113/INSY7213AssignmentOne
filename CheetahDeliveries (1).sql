/*Creates the Customer table*/
CREATE TABLE CUSTOMER
(
customer_id number(10) not null primary key,
first_name varchar2(100)  not null,
surname varchar2(100)  not null,
address varchar2(100)  not null,
phone_num varchar2(100)  not null,
email varchar2(100)  not null
);

/*Creates the Driver table*/
CREATE TABLE DRIVER
(
driver_id number(10) not null primary key,
first_name varchar2(100)  not null,
surname varchar2(100)  not null,
driver_code varchar2(100)  not null,
phone_num varchar2(100)  not null,
address varchar2(100)  not null
);


/*Creates the Staff table*/
CREATE TABLE STAFF
(
staff_id number(10) not null primary key,
first_name varchar2(100)  not null,
surname varchar2(100)  not null,
position varchar2(100)  not null,
phone_num varchar2(100)  not null,
address varchar2(100)  not null,
email varchar2(100)  not null
);


/*Creates the Vehicle table*/
CREATE TABLE VEHICLE
(
vin_number varchar2(100) not null primary key,
vehicle_type varchar2(100)  not null,
mileage number(15)  not null,
colour varchar2(100)  not null,
manufacturer varchar2(100)  not null
);


/*Creates the Billing table*/
CREATE TABLE BILLING
(
bill_id number(10) not null primary key,
customer_id     number(10)      not null constraint fk_customer_id
            references CUSTOMER(customer_id),
staff_id     number(10)       not null constraint fk_staff_id
                 references STAFF(staff_id),
bill_date date  not null
);


/*Creates the Delivery_Items table*/
CREATE TABLE DELIVERY_ITEMS
(
delivery_item_id number(10) not null primary key,
description varchar2(100)  not null,
staff_id     number(10)       not null constraint fk_DeliveryItemStaff_id
                 references STAFF(staff_id) 
);



/*Creates the Driver_Deliveries table*/
CREATE TABLE DRIVER_DELIVERIES
(
driver_delivery_id number(10) not null primary key,
vin_number    varchar2(100)   not null constraint fk_vin_number 
              references VEHICLE(vin_number ),
driver_id     number(10)       not null constraint fk_driver_id
              references DRIVER(driver_id),
delivery_item_id     number(10)       not null constraint fk_delivery_item_id
              references DELIVERY_ITEMS(delivery_item_id)
);


/*Creates the user: John and sets him to be identified by the password: Johnch2024*/
CREATE USER John IDENTIFIED BY Johnch2024;


/*Grants the privilege to John to able to select from tables that are owned by any user */
GRANT SELECT ANY TABLE TO John;


/*Creates the user: Hannah and sets her to be identified by the password: Hannahch2024*/
CREATE USER Hannah IDENTIFIED BY Hannahch2024;


/*Grants the privilege to Hannah to able to insert new data into tables that are owned by any user */
GRANT INSERT ANY TABLE TO Hannah;


/*Shows all users and their privileges */
SELECT GRANTEE,PRIVILEGE FROM DBA_SYS_PRIVS;


/*Shows vehicle with a mileage less than 80,000 miles */
SELECT DRIVER.first_name ||' '|| DRIVER.surname AS DRIVER_NAME,
DRIVER.driver_code,
VEHICLE.vin_number,
VEHICLE.mileage
FROM ((DRIVER_DELIVERIES     
INNER JOIN DRIVER ON DRIVER_DELIVERIES.driver_id = DRIVER.driver_id)
INNER JOIN VEHICLE ON DRIVER_DELIVERIES.vin_number = VEHICLE.vin_number)
WHERE mileage < 80000;

/*Shows staff member with most deliveries */
set serveroutput on
DECLARE 
staffMember_notFound_exception EXCEPTION;
CURSOR DeliveryItemCursor
IS     SELECT delivery_item_id, COUNT(delivery_item_id) AS DeliveryItemCount 
       FROM DRIVER_DELIVERIES
       GROUP BY delivery_item_id
       ORDER BY DeliveryItemCount DESC
       FETCH FIRST 1 ROWS ONLY;
       
CURSOR StaffCursor
IS       
    SELECT DELIVERY_ITEMS.delivery_item_id, STAFF.staff_id, STAFF.first_name, STAFF.surname 
    FROM (DELIVERY_ITEMS
    INNER JOIN STAFF ON DELIVERY_ITEMS.staff_id = STAFF.staff_id);
           
rec1 DeliveryItemCursor %ROWTYPE;
rec2 StaffCursor %ROWTYPE;

BEGIN
FOR rec1 IN DeliveryItemCursor LOOP
FOR rec2 IN StaffCursor LOOP
        IF rec2.delivery_item_id = rec1.delivery_item_id THEN
        DBMS_OUTPUT.PUT_LINE(' Staff ID: ' || rec2.staff_id );
        DBMS_OUTPUT.PUT_LINE(' First Name: ' || rec2.first_name);
        DBMS_OUTPUT.PUT_LINE(' Last Name: ' || rec2.surname);
        DBMS_OUTPUT.PUT_LINE(' Deliveries Processed: ' || rec1.DeliveryItemCount);  
        END IF;
        END LOOP;
        END LOOP;
 EXCEPTION
 WHEN staffMember_notFound_exception THEN
 DBMS_OUTPUT.PUT_LINE('Staff member could not be found or does not exist');
END;



/*Shows staff member with most deliveries as a view, named StaffMember_WithMostDeliveriesProcessed  */
CREATE VIEW StaffMember_WithMostDeliveriesProcessed  AS
/*Gets needed information from their tables and uses COUNT, to count the amount of records in DRIVER_DELIVERIES according to their IDs  */
SELECT  STAFF.staff_id, STAFF.first_name, STAFF.surname, COUNT(DRIVER_DELIVERIES.delivery_item_id) AS DeliveryItemCount   
       FROM DRIVER_DELIVERIES
       /*This joins two tables to basically check for a matching delivery_item_id between the DRIVER_DELIVERIES table and the DELIVERY_ITEMS table */
       INNER JOIN DELIVERY_ITEMS ON DRIVER_DELIVERIES.delivery_item_id =  DELIVERY_ITEMS.delivery_item_id
        /*This joins two tables to basically check for a matching staff_id between the DELIVERY_ITEMS table and the STAFF table */
       INNER JOIN STAFF ON  DELIVERY_ITEMS.staff_id = STAFF.staff_id
     /*This groups all the rows with the same staff ID, staff first name and staff surname*/      
       GROUP BY STAFF.staff_id, STAFF.first_name, STAFF.surname
/*This shows how the output will be ordered or laid out, according to the amount of times a each record shows up according to it's ID, but in descending order */
       ORDER BY DeliveryItemCount DESC
/*This will get and display only the first row of data returned */       
       FETCH FIRST 1 ROWS ONLY;



/*Calls View */  
SELECT * FROM StaffMember_WithMostDeliveriesProcessed;


/*Implicit Cursor example*/ 
BEGIN
    DELETE FROM VEHICLE 
    WHERE vin_number = '1ZA0000000000';
    IF SQL%FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Vehicle deleted');        
    ELSIF SQL%NOTFOUND THEN
        DBMS_OUTPUT.PUT_LINE('Vehicle does not exist');
    END IF;
    END;




/*Explicit Cursor example*/ 
DECLARE

CURSOR driverDetails IS SELECT first_name,surname,driver_code,phone_num,address  FROM DRIVER;
cursor_first_name varchar2(100);
cursor_surname varchar2(100);
cursor_driver_code varchar2(100);
cursor_phone_num varchar2(100);
cursor_address varchar2(100);

BEGIN
OPEN driverDetails;
LOOP
FETCH driverDetails INTO cursor_first_name, cursor_surname, cursor_driver_code, cursor_phone_num, cursor_address;
EXIT WHEN driverDetails%NOTFOUND;
DBMS_OUTPUT.PUT_LINE('First Name: ' || cursor_first_name);
DBMS_OUTPUT.PUT_LINE('Surname: ' || cursor_surname);
DBMS_OUTPUT.PUT_LINE('Driver Code: ' || cursor_driver_code);
DBMS_OUTPUT.PUT_LINE('Phone Number: ' || cursor_phone_num);
DBMS_OUTPUT.PUT_LINE('Address: ' || cursor_address);
DBMS_OUTPUT.PUT_LINE('');
END LOOP;
CLOSE driverDetails;
END;


SELECT * FROM DRIVER;

/*Sequence to insert a new driver*/
CREATE SEQUENCE driverSequence
START WITH 81016
INCREMENT BY 1
MINVALUE 81016
MAXVALUE 100000
CYCLE;
INSERT INTO DRIVER (driver_id, first_name, surname, driver_code, phone_num, address  )
VALUES (driverSequence.NEXTVAL , 'Alexandria ', 'Bailey','AB12', '123123123', '23 Yorkshire lane'); 




















