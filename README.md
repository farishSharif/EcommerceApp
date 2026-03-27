# 🛍️ E-Commerce App with Supabase

## 📘 Introduction
This is an **E-Commerce** application built with **Flutter** and **Supabase**. The app allows users to register, log in, view products, add to cart, favorite products, and process payments.

---

## 🚀 Features
- 🔐 **Authentication**: Register, login, forgot password.
- 🏠 **Home Screen**: Display categories, featured products, best sellers.
- ❤️ **Favorite Products**: Save favorite products list.
- 🛒 **Cart Management**: Add, remove, update products in the cart.
- 💳 **Payment Integration** (Paymob): Integrate online payment gateway.
- 👤 **User Profile**: View and edit personal information.
- 🔎 **Search Products**: Search products by name or category.
- 💬 **Product Details & Reviews**: Display description, color, size, and product reviews.
- 🎬 **Splash Screen**: Start screen displaying the app logo.

---

## 🧱 Project Structure
```
E-Commerce-App/
│   main.dart
│
├───core
│   ├───components          # Common widgets like Button, Card, TextField, etc.
│   ├───functions           # Utility functions like format, navigation, API service
│   └───models              # Data models (User, Product, Purchase, etc.)
│
└───views
    ├───auth                # Register, Login, Forgot Password
    ├───cart                # Shopping cart
    ├───favorite            # Favorite products
    ├───home                # Home page
    ├───product_details     # Product details
    ├───profiles            # User profile
    └───splash              # Splash screen
```

---

## 🧰 Technologies Used
| Technology | Description |
|------------|-------|
| **Flutter** | Build cross-platform interfaces |
| **Dart** | Primary programming language |
| **Supabase** | Backend: Auth, Database, Storage |
| **Cubit / BLoC** | State management |
| **Paymob API** | Payment gateway |
| **Dio** | API calls |
| **CachedNetworkImage** | Optimize product image display |

---

## ⚙️ Setup
### 1️⃣ Clone the project
```bash
git clone https://github.com/Vuonggba1403/EcommerceApp_Supabase
```

### 2️⃣ Install dependencies
```bash
flutter pub get
```

### 3️⃣ Configure Supabase & Paymob
- Create a project on **Supabase** and get the URL + Key in `sensitive_data.dart`
- Create a **Paymob** account and add the API key in the configuration file

### 4️⃣ Run the application
```bash
flutter run
```

---

## 📸 Screenshots
![Home Screen](assets/screenshots/home.png)
![Login Screen](assets/screenshots/login.png)
![Register Screen](assets/screenshots/register.png)
![Favorite Screen](assets/screenshots/favorite.png)
![Comment and Rate Screen](assets/screenshots/comment&rate.png)
![ProductDetail Screen](assets/screenshots/productdetail.png)
