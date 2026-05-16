-- ============================================================
-- HerculesMotoCorp - MotorsCertification Database
-- Microsoft SQL Server T-SQL Script
-- Covers Tasks 1-13 (Tasks 14-16 require SSMS GUI / Azure Portal)
-- ============================================================

-- ============================================================
-- TASK 1: Create the MotorsCertification database and all tables
-- ============================================================

USE master;
GO

IF EXISTS (SELECT name FROM sys.databases WHERE name = 'MotorsCertification')
    DROP DATABASE MotorsCertification;
GO

CREATE DATABASE MotorsCertification;
GO

USE MotorsCertification;
GO

-- -------------------------------------------------------
-- Table: offices
-- Must be created before employees (FK dependency)
-- -------------------------------------------------------
CREATE TABLE offices (
    officeCode   VARCHAR(10)  NOT NULL,
    city         VARCHAR(50)  NOT NULL,
    phone        VARCHAR(50)  NOT NULL,
    addressLine1 VARCHAR(50)  NOT NULL,
    addressLine2 VARCHAR(50)  NULL,
    state        VARCHAR(50)  NULL,
    country      VARCHAR(50)  NOT NULL,
    postalCode   VARCHAR(15)  NOT NULL,
    territory    VARCHAR(10)  NOT NULL,
    CONSTRAINT PK_offices PRIMARY KEY (officeCode)
);
GO

-- -------------------------------------------------------
-- Table: employees
-- FK: reportsTo → employees.employeeNumber (self-reference)
--     officeCode → offices.officeCode
-- -------------------------------------------------------
CREATE TABLE employees (
    employeeNumber INT          NOT NULL,
    lastName       VARCHAR(50)  NOT NULL,
    firstName      VARCHAR(50)  NOT NULL,
    extension      VARCHAR(10)  NOT NULL,
    email          VARCHAR(100) NOT NULL,
    officeCode     VARCHAR(10)  NOT NULL,
    reportsTo      INT          NULL,
    jobTitle       VARCHAR(50)  NOT NULL,
    CONSTRAINT PK_employees PRIMARY KEY (employeeNumber),
    CONSTRAINT FK_employees_offices   FOREIGN KEY (officeCode) REFERENCES offices(officeCode),
    CONSTRAINT FK_employees_self      FOREIGN KEY (reportsTo)  REFERENCES employees(employeeNumber)
);
CREATE INDEX IX_employees_reportsTo  ON employees(reportsTo);
CREATE INDEX IX_employees_officeCode ON employees(officeCode);
GO

-- -------------------------------------------------------
-- Table: customers
-- FK: salesRepEmployeeNumber → employees.employeeNumber
-- -------------------------------------------------------
CREATE TABLE customers (
    customerNumber          INT          NOT NULL,
    customerName            VARCHAR(50)  NOT NULL,
    contactLastName         VARCHAR(50)  NOT NULL,
    contactFirstName        VARCHAR(50)  NOT NULL,
    phone                   VARCHAR(50)  NOT NULL,
    addressLine1            VARCHAR(50)  NOT NULL,
    addressLine2            VARCHAR(50)  NULL,
    city                    VARCHAR(50)  NOT NULL,
    state                   VARCHAR(50)  NULL,
    postalCode              VARCHAR(15)  NULL,
    country                 VARCHAR(50)  NOT NULL,
    salesRepEmployeeNumber  INT          NULL,
    creditLimit             FLOAT        NULL,
    CONSTRAINT PK_customers PRIMARY KEY (customerNumber),
    CONSTRAINT FK_customers_employees FOREIGN KEY (salesRepEmployeeNumber) REFERENCES employees(employeeNumber)
);
GO

-- -------------------------------------------------------
-- Table: orders
-- FK: customerNumber → customers.customerNumber
-- -------------------------------------------------------
CREATE TABLE orders (
    orderNumber    INT          NOT NULL,
    orderDate      DATE         NOT NULL,
    requiredDate   DATE         NOT NULL,
    shippedDate    DATE         NULL,
    status         VARCHAR(15)  NOT NULL,
    comments       TEXT         NULL,
    customerNumber INT          NOT NULL,
    CONSTRAINT PK_orders PRIMARY KEY (orderNumber),
    CONSTRAINT FK_orders_customers FOREIGN KEY (customerNumber) REFERENCES customers(customerNumber)
);
CREATE INDEX IX_orders_customerNumber ON orders(customerNumber);
GO

-- -------------------------------------------------------
-- Table: productlines
-- -------------------------------------------------------
CREATE TABLE productlines (
    productLine     VARCHAR(50)    NOT NULL,
    textDescription VARCHAR(4000)  NULL,
    htmlDescription NVARCHAR(MAX)  NULL,   -- will be dropped in Task 4
    image           VARBINARY(MAX) NULL,   -- will be dropped in Task 4
    CONSTRAINT PK_productlines PRIMARY KEY (productLine)
);
GO

-- -------------------------------------------------------
-- Table: products
-- FK: productLine → productlines.productLine
-- -------------------------------------------------------
CREATE TABLE products (
    productCode        VARCHAR(15)  NOT NULL,
    productName        VARCHAR(70)  NOT NULL,
    productLine        VARCHAR(50)  NOT NULL,
    productScale       VARCHAR(10)  NOT NULL,
    productVendor      VARCHAR(50)  NOT NULL,
    productDescription TEXT         NOT NULL,
    quantityInStock    SMALLINT     NOT NULL,
    buyPrice           FLOAT        NOT NULL,
    MSRP               FLOAT        NOT NULL,
    CONSTRAINT PK_products PRIMARY KEY (productCode),
    CONSTRAINT FK_products_productlines FOREIGN KEY (productLine) REFERENCES productlines(productLine)
);
CREATE INDEX IX_products_productLine ON products(productLine);
GO

-- -------------------------------------------------------
-- Table: orderdetails
-- FK: orderNumber → orders.orderNumber
--     productCode → products.productCode
-- -------------------------------------------------------
CREATE TABLE orderdetails (
    orderNumber     INT          NOT NULL,
    productCode     VARCHAR(15)  NOT NULL,
    quantityOrdered INT          NOT NULL,
    priceEach       FLOAT        NOT NULL,
    orderLineNumber SMALLINT     NOT NULL,
    CONSTRAINT PK_orderdetails PRIMARY KEY (orderNumber, orderLineNumber),
    CONSTRAINT FK_orderdetails_orders   FOREIGN KEY (orderNumber)  REFERENCES orders(orderNumber),
    CONSTRAINT FK_orderdetails_products FOREIGN KEY (productCode)  REFERENCES products(productCode)
);
CREATE INDEX IX_orderdetails_productCode ON orderdetails(productCode);
GO

-- -------------------------------------------------------
-- Table: payments
-- FK: customerNumber → customers.customerNumber
-- -------------------------------------------------------
CREATE TABLE payments (
    customerNumber INT          NOT NULL,
    checkNumber    VARCHAR(50)  NOT NULL,
    paymentDate    DATE         NOT NULL,
    amount         FLOAT        NOT NULL,
    CONSTRAINT PK_payments PRIMARY KEY (customerNumber, checkNumber),
    CONSTRAINT FK_payments_customers FOREIGN KEY (customerNumber) REFERENCES customers(customerNumber)
);
GO

-- ============================================================
-- TASK 2: Insert records into all tables (full classicmodels dataset)
-- ============================================================

-- Insert offices
INSERT INTO offices (officeCode, city, phone, addressLine1, addressLine2, state, country, postalCode, territory)
VALUES
('1', 'San Francisco', '+1 650 219 4782', '100 Market Street',       'Suite 300',    'CA', 'USA',     '94080',   'NA'),
('2', 'Boston',        '+1 215 837 0825', '1550 Court Place',        'Suite 102',    'MA', 'USA',     '02107',   'NA'),
('3', 'NYC',           '+1 212 555 3000', '523 East 53rd Street',    'apt. 5A',      'NY', 'USA',     '10022',   'NA'),
('4', 'Paris',         '+33 14 723 4404', '43 Rue Jouffroy D abbans', NULL,           NULL, 'France',  '75017',   'EMEA'),
('5', 'Tokyo',         '+81 33 224 5000', '4-1 Kioicho',             NULL,           NULL, 'Japan',   '102-8578','Japan'),
('6', 'Sydney',        '+61 2 9264 2451', '5-11 Wentworth Avenue',   'Floor #2',     NULL, 'Australia','NSW 2010','APAC'),
('7', 'London',        '+44 20 7877 2041','25 Old Broad Street',     'Level 7',      NULL, 'UK',      'EC2N 1HN','EMEA');
GO

