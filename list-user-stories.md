# Customer stories

As a visitor I want to browse the available books so that I can discover products.
As a visitor I want to search and filter books by title, author, genre, publisher, price, and stock status so that I can find relevant books quickly.
As a visitor I want to view detailed information for a book so that I can decide whether to buy it.
As a visitor I want to see whether a book is in stock and when it can be delivered so that I know when I can receive it.
As a visitor I want to create an account so that I can log in to place an order.
As a customer I want to log in so that I can access my account and protected features.
As a customer I want to log out so that my session is ended securely.
As a customer I want to add a new address so that I can choose where my books should be delivered.
As a customer I want to place an order for one or more books so that I can buy them.
As a customer I want to see an overview of my past and current orders so that I can track my purchases.
As a customer I want to view the full details of a specific order so that I can check items, pricing, and delivery information.

# Administrator stories

As an administrator I want to add a new book so that it becomes available in the catalog.
As an administrator I want to view all customer orders so that I can monitor store activity and order flow.
As an administrator I want to create another administrator account so that admin responsibilities can be shared.

# Technical stories

As the system I want to distinguish between regular customers and administrators so that protected actions are only available to authorized users.
As the system I want to a way to validate all incoming data so that invalid requests are rejected consistently.
As the system I want to return structured error responses so that frontend and API consumers can handle failures consistently.
As the system I want to calculate book availability from inventory, planned deliveries, and fallback rules so that delivery information is reliable.
As the system I want to store unit price and shipping cost on the order at creation time so that historical totals remain unchanged.
As the system I want regular customers to see only their own orders and administrators to see all orders so that data access is controlled correctly.

[< back](./README.md)