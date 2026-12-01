CREATE DATABASE LittleLemonDB CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE LittleLemonDB;

CREATE TABLE Customers (
    CustomerID         INT AUTO_INCREMENT PRIMARY KEY,
    ExternalCustomerID VARCHAR(15) UNIQUE,          
    FullName           VARCHAR(100) NOT NULL,
    ContactNumber      VARCHAR(20),
    Email              VARCHAR(100),
    City               VARCHAR(100),
    Country            VARCHAR(100),
    CountryCode        CHAR(2),                    
    PostalCode         VARCHAR(20)
) ENGINE=InnoDB;


CREATE TABLE Staff (
    StaffID       INT AUTO_INCREMENT PRIMARY KEY,
    FullName      VARCHAR(100) NOT NULL,
    Role          VARCHAR(50)  NOT NULL,
    Address       VARCHAR(200),
    ContactNumber VARCHAR(20),
    Email         VARCHAR(100),
    AnnualSalary  DECIMAL(10,2) CHECK (AnnualSalary >= 0)
) ENGINE=InnoDB;


CREATE TABLE Menu (
    MenuID   INT AUTO_INCREMENT PRIMARY KEY,
    Cuisine  VARCHAR(50) NOT NULL,
    Course   VARCHAR(50) NOT NULL,
    Starter  VARCHAR(50) NOT NULL,
    Dessert  VARCHAR(50) NOT NULL,
    Drink    VARCHAR(50) NOT NULL,
    Side     VARCHAR(50) NOT NULL,
    UNIQUE KEY uq_menu (Cuisine, Course, Starter, Dessert, Drink, Side)
) ENGINE=InnoDB;


CREATE TABLE Bookings (
    BookingID   INT AUTO_INCREMENT PRIMARY KEY,
    BookingDate DATE NOT NULL,
    TableNumber INT  NOT NULL CHECK (TableNumber > 0),
    CustomerID  INT  NOT NULL,
    StaffID     INT  NULL,
    CONSTRAINT fk_booking_customer FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_booking_staff FOREIGN KEY (StaffID) REFERENCES Staff(StaffID)
        ON UPDATE CASCADE ON DELETE SET NULL,
    UNIQUE KEY uq_table_per_day (BookingDate, TableNumber)   -- una mesa, una reserva por día
) ENGINE=InnoDB;


CREATE TABLE Orders (
    OrderID    INT AUTO_INCREMENT PRIMARY KEY,
    OrderRef   VARCHAR(15) UNIQUE,                  -- ID original del Excel (ej. 54-366-6861)
    OrderDate  DATE NOT NULL,
    CustomerID INT  NOT NULL,
    BookingID  INT  NULL,
    MenuID     INT  NOT NULL,
    Quantity   INT  NOT NULL CHECK (Quantity > 0),
    Cost       DECIMAL(8,2) NOT NULL,               -- coste para el restaurante
    Sales      DECIMAL(8,2) NOT NULL,               -- importe facturado
    Discount   DECIMAL(8,2) NOT NULL DEFAULT 0,
    CONSTRAINT fk_order_customer FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_order_booking FOREIGN KEY (BookingID) REFERENCES Bookings(BookingID)
        ON UPDATE CASCADE ON DELETE SET NULL,       -- cancelar reserva no borra el pedido
    CONSTRAINT fk_order_menu FOREIGN KEY (MenuID) REFERENCES Menu(MenuID)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;


CREATE TABLE OrderDeliveryStatus (
    DeliveryID   INT AUTO_INCREMENT PRIMARY KEY,
    OrderID      INT NOT NULL UNIQUE,
    DeliveryDate DATE,
    DeliveryCost DECIMAL(8,2) NOT NULL DEFAULT 0,
    Status       ENUM('Pending','Out for delivery','Delivered','Cancelled') NOT NULL DEFAULT 'Pending',
    CONSTRAINT fk_delivery_order FOREIGN KEY (OrderID) REFERENCES Orders(OrderID)
        ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE INDEX idx_orders_date     ON Orders(OrderDate);
CREATE INDEX idx_orders_customer ON Orders(CustomerID);