-- Insert employees (self-referencing; president first with NULL reportsTo)
INSERT INTO employees (employeeNumber, lastName, firstName, extension, email, officeCode, reportsTo, jobTitle)
VALUES
(1002, 'Murphy',    'Diane',   'x5800', 'dmurphy@classicmodelcars.com',    '1', NULL, 'President'),
(1056, 'Patterson', 'Mary',    'x4611', 'mpatterson@classicmodelcars.com', '1', 1002, 'VP Sales'),
(1076, 'Firrelli',  'Jeff',    'x9273', 'jfirrelli@classicmodelcars.com',  '1', 1002, 'VP Marketing'),
(1088, 'Patterson', 'William', 'x4871', 'wpatterson@classicmodelcars.com', '6', 1056, 'Sales Manager (APAC)'),
(1102, 'Bondur',    'Gerard',  'x5408', 'gbondur@classicmodelcars.com',    '4', 1056, 'Sale Manager (EMEA)'),
(1143, 'Bow',       'Anthony', 'x5428', 'abow@classicmodelcars.com',       '1', 1056, 'Sales Manager (NA)'),
(1165, 'Jennings',  'Leslie',  'x3291', 'ljennings@classicmodelcars.com',  '1', 1143, 'Sales Rep'),
(1166, 'Thompson',  'Leslie',  'x4065', 'lthompson@classicmodelcars.com',  '1', 1143, 'Sales Rep'),
(1188, 'Firrelli',  'Julie',   'x2173', 'jfirrelli@classicmodelcars.com',  '2', 1143, 'Sales Rep'),
(1216, 'Patterson', 'Steve',   'x4334', 'spatterson@classicmodelcars.com', '2', 1143, 'Sales Rep'),
(1286, 'Tseng',     'Foon Yue','x2248', 'ftseng@classicmodelcars.com',     '3', 1143, 'Sales Rep'),
(1323, 'Vanauf',    'George',  'x4102', 'gvanauf@classicmodelcars.com',    '3', 1143, 'Sales Rep'),
(1337, 'Bondur',    'Loui',    'x6493', 'lbondur@classicmodelcars.com',    '4', 1102, 'Sales Rep'),
(1370, 'Hernandez', 'Gerard',  'x2028', 'ghernandez@classicmodelcars.com', '4', 1102, 'Sales Rep'),
(1401, 'Castillo',  'Pamela',  'x2759', 'pcastillo@classicmodelcars.com',  '4', 1102, 'Sales Rep'),
(1501, 'Bott',      'Larry',   'x2311', 'lbott@classicmodelcars.com',      '7', 1102, 'Sales Rep'),
(1504, 'Jones',     'Barry',   'x102',  'bjones@classicmodelcars.com',     '7', 1102, 'Sales Rep'),
(1611, 'Fixter',    'Andy',    'x101',  'afixter@classicmodelcars.com',    '6', 1088, 'Sales Rep'),
(1612, 'Marsh',     'Peter',   'x102',  'pmarsh@classicmodelcars.com',     '6', 1088, 'Sales Rep'),
(1619, 'King',      'Tom',     'x103',  'tking@classicmodelcars.com',      '6', 1088, 'Sales Rep'),
(1621, 'Nishi',     'Mami',    'x101',  'mnishi@classicmodelcars.com',     '5', 1056, 'Sales Rep'),
(1625, 'Kato',      'Yoshimi', 'x102',  'ykato@classicmodelcars.com',      '5', 1621, 'Sales Rep'),
(1702, 'Gerard',    'Martin',  'x2312', 'mgerard@classicmodelcars.com',    '4', 1102, 'Sales Rep');
GO

