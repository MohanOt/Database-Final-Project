🛒 E-commerce Database Management System (DBMS)
![Ecommerce ER Diagram](mystore.png)
![Dbeaver Workbench](dbeaver.png)
## 📌 Project Overview
This project implements a **full-featured relational Database Management System (DBMS)** for an **E-commerce Store** using **MySQL**.  
It is designed to handle core e-commerce functionality including:

- User accounts and roles
- Product and category management
- Orders and payments
- Inventory tracking
- Wishlists and reviews

The schema demonstrates **best practices** in relational database design with **constraints**, **indexes**, and **relationships** (one-to-one, one-to-many, many-to-many).

---

## 📂 Repository Contents
- `ecommerce_schema.sql` → Main SQL script to create the database, tables, constraints, and sample seed data.
- `README.md` → Documentation for setup, usage, and project overview.

---

## 🗄️ Database Schema Features
- **Users & Roles**: Authentication system with customer/admin roles.  
- **Products**: Products with suppliers, categories, images, and inventory tracking.  
- **Orders**: Orders with multiple items, payments, and shipping addresses.  
- **Wishlists**: Customers can save products for later.  
- **Reviews**: Product ratings and reviews from users.  
- **Constraints**: Primary keys, foreign keys, unique, not null, check constraints.  
- **Relationships**:
  - One-to-Many: Users → Orders, Products → Images, Orders → Items
  - Many-to-Many: Products ↔ Categories, Wishlists ↔ Products
  - One-to-One: Orders ↔ Payments (loosely, supports retries)

---

## ⚙️ Setup Instructions

### 1️⃣ Prerequisites
- MySQL 8.x (or compatible MariaDB version)
- MySQL client or GUI (phpMyAdmin, MySQL Workbench, DBeaver)

### 2️⃣ Installation
Clone the repository:
```bash
git clone https://github.com/MohanOt/your-repo-name.git
cd your-repo-name
Import the SQL schema:

bash
Copy code
mysql -u root -p < ecommerce_schema.sql
3️⃣ Verify
Log into MySQL and check:

sql
Copy code
USE mystore_db;
SHOW TABLES;
You should see all tables created (users, products, orders, etc.).

🚀 Example Queries
Get all products in Electronics
sql
Copy code
SELECT p.name, p.price
FROM products p
JOIN product_categories pc ON p.product_id = pc.product_id
JOIN categories c ON pc.category_id = c.category_id
WHERE c.name = 'Electronics';
Get all orders by a user
sql
Copy code
SELECT o.order_number, o.status, o.total_amount
FROM orders o
JOIN users u ON o.user_id = u.user_id
WHERE u.email = 'alice@example.com';
Inventory check
sql
Copy code
SELECT p.name, i.quantity
FROM products p
JOIN inventory i ON p.product_id = i.product_id
WHERE i.quantity < i.restock_threshold;
📖 Use Cases
This schema can be adapted for:

E-commerce platforms

Inventory management

Order tracking systems

Online retail analytics

🛠️ Future Improvements
Add stored procedures (e.g., automatic stock decrement on order).

Add triggers (e.g., prevent orders if stock = 0).

Add views for reporting dashboards.

Extend with API backend for a full-stack application.

📜 License
This project is open-source and available under the MIT License.

👨‍💻 Author
Mohan Otieno
📧 Email: otienomohan678@gmailcom
🔗 GitHub: MohanOt