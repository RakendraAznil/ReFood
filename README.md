# ReFood

ReFood is a Flutter demo for connecting campus food tenants with customers who want discounted surplus food.

## Current login and tenant flow

- Register as a customer or tenant with a name, email, phone number, and password.
- Tenant registration also requires a store name and location. New tenant accounts wait for admin approval before opening the catalog.
- The admin review page can approve or reject pending tenant registrations.
- Approved tenants can manage a local food catalog; customer accounts open the customer home page.
- Sign-in uses the email and password to identify the account role automatically. Role selection is only shown during registration (customer or tenant).

The current authentication and catalog data are held in app memory and reset when the app restarts. This is a frontend demo, not production authentication. The PRD's Laravel API, Sanctum tokens, database persistence, and server-side role authorization still need to be implemented in the backend.

### Demo admin account

- Email: `admin@refood.test`
- Password: `admin123`

Run the app with `flutter run` from this directory.
