CREATE TABLE Books (
    BookId INT IDENTITY NOT NULL,
    Title NVARCHAR(255) NOT NULL,
    Description NVARCHAR(MAX),
    ISBN NVARCHAR(20) UNIQUE,
    Price DECIMAL(10,2) NOT NULL,
    PublishedDate DATE,
    PublisherId INT,
    CreatedAt DATETIME2 DEFAULT GETDATE(),
    UpdatedAt DATETIME2 DEFAULT GETDATE(),
    CONSTRAINT PK_Books PRIMARY KEY (BookId)
);

CREATE TABLE Publishers (
    PublisherId INT IDENTITY PRIMARY KEY,
    Name NVARCHAR(255) NOT NULL
);

ALTER TABLE Books
ADD CONSTRAINT FK_Books_Publishers
FOREIGN KEY (PublisherId) REFERENCES Publishers(PublisherId);

CREATE TABLE Genres (
    GenreId INT IDENTITY PRIMARY KEY,
    Name NVARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE BookGenres (
    BookId INT NOT NULL,
    GenreId INT NOT NULL,
    PRIMARY KEY (BookId, GenreId),
    FOREIGN KEY (BookId) REFERENCES Books(BookId),
    FOREIGN KEY (GenreId) REFERENCES Genres(GenreId)
);

CREATE TABLE Authors (
    AuthorId INT IDENTITY PRIMARY KEY,
    FirstName NVARCHAR(100),
    LastName NVARCHAR(100),
    Bio NVARCHAR(MAX)
);

CREATE TABLE BookAuthors (
    BookId INT NOT NULL,
    AuthorId INT NOT NULL,
    PRIMARY KEY (BookId, AuthorId),
    FOREIGN KEY (BookId) REFERENCES Books(BookId),
    FOREIGN KEY (AuthorId) REFERENCES Authors(AuthorId)
);

CREATE TABLE Addresses (
    AddressId INT IDENTITY PRIMARY KEY,
    Street NVARCHAR(255) NOT NULL,
    City NVARCHAR(100) NOT NULL,
    PostalCode NVARCHAR(20) NOT NULL,
    Country NVARCHAR(100) NOT NULL,
    CreatedAt DATETIME2 DEFAULT GETDATE()
);

CREATE TABLE Customers (
    CustomerId INT IDENTITY PRIMARY KEY,
    Email NVARCHAR(255) NOT NULL UNIQUE,
    FirstName NVARCHAR(100),
    LastName NVARCHAR(100),
    CreatedAt DATETIME2 DEFAULT GETDATE()
);

ALTER TABLE Customers
ADD PasswordHash NVARCHAR(255) NOT NULL,
    PasswordSalt NVARCHAR(255) NOT NULL,
    IsActive BIT DEFAULT 1,
    LastLoginAt DATETIME2 NULL;


CREATE TABLE CustomerAddresses (
    CustomerId INT NOT NULL,
    AddressId INT NOT NULL,
    IsDefault BIT DEFAULT 0,
    PRIMARY KEY (CustomerId, AddressId),
    FOREIGN KEY (CustomerId) REFERENCES Customers(CustomerId),
    FOREIGN KEY (AddressId) REFERENCES Addresses(AddressId)
);

CREATE TABLE Orders (
    OrderId INT IDENTITY PRIMARY KEY,
    CustomerId INT NOT NULL,
    OrderDate DATETIME2 DEFAULT GETDATE(),
    Status NVARCHAR(50) NOT NULL, -- e.g. Pending, Paid, Shipped
    TotalAmount DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (CustomerId) REFERENCES Customers(CustomerId)
);

ALTER TABLE Orders
ADD ShippingAddressId INT NOT NULL,
    FOREIGN KEY (ShippingAddressId) REFERENCES Addresses(AddressId);

CREATE TABLE OrderItems (
    OrderItemId INT IDENTITY PRIMARY KEY,
    OrderId INT NOT NULL,
    BookId INT NOT NULL,
    Quantity INT NOT NULL,
    UnitPrice DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (OrderId) REFERENCES Orders(OrderId),
    FOREIGN KEY (BookId) REFERENCES Books(BookId)
);

CREATE INDEX IX_Books_Title ON Books(Title);
CREATE INDEX IX_Books_ISBN ON Books(ISBN);
CREATE INDEX IX_Books_PublisherId ON Books(PublisherId);

CREATE INDEX IX_BookGenres_GenreId ON BookGenres(GenreId);
CREATE INDEX IX_BookAuthors_AuthorId ON BookAuthors(AuthorId);

CREATE INDEX IX_Books_Price_PublishedDate ON Books(Price, PublishedDate);

CREATE TABLE Inventory (
    BookId INT PRIMARY KEY,
    QuantityAvailable INT NOT NULL DEFAULT 0,
    QuantityReserved INT NOT NULL DEFAULT 0,
    LastUpdated DATETIME2 DEFAULT GETDATE(),
    FOREIGN KEY (BookId) REFERENCES Books(BookId)
);

CREATE TABLE InventoryTransactions (
    TransactionId INT IDENTITY PRIMARY KEY,
    BookId INT NOT NULL,
    Quantity INT NOT NULL, -- +incoming / -outgoing
    TransactionType NVARCHAR(50) NOT NULL, 
    -- e.g. PURCHASE, ORDER, ADJUSTMENT
    ReferenceId INT NULL, -- e.g. OrderId or DeliveryId
    CreatedAt DATETIME2 DEFAULT GETDATE(),
    FOREIGN KEY (BookId) REFERENCES Books(BookId)
);

CREATE TABLE Deliveries (
    DeliveryId INT IDENTITY PRIMARY KEY,
    ExpectedDate DATE NOT NULL,
    Status NVARCHAR(50) NOT NULL, -- Planned, Shipped, Delivered
    CreatedAt DATETIME2 DEFAULT GETDATE()
);

CREATE TABLE DeliveryItems (
    DeliveryItemId INT IDENTITY PRIMARY KEY,
    DeliveryId INT NOT NULL,
    BookId INT NOT NULL,
    Quantity INT NOT NULL,
    FOREIGN KEY (DeliveryId) REFERENCES Deliveries(DeliveryId),
    FOREIGN KEY (BookId) REFERENCES Books(BookId)
);

CREATE INDEX IX_Inventory_BookId ON Inventory(BookId);
CREATE INDEX IX_InventoryTransactions_BookId ON InventoryTransactions(BookId);
CREATE INDEX IX_DeliveryItems_BookId ON DeliveryItems(BookId);
CREATE INDEX IX_Deliveries_ExpectedDate ON Deliveries(ExpectedDate);

CREATE TABLE SystemSettings (
    SettingKey NVARCHAR(100) PRIMARY KEY,
    SettingValue NVARCHAR(100) NOT NULL
);

INSERT INTO SystemSettings (SettingKey, SettingValue)
VALUES ('DEFAULT_DELIVERY_DAYS', '7');

INSERT INTO SystemSettings (SettingKey, SettingValue)
VALUES ('SHIPPING_COST', '4.99');

ALTER TABLE Customers
ADD IsAdmin BIT DEFAULT 0;

ALTER TABLE Orders
ADD ShippingCost DECIMAL(10,2) NOT NULL DEFAULT 0;