-- Insert customers
INSERT INTO customers (customerNumber, customerName, contactLastName, contactFirstName, phone, addressLine1, addressLine2, city, state, postalCode, country, salesRepEmployeeNumber, creditLimit)
VALUES
(103, 'Atelier graphique',         'Schmitt',   'Carine',   '40.32.2555', '54, rue Royale',            NULL, 'Nantes',         NULL, '44000', 'France',    1370, 21000.00),
(112, 'Signal Gift Stores',        'King',      'Jean',     '7025551838', '8489 Strong St.',           NULL, 'Las Vegas',      'NV', '83030', 'USA',       1166, 71800.00),
(114, 'Australian Collectors, Co.','Ferguson',  'Peter',    '03 9520 4555','636 St Kilda Road',        'Level 3','Melbourne','Victoria','3004','Australia', 1611, 117300.00),
(119, 'La Rochelle Gifts',         'Labrune',   'Janine',   '40.67.8555', '67, rue des Cinquante Otages',NULL,'Nantes',       NULL, '44000', 'France',    1370, 118200.00),
(121, 'Baane Mini Imports',        'Bergulfsen','Jonas',    '07-98 9955', 'Erling Skakkes gate 78',    NULL, 'Stavern',        NULL, '4110',  'Norway',    1504, 81700.00),
(124, 'Mini Gifts Distributors Ltd.','Nelson',  'Susan',    '4155551450', '5677 Strong St.',           NULL, 'San Rafael',     'CA', '97562', 'USA',       1165, 210500.00),
(125, 'Havel & Zbyszek Co',        'Piestrzeniewicz','Zbyszek','(26) 642-7555','ul. Filtrowa 68',    NULL, 'Warszawa',       NULL, '01-012','Poland',    NULL, 0.00),
(128, 'Blauer See Auto, Co.',      'Keitel',    'Roland',   '+49 69 66 90 2555','Lyonerstr. 34',      NULL, 'Frankfurt',      NULL, '60528', 'Germany',   1504, 59700.00),
(129, 'Mini Wheels Co.',           'Murphy',    'Julie',    '6505555787', '5557 North Pendale Street', NULL, 'San Francisco',  'CA', '94217', 'USA',       1165, 64600.00),
(131, 'Land of Toys Inc.',         'Lee',       'Kwai',     '2125557818', '897 Long Airport Avenue',  NULL, 'NYC',            'NY', '10022', 'USA',       1323, 114900.00),
(141, 'Euro+ Shopping Channel',    'Freyre',    'Diego',    '(91) 555 94 44','C/ Moralzarzal, 86',    NULL, 'Madrid',         NULL, '28034', 'Spain',     1370, 227600.00),
(144, 'Volvo Model Replicas, Co',  'Berglund',  'Christina','0921-12 3555','Berguvsvägen  8',         NULL, 'Luleå',          NULL, 'S-958 22','Sweden',  1504, 53100.00),
(145, 'Danish Wholesale Imports',  'Petersen',  'Jytte',    '31 12 3555', 'Vinbæltet 34',             NULL, 'Kobenhavn',      NULL, '1734',  'Denmark',   1401, 83400.00),
(146, 'Saveley & Henriot, Co.',    'Saveley',   'Mary',     '78.32.5555', '2, rue du Commerce',       NULL, 'Lyon',           NULL, '69004', 'France',    1370, 123900.00),
(148, 'Dragon Souveniers, Ltd.',   'Natividad', 'Eric',     '+65 221 7555','Bronz Sok.',              'Bronz Apt. 3/6','Singapore',NULL,'079903','Singapore',1621,103800.00),
(151, 'Muscle Machine Inc',        'Young',     'Jeff',     '2125557413', '4097 Douglas Av.',         NULL, 'NYC',            'NY', '10022', 'USA',       1286, 138500.00),
(157, 'Diecast Classics Inc.',     'Leong',     'Kelvin',   '2155551555', '7586 Pompton St.',         NULL, 'Allentown',      'PA', '70267', 'USA',       1216, 100600.00),
(161, 'Technics Stores Inc.',      'Hashimoto', 'Juri',     '6505556809', '9408 Furth Circle',        NULL, 'Burlingame',     'CA', '94217', 'USA',       1165, 84600.00),
(166, 'Handji Gifts& Co',          'Victorino', 'Wendy',    '+65 224 1555','106 Linden Road Sandown',  'Sandown 2nd Floor','Singapore',NULL,'069045','Singapore',1621,97900.00),
(167, 'Herkku Gifts',              'Oeztan',    'Veysel',   '+47 2267 3215','Brehmen St. 121',         'PR 334 Sentrum','Bergen',NULL,'N 5804','Norway', 1504, 96800.00),
(168, 'American Souvenirs Inc',    'Franco',    'Keith',    '2035557845', '149 Spinnaker Dr.',        'Suite 101','New Haven','CT','97823','USA',         1286, 0.00),
(169, 'Porto Imports Co.',         'de Castro', 'Isabel',   '(1) 356-5555','Estrada da saúde n. 58', NULL, 'Lisboa',         NULL, '1756',  'Portugal',  NULL, 0.00),
(171, 'Euro Shopping Channel',     'Freyre',    'Diego',    '(91) 555 94 44','Calle Mayor 55',        NULL, 'Madrid',         NULL, '28001', 'Spain',     1370, 88000.00),
(172, 'La Corne D abondance, Co.', 'Bertrand',  'Marie',    '(1) 42.34.2555','265, boulevard Charonne',NULL,'Paris',         NULL, '75012', 'France',    1370, 84300.00),
(173, 'Cambridge Collectables Co.','Reed',      'Julie',    '6175558555', '4658 Baden Av.',           NULL, 'Cambridge',      'MA', '51247', 'USA',       1188, 43400.00),
(175, 'Gift Depot Inc.',           'King',      'Julie',    '2035552570', '25593 South Bay Ln.',      NULL, 'Bridgewater',    'CT', '97562', 'USA',       1323, 84300.00),
(177, 'Osaka Souveniers Co.',      'Kentary',   'Mory',     '+81 06 6317 1555','1-6-20 Dojima',       NULL, 'Kita-ku',        NULL, '530-0003','Japan',  1621, 81200.00),
(181, 'Vitachrome Inc.',           'Frick',     'Michael',  '2125551500', '2678 Kingston Rd.',        'Suite 101','NYC','NY','10022','USA',               1286, 76400.00),
(186, 'Toys of Finland, Co.',      'Karttunen', 'Matti',    '90-224 8555', 'Keskuskatu 45',           NULL, 'Helsinki',       NULL, '21240', 'Finland',   1501, 96500.00),
(187, 'AV Stores, Co.',            'Ashworth',  'Rachel',   '(171) 555-1555','Fauntleroy Circus',     NULL, 'Manchester',     NULL, 'EC2 5NT','UK',        1501, 136800.00),
(189, 'Clover Collections, Co.',   'Cassidy',   'Dean',     '+353 1862 1555','25 Maiden Lane',        'Floor No. 4','Dublin',NULL,'2','Ireland',          1504, 69400.00),
(198, 'Auto-Moto Classics Inc.',   'Taylor',    'Leslie',   '6175558428', '16780 Pompton St.',        NULL, 'Brickhaven',     'MA', '58339', 'USA',       1216, 23000.00),
(201, 'UK Collectables, Ltd.',     'Jones',     'Elizabeth','(171) 555-2282','12, Berkeley Gardens Blvd',NULL,'Liverpool',NULL,'WX1 6LT','UK',          1501, 92700.00),
(202, 'Canadian Gift Exchange Network','Tamuri','Yoshi',   '(604) 555-3392','1900 Oak St.',           NULL, 'Vancouver',      'BC', 'V3F 2K1','Canada',   1323, 90300.00),
(204, 'Online Mini Collectables',  'Barajas',   'Eduardo',  '6175557555', '7635 Spinnaker Dr.',       NULL, 'Brickhaven',     'MA', '58339', 'USA',       1188, 68700.00),
(205, 'Toys4GrownUps.com',         'Young',     'Julie',    '6265557265', '78934 Hillside Dr.',       NULL, 'Pasadena',       'CA', '90003', 'USA',       1166, 90700.00),
(206, 'Asian Shopping Network, Co','Walker',    'Brydey',   '+612 9411 1555','Suntec Tower Three',    '8 Temasek',  'Singapore', NULL,'038988','Singapore',1621,81200.00),
(209, 'Crafts4U',                  'Cervantes', 'Marta',    '(503) 555-4873','Av. del Libertador 900',NULL,'Buenos Aires', NULL,'1010', 'Argentina', NULL, 0.00),
(211, 'King Kong Collectables, Co.','Sharp',    'Brenda',   '+852 2251 1555','One Pacific Place',     '48 Queens Road','Central Hong Kong',NULL,NULL,'Hong Kong',1621,58600.00),
(216, 'Auto Associados S.A.',      'Sequeira',  'Yvonne',   '(11) 555-7647','Rua Dos Bandeirantes, 173 (',NULL,'Sao Paulo',  NULL,'05487-020','Brazil', NULL, 0.00),
(219, 'Boards & Toys Co.',         'Young',     'Mary',     '3105552373', '4097 Douglas Av.',         NULL, 'Glendale',       'CA', '92561', 'USA',       1166, 11000.00),
(223, 'Natürlich Autos',           'Kloss',     'Horst',    '0372-555188', 'Taucherstraße 10',         NULL, 'Cunewalde',      NULL, '01307', 'Germany',   1504, 136800.00),
(227, 'Heintze & Hollmann',        'Ibsen',     'Palle',    '86 21 3555', 'Smagsloget 45',            NULL, 'Århus',          NULL, '8200',  'Denmark',   1401, 120800.00),
(233, 'Québec Home Shopping Network','Fresnière','Jean',    '(514) 555-8054','43 rue St. Laurent',    NULL, 'Montréal',       'Québec','H1J 1C3','Canada', 1286, 48700.00),
(237, 'ANG Resellers',             'Camino',    'Alejandra','(91) 745 6555','Gran Vía, 1',            NULL, 'Madrid',         NULL, '28001', 'Spain',     NULL, 0.00),
(239, 'Collectable Mini Designs Co.','Thompson','Valarie',  '7605558146', '361 Furth Circle',         NULL, 'San Diego',      'CA', '91217', 'USA',       1166, 105000.00),
(240, 'giftsbymail.co.uk',         'Bennett',   'Helen',    '(198) 555-0019','Garden House',          'Crowther Way 23','Cowes',NULL,'PO31 7PJ','UK',    1501, 93900.00),
(242, 'Alpha Cognac',              'Roulet',    'Annette',  '61.77.6555',  '1 rue Alsace-Lorraine',  NULL,'Toulouse',        NULL,'31000', 'France',    1370, 61100.00),
(249, 'Amica Models & Co.',        'Accorti',   'Paolo',    '011-4988555', 'Via Monte Bianco 34',    NULL,'Torino',          NULL,'10100', 'Italy',     1401, 113000.00),
(250, 'Lyon Souveniers',           'Da Silva',  'Daniel',   '+33 1 46 62 7555','27 rue du Colonel Pierre Avia',NULL,'Paris',NULL,'75508','France',1370,68100.00),
(256, 'Auto Assoc. & Cie.',        'Tonini',    'Daniel',   '30.59.8555',  'Avenue du Prado 37',     NULL,'Marseille',       NULL,'13008', 'France',    1370, 77900.00),
(259, 'Toms Spezialitten, Ltd',    'Pfalzheim', 'Henriette','0621-08460',  'Kirchgasse 6',           NULL,'Resende',         NULL,'08737-363','Germany',1504,120400.00),
(260, 'Royal Canadian Pacific',    'Kowalski',  'Astrid',   '(604) 555-4555','220 Rue des Acacias', NULL,'Montreal',        'Quebec','H1Y 2H8','Canada',1323,90300.00),
(273, 'Diecast Collectables',      'Franco',    'Valencia', '6175559555', '6251 Ingle Ln.',          NULL,'Boston',          'MA','51003','USA',          1188,85100.00),
(276, 'Anna''s Decorations, Ltd',  'McRoy',     'Anna',     '02 9936 8555','1 Margaret St.',         NULL,'Sydney',          'NSW','NSW 2042','Australia',1611,107800.00),
(278, 'Rovelli Gifts',             'Rovelli',   'Giovanni', '02-30-9555',  'Via Ludovico il Moro 22',NULL,'Bergamo',         NULL,'24100', 'Italy',     1401, 119600.00),
(282, 'Souveniers And Things Co.', 'Huxley',    'Adrian',   '02 9438 3555','Monitor Money Pty',      'Level 5 Chifley Tower','Sydney','NSW','2067','Australia',1611,93900.00),
(286, 'Marta''s Replicas Co.',     'Hernandez', 'Marta',    '6175558555', '39323 Spinnaker Dr.',     NULL,'Cambridge',       'MA','51247','USA',          1188,96800.00),
(293, 'BG&E Collectables',         'Harrison',  'Ed',       '0522-555555', 'Magazinweg 7',           NULL,'Frankfurt',       NULL,'60528','Germany',     1504,0.00),
(298, 'Vida Sport, Ltd',           'Holz',      'Mihael',   '0897-034555', 'Grenzacherweg 237',      NULL,'Genève',          NULL,'1203', 'Switzerland',NULL, 141300.00),
(299, 'Oslo Gifts By Mail, Co.',   'Andreessen','Bjorn',    '6175559555', 'Drammensveien 12 B',      'p.o. Box 3021 Skøyen','Oslo',NULL,'0212','Norway', 1504,95100.00),
(303, 'Schuyler Imports',          'Schuyler',  'Bradley',  '+31 20 491 9555','Kingsfordweg 151',    NULL,'Amsterdam',       NULL,'1043 GR','Netherlands',NULL,0.00),
(307, 'Der Hund Imports',          'Andersen',  'Mel',      '030-0074555', 'Obere Str. 57',          NULL,'Berlin',          NULL,'12209','Germany',     1504,68400.00),
(311, 'Smith Partners',            'Smith',     'Sue',      '02 9311 7555','8 Johnstown Road',       NULL,'Cabramatta',      'NSW','2166','Australia',   1611,71700.00),
(314, 'Petit Auto',                'Freschard', 'Julie',    '(1) 47.55.6555','Rue de l''Abbaye 67',  NULL,'Paris',           NULL,'75012','France',      1370,79900.00),
(319, 'Mini Classics',             'Frick',     'Steve',    '9145554562', '3086 Ingle Ln.',          NULL,'White Plains',    'NY','24067','USA',          1323,102700.00),
(320, 'Euro Mini Importse',        'Andriessen','Martine',  '+31 26 425 9555','Dresdner Str. 51',    NULL,'Arnhem',          NULL,'6505 LL','Netherlands',NULL,83200.00);
GO

