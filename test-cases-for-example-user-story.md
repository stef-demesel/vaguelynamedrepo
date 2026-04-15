# Customer Registration

---

## Successful registration with valid data

### Preconditions

Email is not already registered

### Steps

1. Open registration page
2. Enter valid data in all fields
    - Email: unique, valid email format, maximum length 255
    - Password: minimum length 8, maximum length 255
    - First name: maximum length 100
    - Last name: maximum length 100
    - Street: maximum length 255
    - City: maximum length 100
    - Postal code: maximum length 20
    - Country: maximum length 100
3. Submit the form

### Expected Result

- Account is created
- Default address is created
- API returns `201 Created`
- User sees success message or is redirected

---

## Missing required fields

### Steps

1. Open registration page
2. Leave required fields empty
3. Submit form

### Expected Result

- Form is not submitted
- Validation messages are shown for each missing field

---

## Invalid email format

### Steps

1. Enter email: `invalid-email`
2. Fill other fields correctly
3. Submit form

### Expected Result

- Validation error shown for email
- Request is not sent to backend

---

## Password does not meet requirements

### Steps

1. Enter a short password
2. Submit form

### Expected Result

- Validation error shown for password

---

## Backend validation errors

### Steps

1. Submit request with invalid data directly to the backend

### Expected Result

- API returns `400 Bad Request`
- Returned body contains validation messages for each invalid field
- The returned validation errors are in the correct format

---

## Registration with existing email

### Preconditions

- Email already exists in the system

### Steps

1. Submit registration with existing email

Expected Result

- API returns `409 Conflict`
- UI shows clear error message

---

## Attempt to register as admin

### Steps

1. Submit request with `isAdmin = true`

### Expected Result

- Account is created as a regular user
- No admin privileges are granted

---

## Password is not exposed

### Steps

1. Register a new user
2. Inspect API response

Expected Result

- Password is not included in response
- Password is stored securely (hashed)

---

## Maximum length input values

### Steps

1. Enter maximum length values in fields
2. Submit form

### Expected Result

- Request succeeds if within limits
- No truncation or system errors

---

## Special characters in input

### Steps

1. Enter values containing special characters
2. Submit form

### Expected Result

- Input is accepted
- Data is stored correctly

---

## Multiple rapid submissions

### Steps

1. Click submit multiple times rapidly

### Expected Result

- Only one account is created
- Duplicate requests are handled safely

---

[< back](./README.md)