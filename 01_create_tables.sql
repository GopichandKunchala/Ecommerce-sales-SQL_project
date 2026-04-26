CREATE TABLE Categories (
	category_id INT AUTO_INCREMENT PRIMARY KEY,
	category_name VARCHAR(100) NOT NULL UNIQUE
);


CREATE TABLE Customers (
	Customer_id INT AUTO_INCREMENT PRIMARY KEY,
	full_name VARCHAR(50) NOT NULL,
	email VARCHAR(100) NOT NULL UNIQUE,
	city VARCHAR(100),
	state VARCHAR(100),
	registration_date DATE NOT NULL 
);


CREATE TABLE Products ( 
	product_id INT AUTO_INCREMENT PRIMARY KEY,
	Category_id INT  NOT NULL,
	Product_name VARCHAR(100) NOT NULL,
	Unit_price DECIMAL(10,2) NOT NULL CHECK(Unit_price > 0),
	Stock_quantity INT NOT NULL DEFAULT 0,
	FOREIGN KEY (Category_id) REFERENCES Categories(Category_id) 
);


CREATE TABLE ORDERS (
	Order_id INT AUTO_INCREMENT PRIMARY KEY,
	Customer_id INT NOT NULL,
	Order_date DATE NOT NULL,
	Status ENUM('Completed', 'Pending', 'Cancelled', 'Returned') NOT NULL DEFAULT 'Completed',
	Total_amount DECIMAL(10,2) NOT NULL,
	FOREIGN KEY (Customer_id) REFERENCES Customers(Customer_id)
);


CREATE TABLE Order_items ( 
	Item_id INT AUTO_INCREMENT PRIMARY KEY,
	Order_id INT NOT NULL,
	Product_id INT NOT NULL,
	Quantity INT NOT NULL CHECK (Quantity > 0),
	Unit_price DECIMAL(10,2) NOT NULL,
	Sub_total DECIMAL(10,2) GENERATED ALWAYS AS (quantity * unit_price) STORED,
	FOREIGN KEY (Order_id) REFERENCES Orders(Order_id),
	FOREIGN KEY (Product_id) REFERENCES Products(Product_id)
);