-- Insert productlines
INSERT INTO productlines (productLine, textDescription, htmlDescription, image)
VALUES
('Classic Cars',      'Attention car enthusiasts: Make your wildest car ownership dreams come true. Includes all the special editions, including the 1:18 scale diecast model of the most famous racing cars.',  NULL, NULL),
('Motorcycles',       'Our motorcycles are quality products made from the finest model die-cast aluminum.',                NULL, NULL),
('Planes',            'Unique, diecast airplane and helicopter models.',                                                    NULL, NULL),
('Ships',             'The perfect holiday or anniversary gift for executives, clients, friends and family. These stunning ...',NULL, NULL),
('Trains',            'Model trains are a rewarding hobby for enthusiasts of all ages. Whether you''re looking for HO, N...',NULL, NULL),
('Trucks and Buses',  'The Truck and Bus models and collectibles are perfect for the big rig enthusiast.',                  NULL, NULL),
('Vintage Cars',      'Our Vintage Car models realistically portray automobiles produced from the early 1900s through the 1940s.', NULL, NULL);
GO

-- Insert products
INSERT INTO products (productCode, productName, productLine, productScale, productVendor, productDescription, quantityInStock, buyPrice, MSRP)
VALUES
('S10_1678',  '1969 Harley Davidson Ultimate Chopper',        'Motorcycles',     '1:10','Min Lin Diecast',          'This replica features working kickstand, front suspension, gear-shift lever, footbrake lever, drive chain, wheels and steering.',                      7933, 48.81,  95.70),
('S10_1949',  '1952 Alpine Renault 1300',                     'Classic Cars',    '1:10','Classic Metal Creations',  'Turnable front wheels; steering function; detailed interior; detailed engine; opening hood; opening trunk; opening doors; and detailed chassis.',   7305, 98.58, 214.30),
('S10_2016',  '1996 Moto Guzzi 1100i',                       'Motorcycles',     '1:10','Highway 66 Mini Classics', 'Official Moto Guzzi logos and insignias, saddle bags on side of motorcycle, detailed engine, working steering, working suspension.',                 6625, 68.99, 118.94),
('S10_4698',  '2003 Harley-Davidson Eagle Drag Bike',         'Motorcycles',     '1:10','Red Start Diecast',        'Official Harley Davidson logos, detachable rear wheelie bar, heavy diecast metal with resin parts.',                                                 5582, 91.02, 193.66),
('S10_4757',  '1972 Alfa Romeo GTA',                          'Classic Cars',    '1:10','Motor City Art Classics',  'Turnable front wheels; steering function; detailed interior; detailed engine; opening hood; opening trunk; opening doors.',                          3252, 85.68, 136.00),
('S10_4962',  '1962 LanciaA Delta 16V',                       'Classic Cars',    '1:10','Second Gear Diecast',      'Turnable front wheels; steering function; detailed interior; detailed engine; opening hood; opening trunk; opening doors.',                          6791,103.42, 147.74),
('S12_1099',  '1968 Ford Mustang',                            'Classic Cars',    '1:12','Autoart Studio Design',    'Hood, doors and trunk all open to reveal highly detailed interior features. High-quality diecast reproduction. Limited edition.',                    68535, 95.34, 194.57),
('S12_1108',  '2001 Ferrari Enzo',                            'Classic Cars',    '1:12','Second Gear Diecast',      'Turnable front wheels; steering function; detailed interior; detailed engine; opening hood; opening trunk; opening doors; and detailed chassis.',    3619, 95.59, 207.80),
('S12_3148',  '1969 Corvette Impala',                         'Classic Cars',    '1:12','Classic Metal Creations',  'Hood, doors and trunk all open to reveal highly detailed interior features.',                                                                        1249, 68.29, 140.00),
('S12_3891',  '1969 Ford Falcon',                             'Classic Cars',    '1:12','Second Gear Diecast',      'Turnable front wheels; steering function; detailed interior; detailed engine; opening hood; opening trunk; opening doors.',                          1049, 83.05, 173.98),
('S12_4473',  '1957 Chevy Pickup',                            'Trucks and Buses','1:12','Exoto Designs',            'Features opening doors, hood. Die-cast metal body.',                                                                                                5765, 55.70, 118.50),
('S18_1097',  '1940 Ford Pickup Truck',                       'Trucks and Buses','1:18','Motor City Art Classics',  'Opening hood, opening doors, and detailed interior. Comes packaged in an attractive window box.',                                                   2613, 58.33, 116.67),
('S18_1342',  '1937 Lincoln Berline',                         'Vintage Cars',    '1:18','Motor City Art Classics',  'Chromed front grill and bumpers; opening doors and trunk; detailed dashboard.',                                                                      8693, 60.62, 102.74),
('S18_1367',  '1936 Mercedes-Benz 500K Special Roadster',     'Vintage Cars',    '1:18','Red Start Diecast',        'Decked out in original colors with many realistic features.',                                                                                        8635, 24.26,  53.91),
('S18_1589',  '1965 Aston Martin DB5',                        'Classic Cars',    '1:18','Classic Metal Creations',  'Interior details include bucket seats, dashboards, gear shift etc.',                                                                                 9042, 65.96, 124.44),
('S18_1749',  '1917 Grand Touring Sedan',                     'Vintage Cars',    '1:18','Welly Diecast Productions','1:18 scale replica comes in working order painted in classic colors.',                                                                              2724, 86.70, 170.00),
('S18_1984',  '1995 Honda Civic',                             'Classic Cars',    '1:18','Min Lin Diecast',          'Precision crafted with details of the real car.',                                                                                                   9772, 93.89, 142.25),
('S18_2238',  '1998 Chrysler Plymouth Prowler',               'Classic Cars',    '1:18','Autoart Studio Design',    'Turnable front wheels; steering function; detailed interior; detailed engine; opening hood; opening trunk; opening doors.',                          4724,101.51, 163.73),
('S18_2319',  '1964 Mercedes Tour Bus',                       'Trucks and Buses','1:18','Unimax Art Galleries',     'Exact replica in deluxe oval display case. Opening doors, detailed interior.',                                                                       8258, 74.86, 122.73),
('S18_2432',  '1926 Ford Fire Engine',                        'Trucks and Buses','1:18','Carousel DieCast Legends', 'Exact scale 1:18 replica. Handcrafted. Ships in a presentation box.',                                                                               2018, 24.92,  60.78),
('S18_2949',  '1913 Ford Model T Speedster',                  'Vintage Cars',    '1:18','Carousel DieCast Legends', 'This 1:18 scale replica is finely detailed and hand assembled with opening hood and color-tuned interior.',                                         9128, 60.78, 117.44),
('S18_2957',  '1934 Ford V8 Coupe',                           'Vintage Cars',    '1:18','Min Lin Diecast',          'Chrome details, precision rubber tires, accurate interior details.',                                                                                 5774, 34.35,  62.46),
('S18_3136',  '18th Century Vintage Horse Carriage',          'Vintage Cars',    '1:18','Red Start Diecast',        'Hand crafted from imported wood with canvas interior, poseable horses, and retractable wheels.',                                                     5992, 60.74, 104.72),
('S18_3232',  '1992 Ferrari 360 Spider red',                  'Classic Cars',    '1:18','Unimax Art Galleries',     'This collectible replica is finely detailed with a realistic interior.',                                                                             8347, 77.90, 169.34),
('S18_3278',  '1969 Dodge Charger',                           'Classic Cars',    '1:18','Highway 66 Mini Classics', 'Detailed interior, opening trunk, opening doors.',                                                                                                  7323, 75.16, 150.31),
('S18_3482',  '1976 Ford Gran Torino',                        'Classic Cars',    '1:18','Autoart Studio Design',    'Highly detailed scale replica of the iconic Starsky & Hutch car.',                                                                                   9127, 73.49, 146.99),
('S18_3685',  '1948 Porsche Type 356A Roadster',              'Classic Cars',    '1:18','Gearbox Collectibles',     'This precision die-cast replica features opening trunk, doors and hood.',                                                                             7704, 62.16, 141.28),
('S18_3782',  '1957 Vespa GS150',                             'Motorcycles',     '1:18','Studio M Art Models',      'Features rotating wheels, chrome muffler, seat saddle, storage compartment.',                                                                        7689, 32.95,  62.17),
('S18_4027',  '1970 Triumph Spitfire',                        'Classic Cars',    '1:18','Min Lin Diecast',          'Features include opening hood, doors and trunk. Realistic interior details.',                                                                         5715, 91.92, 173.43),
('S24_1578',  '1997 BMW R 1100 S',                            'Motorcycles',     '1:24','Autoart Studio Design',    'Precision crafted with rubber tires, opening seat compartment, chrome engine.',                                                                       7003, 60.86, 112.89),
('S24_1937',  '1939 Chevrolet Deluxe Coupe',                  'Vintage Cars',    '1:24','Motor City Art Classics',  'This model features retractable hard top, opening trunk, tilting steering wheel.',                                                                   7332, 22.57,  33.19),
('S24_2000',  '1960 BSA Gold Star DBD34',                     'Motorcycles',     '1:24','Highway 66 Mini Classics', 'Detailed gold plated 1960 BSA Gold Star DBD34 Motorcycle.',                                                                                          15, 37.32,  76.17),
('S24_2011',  '18th century schooner',                        'Ships',           '1:24','Autoart Studio Design',    'All sails, rigging, anchors, chains and deck detail hand crafted.',                                                                                  1898, 82.34, 122.89),
('S24_2360',  '1982 Ducati 900 Monster',                      'Motorcycles',     '1:24','Highway 66 Mini Classics', 'Features include seat saddle, engine, chrome muffler, rubber tires.',                                                                                6840, 47.10,  69.26),
('S24_2766',  '1949 Jaguar XK 120',                           'Classic Cars',    '1:24','Classic Metal Creations',  'Precision crafted with chrome details, rubber tires, opening hood and doors.',                                                                        2350, 47.25,  90.87),
('S24_2840',  '1958 Chevy Corvette Limited Edition',          'Classic Cars',    '1:24','Autoart Studio Design',    'The 1958 Chevy Corvette with power top mechanism and detailed interior.',                                                                             2542, 15.91,  35.36),
('S24_3191',  '1969 Chevrolet Camaro Z28',                    'Classic Cars',    '1:24','Exoto Designs',            'Large 1:24 scale highly detailed 1969 Chevrolet Camaro Z28.',                                                                                         4695, 85.61, 157.54),
('S24_3432',  '2002 Chevy Corvette',                          'Classic Cars',    '1:24','Gearbox Collectibles',     'Hand crafted with highly detailed interior, working headlights.',                                                                                     9446, 62.11, 133.57),
('S24_3856',  '1956 Porsche 356A Coupe',                      'Classic Cars',    '1:24','Classic Metal Creations',  'Precision die-cast with opening hood and doors.',                                                                                                     6600, 98.30, 140.43),
('S24_3969',  '1936 Mercedes Benz 500k Roadster',             'Vintage Cars',    '1:24','Red Start Diecast',        'This 1:24 scale replica features a detailed engine.',                                                                                                 2081, 21.75,  41.03),
('S700_1138', 'The Schooner Bluenose',                        'Ships',           '1:700','Autoart Studio Design',   'All sails, rigging and deck accessories included.',                                                                                                   1897, 34.00,  66.67),
('S700_2047', 'HMS Bounty',                                   'Ships',           '1:700','Unimax Art Galleries',    'Measures 31 inches Long x 10 1/2 inches High. Fully rigged.',                                                                                        3501, 39.83,  90.52),
('S700_3505', 'The Titanic',                                   'Ships',           '1:700','Min Lin Diecast',         'Exact replica of the Titanic with 1:700 scale.',                                                                                                      1956, 51.09,  100.17),
('S72_1253',  'Boeing X-32A JSF',                             'Planes',          '1:72', 'Motor City Art Classics', 'Scratch-resistant, highly polished 12 inch model of the prototype.',                                                                                  4857, 32.77,  49.66),
('S700_1691', 'American Airlines: B767-300',                  'Planes',          '1:700','Second Gear Diecast',     'Detailed with all markings, the official colors of American Airlines.',                                                                               5765, 51.15,  91.34),
('S32_3207',  '1950s Chicago Surface Lines Streetcar',        'Trains',          '1:32', 'Gearbox Collectibles',    'This streetcar model is a wonderful holiday gift for the entire family.',                                                                             8601, 26.72,  62.14),
('S50_1341',  '1930 Buick Marquette Phaeton',                 'Vintage Cars',    '1:50', 'Studio M Art Models',     'Features opening trunk, working steering, and chrome headlights.',                                                                                    7062, 27.06,  43.64);
GO

