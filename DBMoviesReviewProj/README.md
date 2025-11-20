# 🎬 Movie Review Web Application  
*A full-stack Node.js + MySQL application for browsing movies, managing watchlists, posting reviews, and rating films.*

This project was completed for **CS 340 (Introduction to Databases)** and redesigned here as a **portfolio-quality deliverable**. The site allows users to register, log in, browse movies, leave ratings and reviews, and curate personal watchlists.

---

## 📸 Database Diagrams

### **Entity–Relationship Diagram (ERD)**
<div align="center">
  <img src="assets/images/erd.png" width="600">
</div>

### **Relational Schema Diagram**
<div align="center">
  <img src="assets/images/relationalschema.png" width="600">
</div>

---

## 🚀 Features
- User registration & login  
- Movie browsing with average ratings  
- Add/edit ratings  
- Write reviews (auto‑creates a rating via trigger)  
- Manage personal watchlist (add/remove)  
- Session-based authentication  
- MySQL-backed persistent storage  

---

## 🛠️ Tech Stack
- **Node.js**, **Express.js**
- **MySQL / MariaDB**
- **Handlebars (views)**
- **HTML, CSS, JavaScript**

---

## ▶️ Running the App

### Install dependencies
```
npm install
```

### Import the database
```
mysql -u root -p < cs340_doerinry.sql
```

### Start the server
```
node diagnostic.js 3000
```

Visit:
```
http://localhost:3000
```

---

## 🗄️ SQL Logic Included
- Complex SELECT queries  
- INSERT, UPDATE, DELETE  
- Stored function: `get_average_rating()`  
- Triggers:
  - Remove movie from watchlist on rating insert  
  - Auto-create rating on review insert  

---

## 🌟 Lessons Learned
- Designing ERDs and relational schemas  
- Implementing SQL functions and triggers  
- Managing session-based authentication  
- Debugging SQL + Node.js integration  
- Structuring a full MVC-style web app  

---

## 🔮 Future Improvements
- Movie recommendations  
- Updated UI styling  
- Improved authentication  
- Admin dashboard  

---

## 📝 License
This project was originally completed for **CS 340: Databases** at OSU and is published here for **portfolio demonstration only**.
