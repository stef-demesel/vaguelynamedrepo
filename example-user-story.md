# As a visitor, I want to create an account, so that I can log in to place an order

## Context

Customer registration is required to enable authenticated features such as ordering books, saving addresses, and viewing order history.

## Frontend

Page title: Create account
Add subtext "Already have an account? Login here" when the word "here" links to the login page.

The page must provide a registration form containing folloeing **required** fields

- email
- password
- first name
- last name
- street
- city
- postal code
- country

The frontend must:

- display all required fields clearly
- validate mandatory fields before submission
- validate email format
- show validation messages next to invalid fields
- submit the registration request to the backend
- show a success message or redirect the user appropriately after successful registration
- show backend validation errors if the request fails

### Wireframe

![register page](./register-wireframe.png)

Failed validation

![invalid use input](./Invalid-field-example.png)

## Backend

The backend must expose: `POST /customers` no authentication required.

The backend must:

- validate the request payload
- reject duplicate email addresses
- hash the password before storing it
- create:

  - the customer
  - the address
  - the customer-address relationship

- force `isAdmin` to `false` for public registration
- return the created customer data without exposing the password

See [API spec](./api-spec.yaml) for correct error formats.

![customer adress relation](./customer-database-tables.png)

## Acceptance Criteria

- The registration page displays all required fields.
- The user cannot submit the form if required fields are empty.
- The user sees clear validation messages when fields are missing or invalid.
- The email field is validated to ensure it has a correct format.
- When the user submits valid data, the account is successfully created.
- After successful registration, the user sees a confirmation message or is redirected appropriately.
- If the email is already in use, the user sees a clear error message.
- If the backend returns validation errors, they are displayed on the corresponding fields in the UI.
- The system automatically sets the account as a regular user (not admin), even if otherwise specified.
- The password is securely stored and never exposed in any response.

## Out of Scope

- Email verification is not included
- Password recovery is not included

[< back](./README.md)