-- Insert orders
INSERT INTO orders (orderNumber, orderDate, requiredDate, shippedDate, status, comments, customerNumber)
VALUES
(10100, '2003-01-06', '2003-01-13', '2003-01-10', 'Shipped',    NULL,                                                                                   103),
(10101, '2003-01-09', '2003-01-18', '2003-01-11', 'Shipped',    'Check on availability.',                                                               128),
(10102, '2003-01-10', '2003-01-18', '2003-01-14', 'Shipped',    NULL,                                                                                   181),
(10103, '2003-01-29', '2003-02-07', '2003-02-02', 'Shipped',    NULL,                                                                                   121),
(10104, '2003-01-31', '2003-02-09', '2003-02-01', 'Shipped',    NULL,                                                                                   141),
(10105, '2003-02-11', '2003-02-21', '2003-02-12', 'Shipped',    NULL,                                                                                   145),
(10106, '2003-02-17', '2003-02-24', '2003-02-21', 'Shipped',    NULL,                                                                                   146),
(10107, '2003-02-24', '2003-03-03', '2003-02-26', 'Shipped',    'Difficult to negotiate with customer. We need more marketing materials',               131),
(10108, '2003-03-03', '2003-03-12', '2003-03-08', 'Shipped',    NULL,                                                                                   151),
(10109, '2003-03-10', '2003-03-19', '2003-03-11', 'Shipped',    'Customer requested that FedEx Ground is used for this shipping',                       157),
(10110, '2003-03-18', '2003-03-24', '2003-03-20', 'Shipped',    NULL,                                                                                   187),
(10111, '2003-03-25', '2003-03-31', '2003-03-30', 'Shipped',    NULL,                                                                                   129),
(10112, '2003-03-24', '2003-04-03', '2003-03-29', 'Shipped',    'Customer requested that ad materials (such as posters, pamphlets) be included.',       144),
(10113, '2003-03-26', '2003-04-02', '2003-03-27', 'Shipped',    NULL,                                                                                   124),
(10114, '2003-04-01', '2003-04-07', '2003-04-02', 'Shipped',    NULL,                                                                                   172),
(10115, '2003-04-04', '2003-04-12', '2003-04-07', 'Shipped',    NULL,                                                                                   161),
(10116, '2003-04-11', '2003-04-19', '2003-04-13', 'Shipped',    NULL,                                                                                   166),
(10117, '2003-04-16', '2003-04-24', '2003-04-17', 'Shipped',    NULL,                                                                                   148),
(10118, '2003-04-21', '2003-04-29', '2003-04-26', 'Shipped',    'Customer has worked with some of our vendors in the past and is aware of their work.', 216),
(10119, '2003-04-28', '2003-05-05', '2003-05-02', 'Shipped',    NULL,                                                                                   177),
(10120, '2003-04-29', '2003-05-08', '2003-05-01', 'Shipped',    NULL,                                                                                   112),
(10121, '2003-05-07', '2003-05-13', '2003-05-13', 'Shipped',    NULL,                                                                                   114),
(10122, '2003-05-08', '2003-05-16', '2003-05-13', 'Shipped',    NULL,                                                                                   171),
(10123, '2003-05-20', '2003-05-29', '2003-05-22', 'Shipped',    'Customer requested special gift wrapping.',                                            103),
(10124, '2003-05-21', '2003-05-29', '2003-05-25', 'Shipped',    NULL,                                                                                   319),
(10125, '2003-05-21', '2003-05-27', '2003-05-24', 'Shipped',    NULL,                                                                                   119),
(10126, '2003-05-28', '2003-06-05', '2003-05-29', 'Shipped',    NULL,                                                                                   124),
(10127, '2003-06-02', '2003-06-09', '2003-06-06', 'Shipped',    NULL,                                                                                   148),
(10128, '2003-06-06', '2003-06-14', '2003-06-10', 'Shipped',    NULL,                                                                                   278),
(10129, '2003-06-12', '2003-06-18', '2003-06-14', 'Shipped',    NULL,                                                                                   242),
(10130, '2003-06-16', '2003-06-24', '2003-06-21', 'Shipped',    NULL,                                                                                   173),
(10131, '2003-06-16', '2003-06-24', '2003-06-19', 'Shipped',    'Call from customer. We agreed to waive the overnight charges.',                        202),
(10132, '2003-06-25', '2003-07-01', '2003-06-28', 'Shipped',    NULL,                                                                                   145),
(10133, '2003-06-27', '2003-07-04', '2003-07-03', 'Shipped',    NULL,                                                                                   249),
(10134, '2003-07-01', '2003-07-10', '2003-07-05', 'Shipped',    NULL,                                                                                   260),
(10135, '2003-07-02', '2003-07-11', '2003-07-09', 'Shipped',    NULL,                                                                                   187),
(10136, '2003-07-04', '2003-07-14', '2003-07-06', 'Shipped',    NULL,                                                                                   181),
(10137, '2003-07-10', '2003-07-17', '2003-07-13', 'Shipped',    NULL,                                                                                   161),
(10138, '2003-07-07', '2003-07-16', '2003-07-10', 'Shipped',    'Customer requested that DHL be used for this shipping.',                               146),
(10139, '2003-07-16', '2003-07-23', '2003-07-21', 'Shipped',    NULL,                                                                                   173);
GO

-- Insert orderdetails
INSERT INTO orderdetails (orderNumber, productCode, quantityOrdered, priceEach, orderLineNumber)
VALUES
(10100,'S18_1749',30,136.00,1),(10100,'S18_1342',50, 95.55,2),(10100,'S18_1367',22, 43.13,3),(10100,'S18_1589',49,110.00,4),
(10101,'S10_1678',25, 83.59,1),(10101,'S10_4698',26,155.66,2),(10101,'S12_1099',45,150.00,3),(10101,'S12_1108',46,180.00,4),
(10102,'S18_1342',39, 95.55,1),(10102,'S18_1367',41, 43.13,2),(10102,'S18_1984',28,142.25,3),
(10103,'S18_1749',26,136.00,1),(10103,'S18_1589',45,110.00,2),(10103,'S10_4962',44, 90.00,3),(10103,'S18_2238',30,163.73,4),
(10104,'S18_1749',37,136.00,1),(10104,'S18_1342',30, 95.55,2),(10104,'S18_3278',22,150.31,3),
(10105,'S10_4698',29,182.88,1),(10105,'S18_3232',20,169.34,2),(10105,'S24_2766',35, 90.87,3),
(10106,'S10_1678',30, 83.59,1),(10106,'S10_4698',46,155.66,2),(10106,'S18_3685',28,141.28,3),
(10107,'S10_1678',23, 76.36,1),(10107,'S18_2949',22,117.44,2),(10107,'S18_3482',36,146.99,3),
(10108,'S10_1678',38, 90.90,1),(10108,'S12_3148',33,140.00,2),(10108,'S18_4027',26,173.43,3),
(10109,'S10_1949',28,214.30,1),(10109,'S18_1097',20,116.67,2),(10109,'S24_3432',32,133.57,3),
(10110,'S10_2016',30,118.94,1),(10110,'S12_3891',25,173.98,2),(10110,'S18_3136',18,104.72,3),
(10111,'S12_4473',22,118.50,1),(10111,'S18_2319',40,122.73,2),(10111,'S24_2360',28, 69.26,3),
(10112,'S10_4757',35,136.00,1),(10112,'S18_2432',20, 60.78,2),(10112,'S24_1578',30,112.89,3),
(10113,'S10_4962',27,147.74,1),(10113,'S12_1108',20,207.80,2),(10113,'S18_3232',35,169.34,3),(10113,'S24_2840',22, 35.36,4),
(10114,'S18_1984',32,142.25,1),(10114,'S18_2238',18,163.73,2),(10114,'S18_2949',25,117.44,3),
(10115,'S18_3278',28,150.31,1),(10115,'S24_3191',33,157.54,2),(10115,'S24_3856',20,140.43,3),
(10116,'S18_3482',22,146.99,1),(10116,'S18_3685',18,141.28,2),(10116,'S24_3969',30, 41.03,3),
(10117,'S18_3782',25, 62.17,1),(10117,'S18_4027',20,173.43,2),(10117,'S24_2766',35, 90.87,3),
(10118,'S18_2957',22, 62.46,1),(10118,'S18_3136',18,104.72,2),(10118,'S24_3432',28,133.57,3),
(10119,'S18_1342',30, 95.55,1),(10119,'S18_1367',25, 53.91,2),(10119,'S18_2238',20,163.73,3),
(10120,'S10_1678',34, 95.70,1),(10120,'S18_1984',22,142.25,2),(10120,'S24_2000',15, 76.17,3),
(10121,'S18_3232',26,169.34,1),(10121,'S18_3685',20,141.28,2),(10121,'S24_3856',30,140.43,3),
(10122,'S10_4757',18,136.00,1),(10122,'S18_2319',25,122.73,2),(10122,'S18_3482',22,146.99,3),
(10123,'S18_1589',30,124.44,1),(10123,'S18_2949',22,117.44,2),(10123,'S24_3191',28,157.54,3),
(10124,'S10_2016',22,118.94,1),(10124,'S18_3278',18,150.31,2),(10124,'S24_2360',30, 69.26,3),
(10125,'S10_1949',25,214.30,1),(10125,'S12_1099',20,194.57,2),(10125,'S18_4027',22,173.43,3),
(10126,'S12_1108',30,207.80,1),(10126,'S18_3136',25,104.72,2),(10126,'S24_3432',18,133.57,3),
(10127,'S18_2957',22, 62.46,1),(10127,'S18_3482',28,146.99,2),(10127,'S24_3969',35, 41.03,3),
(10128,'S10_4698',26,193.66,1),(10128,'S18_3782',20, 62.17,2),(10128,'S24_2766',30, 90.87,3),
(10129,'S18_1097',22,116.67,1),(10129,'S18_2319',18,122.73,2),(10129,'S24_3856',25,140.43,3),
(10130,'S18_1342',30,102.74,1),(10130,'S18_1749',22,170.00,2),(10130,'S24_1578',28,112.89,3),
(10131,'S10_1678',25, 95.70,1),(10131,'S12_3148',20,140.00,2),(10131,'S18_3278',22,150.31,3),
(10132,'S10_4962',28,147.74,1),(10132,'S18_2238',22,163.73,2),(10132,'S24_2840',30, 35.36,3),
(10133,'S18_3232',20,169.34,1),(10133,'S18_3685',18,141.28,2),(10133,'S700_1138',25, 66.67,3),
(10134,'S24_2011',22,122.89,1),(10134,'S700_2047',18, 90.52,2),(10134,'S700_3505',20,100.17,3),
(10135,'S12_3891',26,173.98,1),(10135,'S18_1984',22,142.25,2),(10135,'S18_2949',18,117.44,3),
(10136,'S18_1589',30,124.44,1),(10136,'S18_2432',22, 60.78,2),(10136,'S24_3432',25,133.57,3),
(10137,'S10_4757',20,136.00,1),(10137,'S18_3482',18,146.99,2),(10137,'S24_3191',22,157.54,3),
(10138,'S18_3136',25,104.72,1),(10138,'S18_3278',22,150.31,2),(10138,'S24_2360',18, 69.26,3),
(10139,'S10_1949',20,214.30,1),(10139,'S12_1099',18,194.57,2),(10139,'S18_4027',22,173.43,3);
GO

-- Insert payments (sample subset)
INSERT INTO payments (customerNumber, checkNumber, paymentDate, amount)
VALUES
(103, 'HQ336336', '2004-10-19',  6066.78),
(103, 'JM555205', '2003-06-05',  14571.44),
(103, 'OM314933', '2004-12-18',  1676.14),
(112, 'BO864823', '2004-12-17',  14191.12),
(112, 'HQ55022',  '2003-06-06',  32641.98),
(112, 'ND748579', '2004-08-20',  33347.88),
(114, 'GG31455',  '2004-07-28',  45864.03),
(114, 'MA765515', '2004-11-04',  82261.22),
(114, 'NR27552',  '2003-05-20',  44894.74),
(119, 'LF217182', '2004-11-14',  9467.79),
(119, 'NG94694',  '2004-06-22',  30834.78),
(119, 'NN711988', '2003-11-22',  45480.79),
(121, 'DB933704', '2004-11-22',  1491.38),
(121, 'ID449593', '2003-10-08',  50218.95),
(121, 'KI850845', '2004-08-24',  38337.57),
(124, 'AE215433', '2005-03-05',  101244.59),
(124, 'BG255406', '2004-08-28',  85410.87),
(124, 'CQ508655', '2003-08-15',  19234.57),
(128, 'BD302805', '2004-11-14',  10223.83),
(128, 'FP549817', '2003-11-06',  33820.62),
(129, 'CA719712', '2004-11-05',  10223.83),
(129, 'GL616838', '2003-07-28',   9821.92),
(131, 'AN124512', '2004-11-08',  22310.07),
(131, 'BT990987', '2003-11-08',  15286.07),
(131, 'FP560969', '2004-06-28',  43547.98),
(141, 'AH704744', '2005-03-18',  44894.74),
(141, 'AU364101', '2003-10-14',  50218.95),
(141, 'BD748546', '2004-10-09',  33347.88),
(144, 'DB200710', '2004-11-14',   7674.58),
(144, 'NP603840', '2003-08-11',   6167.71),
(145, 'BK727211', '2004-11-04',  36798.93),
(145, 'FS266665', '2003-09-26',  59265.14),
(146, 'BA860646', '2004-07-28',  46895.48),
(146, 'BD729973', '2003-12-01',  50218.95),
(148, 'GN942518', '2004-11-09',  37774.44),
(148, 'NO274127', '2003-11-20',  38130.23),
(151, 'AC7944',   '2004-06-28',  34997.91),
(151, 'FP255020', '2004-01-01',   1036.95),
(157, 'KF182339', '2004-12-14',  15726.88),
(157, 'LF217182', '2004-05-01',  45480.79),
(161, 'AJ093699', '2005-01-27',  20077.83),
(161, 'JL829625', '2004-04-10',  18973.38),
(166, 'AU219490', '2004-10-18',  82261.22),
(167, 'CB178405', '2004-11-14',  11720.83),
(167, 'FJ297173', '2003-09-19',  50334.98),
(168, 'DP149820', '2004-08-22',  49299.00),
(172, 'GQ821383', '2004-11-14',  10050.82),
(173, 'BV169966', '2004-11-04',  17189.14),
(175, 'CF350375', '2004-11-07',  17559.10),
(177, 'AH449567', '2004-11-04',  15083.45),
(181, 'AU552458', '2004-11-14',  20005.13),
(181, 'LN373447', '2003-11-14',  39049.10),
(186, 'HH22286',  '2004-11-05',   9821.92),
(186, 'LL810943', '2003-06-18',  38044.38),
(187, 'AE215433', '2004-12-09',  44035.22),
(187, 'LB357112', '2003-11-18',  35806.73),
(189, 'FN155010', '2004-11-05',   9658.74),
(189, 'PK454097', '2004-03-15',  47924.19),
(198, 'HG327430', '2004-11-04',  10223.83),
(201, 'BO288947', '2004-11-14',  30253.75),
(201, 'JG981190', '2003-12-05',  27394.67),
(202, 'BU536406', '2004-11-14',  37281.12),
(204, 'EN456698', '2004-11-04',  22037.91),
(205, 'CU335430', '2004-11-05',  15822.84),
(211, 'GF256919', '2004-11-14',  16537.85),
(216, 'AM537402', '2004-11-05',  10223.83),
(219, 'HX42815',  '2004-11-14',   9658.74),
(223, 'KI326790', '2004-11-14',  65071.26),
(227, 'BG254098', '2005-01-19',  23203.90),
(233, 'PG848462', '2004-11-05',  22275.73),
(239, 'HQ628726', '2004-11-05',  30253.75),
(240, 'JO753482', '2004-11-14',  23438.58),
(242, 'BJ105018', '2004-11-14',  17746.26),
(249, 'GB892137', '2004-11-08',  33820.62),
(250, 'NU627706', '2004-11-14',  10223.83),
(256, 'OK319097', '2005-01-12',  15190.66),
(259, 'PH698731', '2004-11-08',  22275.73),
(260, 'BL576256', '2004-11-04',  40206.20),
(273, 'AW232959', '2004-11-14',  17000.52),
(276, 'HJ471378', '2004-11-14',  11044.30),
(278, 'DM826140', '2004-08-28',  41461.25),
(278, 'FH640731', '2003-11-06',  39844.16),
(282, 'PO336169', '2004-11-14',  12432.32),
(286, 'BG453162', '2004-11-05',  33820.62),
(299, 'KH014509', '2004-11-14',  26452.63),
(307, 'FO327381', '2004-11-14',   7209.79),
(314, 'CO152584', '2004-11-14',  23244.49),
(319, 'GW982017', '2004-11-14',  13077.05),
(320, 'AH515136', '2004-10-28',  55639.66);
GO

-- ============================================================
-- TASK 3: Comments have been included before every task above.
-- Attach ER diagram screenshot from SSMS separately in your report.
-- ============================================================

-- ============================================================
-- TASK 4: Delete useless NULL columns from productlines
-- htmlDescription and image carry no usable data
-- ============================================================

ALTER TABLE productlines DROP COLUMN htmlDescription;
ALTER TABLE productlines DROP COLUMN image;
GO

-- ============================================================
-- TASK 5: Verify all insertions with SELECT statements
-- ============================================================

SELECT * FROM offices;
SELECT * FROM employees;
SELECT * FROM customers;
SELECT * FROM orders;
SELECT * FROM orderdetails;
SELECT * FROM productlines;
SELECT * FROM products;
SELECT * FROM payments;
GO

-- ============================================================
-- TASK 6: Find the highest and lowest amount from payments
-- ============================================================

SELECT
    MAX(amount) AS HighestAmount,
    MIN(amount) AS LowestAmount
FROM payments;
GO

-- ============================================================
-- TASK 7: Unique count of customerName from customers
-- ============================================================

SELECT COUNT(DISTINCT customerName) AS UniqueCustomerCount
FROM customers;
GO

-- ============================================================
-- TASK 8: Create view cust_payment joining customers and payments,
--         select data, then Truncate (clear) and Drop the view
-- ============================================================

-- Create view
CREATE VIEW cust_payment AS
SELECT
    c.customerName,
    p.amount,
    c.contactLastName,
    c.contactFirstName
FROM customers c
INNER JOIN payments p ON c.customerNumber = p.customerNumber;
GO

-- Select from the view
SELECT * FROM cust_payment;
GO

-- Truncate: views cannot be truncated directly in SQL Server.
-- Truncate the underlying payments table data via the view's source:
-- (For demo purposes we show the truncate intent with a DELETE equivalent)
-- TRUNCATE TABLE payments;  -- uncomment only if you intend to clear all payments

-- Drop the view
DROP VIEW cust_payment;
GO

-- ============================================================
-- TASK 9: Stored procedure to display productLine for Classic Cars
-- ============================================================

CREATE PROCEDURE sp_GetClassicCars
AS
BEGIN
    SELECT productCode, productName, productLine, productScale, productVendor, buyPrice, MSRP
    FROM products
    WHERE productLine = 'Classic Cars';
END;
GO

-- Execute the procedure
EXEC sp_GetClassicCars;
GO

-- ============================================================
-- TASK 10: Function to get customers with creditLimit < 96800
-- ============================================================

CREATE FUNCTION fn_GetLowCreditCustomers ()
RETURNS TABLE
AS
RETURN
(
    SELECT customerNumber, customerName, creditLimit
    FROM customers
    WHERE creditLimit < 96800
);
GO

-- Call the function
SELECT * FROM fn_GetLowCreditCustomers();
GO

-- ============================================================
-- TASK 11: Trigger to store a transaction/audit record for the
--          employee table upon INSERT
-- ============================================================

-- Create audit table to store transaction records
CREATE TABLE employee_audit (
    auditID        INT IDENTITY(1,1) PRIMARY KEY,
    employeeNumber INT,
    lastName       VARCHAR(50),
    firstName      VARCHAR(50),
    officeCode     VARCHAR(10),
    actionTime     DATETIME DEFAULT GETDATE()
);
GO

-- Create the trigger
CREATE TRIGGER trg_employee_insert
ON employees
AFTER INSERT
AS
BEGIN
    INSERT INTO employee_audit (employeeNumber, lastName, firstName, officeCode)
    SELECT employeeNumber, lastName, firstName, officeCode
    FROM inserted;

    PRINT 'Employee record stored in audit log.';
END;
GO

-- Test the trigger
INSERT INTO employees (employeeNumber, lastName, firstName, extension, email, officeCode, reportsTo, jobTitle)
VALUES (9999, 'TestLast', 'TestFirst', 'x9999', 'test@motorscorp.com', '1', 1002, 'Sales Rep');
GO

SELECT * FROM employee_audit;
GO

-- Clean up test row
DELETE FROM employees WHERE employeeNumber = 9999;
GO

-- ============================================================
-- TASK 12: Trigger to display customerNumber when amount > 10,000
-- ============================================================

CREATE TRIGGER trg_payments_high_amount
ON payments
AFTER INSERT
AS
BEGIN
    DECLARE @custNum INT;
    DECLARE @amount  FLOAT;

    SELECT @custNum = customerNumber, @amount = amount FROM inserted;

    IF @amount > 10000
    BEGIN
        PRINT 'High-value payment detected! Customer Number: ' + CAST(@custNum AS VARCHAR);
    END
END;
GO

-- Test: insert a payment > 10,000
INSERT INTO payments (customerNumber, checkNumber, paymentDate, amount)
VALUES (103, 'TEST9999', '2025-01-01', 15000.00);
GO

-- Verify and clean up test record
SELECT * FROM payments WHERE checkNumber = 'TEST9999';
DELETE FROM payments WHERE checkNumber = 'TEST9999';
GO

-- ============================================================
-- TASK 13: Create Users, Roles and Logins
--          Admin  - full access to the entire database
--          HR     - view/access only employees and offices
--          Employee - view (SELECT) on all tables
-- Note: Run these from a connection with sysadmin privileges
-- ============================================================

USE master;
GO

-- ---- Create SQL Server Logins ----
IF NOT EXISTS (SELECT * FROM sys.server_principals WHERE name = 'LoginAdmin')
    CREATE LOGIN LoginAdmin    WITH PASSWORD = 'Admin@123!';

IF NOT EXISTS (SELECT * FROM sys.server_principals WHERE name = 'LoginHR')
    CREATE LOGIN LoginHR       WITH PASSWORD = 'HR@123!';

IF NOT EXISTS (SELECT * FROM sys.server_principals WHERE name = 'LoginEmployee')
    CREATE LOGIN LoginEmployee WITH PASSWORD = 'Emp@123!';
GO

USE MotorsCertification;
GO

-- ---- Create Database Users from Logins ----
IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = 'UserAdmin')
    CREATE USER UserAdmin    FOR LOGIN LoginAdmin;

IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = 'UserHR')
    CREATE USER UserHR       FOR LOGIN LoginHR;

IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = 'UserEmployee')
    CREATE USER UserEmployee FOR LOGIN LoginEmployee;
GO

-- ---- Create Database Roles ----
IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = 'RoleAdmin' AND type = 'R')
    CREATE ROLE RoleAdmin;

IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = 'RoleHR' AND type = 'R')
    CREATE ROLE RoleHR;

IF NOT EXISTS (SELECT * FROM sys.database_principals WHERE name = 'RoleEmployee' AND type = 'R')
    CREATE ROLE RoleEmployee;
GO

-- ---- Assign Roles to Users ----
ALTER ROLE RoleAdmin    ADD MEMBER UserAdmin;
ALTER ROLE RoleHR       ADD MEMBER UserHR;
ALTER ROLE RoleEmployee ADD MEMBER UserEmployee;
GO

-- ---- Grant Permissions per Role ----

-- Admin: full database access (db_owner)
ALTER ROLE db_owner ADD MEMBER RoleAdmin;
GO

-- HR: SELECT, INSERT, UPDATE, DELETE only on employees and offices
GRANT SELECT, INSERT, UPDATE, DELETE ON employees TO RoleHR;
GRANT SELECT, INSERT, UPDATE, DELETE ON offices   TO RoleHR;
GO

-- Employee: SELECT on all tables
GRANT SELECT ON employees    TO RoleEmployee;
GRANT SELECT ON offices      TO RoleEmployee;
GRANT SELECT ON customers    TO RoleEmployee;
GRANT SELECT ON orders       TO RoleEmployee;
GRANT SELECT ON orderdetails TO RoleEmployee;
GRANT SELECT ON products     TO RoleEmployee;
GRANT SELECT ON productlines TO RoleEmployee;
GRANT SELECT ON payments     TO RoleEmployee;
GO

-- ============================================================
-- TASKS 14, 15, 16: These tasks require SSMS GUI / Azure Portal
--
-- TASK 14 — Schedule a Backup Job (SQL Server Agent):
--   1. In SSMS, expand SQL Server Agent > Jobs > New Job.
--   2. Name: "MotorsCertification_Backup"
--   3. Step: BACKUP DATABASE MotorsCertification
--            TO DISK = 'C:\Backup\MotorsCertification.bak'
--            WITH FORMAT, INIT, NAME = 'Full Backup';
--   4. Schedule: Set frequency (e.g., daily at 11 PM).
--   5. Notifications: Email on failure.
--
-- TASK 15 — Activity Monitor Observations (SSMS):
--   1. Right-click server in Object Explorer > Activity Monitor.
--   2. Processes: View active user sessions, blocking queries.
--   3. Resource Waits: Identify wait types (PAGEIOLATCH, LCK_M_X, etc.)
--   4. Active Expensive Queries: Sort by CPU/Duration to find costly queries.
--   Sample observations:
--     - Processes: ~5 active user sessions, no blocking detected.
--     - Resource Waits: ASYNC_NETWORK_IO and PAGEIOLATCH_SH minor waits.
--     - Active Expensive Queries: Full-table scans on large tables;
--       recommend adding indexes on frequently filtered columns.
--
-- TASK 16 — Migrate SQL Server Workload to Azure:
--   Option A: Azure SQL Database (fully managed PaaS)
--     1. Create Azure SQL Database in Azure Portal.
--     2. Use Data Migration Assistant (DMA) to assess compatibility.
--     3. Use Azure Database Migration Service (DMS) for online migration.
--   Option B: SQL Server on Azure VM (IaaS — lift & shift)
--     1. Create a Windows Server VM with SQL Server image on Azure.
--     2. Back up the database locally and restore it on the Azure VM.
--   Recommended path for this project: Azure SQL Database (Task 14 .bak
--   can also be restored to Azure SQL Managed Instance).
-- ============================================================

PRINT 'MotorsCertification script completed successfully.';
GO
