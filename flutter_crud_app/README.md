# Flutter CRUD App — CRUD Ostad Product Manager

A complete Flutter application implementing full CRUD (Create, Read, Update,
Delete) against the **CRUD Ostad** REST API.

## API used

```
Base URL: https://crud-api-ostad-live.onrender.com/api/v1

GET   /ReadProduct                 -> list all products
GET   /ReadProductById/:id         -> single product
POST  /CreateProduct               -> create a product
POST  /UpdateProduct/:id           -> update a product   (this API uses POST, not PUT)
GET   /DeleteProduct/:id           -> delete a product   (this API uses GET, not DELETE)
```

> ⚠️ Note: the update and delete endpoints in this API don't follow strict
> REST verb conventions (update is `POST`, delete is `GET`). The app is
> wired to match exactly what's in the Postman collection you provided,
> not the "textbook" REST verbs — that's intentional, not a bug.

Product JSON shape:
```json
{
  "_id": "65abe919f68794d36c5b7ffa",
  "ProductName": "Moto G96",
  "ProductCode": 754,
  "Img": "https://...",
  "Qty": 10,
  "UnitPrice": 27000,
  "TotalPrice": 270000
}
```

Since the collection didn't include sample responses, `ApiService` parses
the list/object out of several common wrapper shapes (`data`, `products`,
a bare array, etc. — see `_extractList` / `_extractObject` in
`lib/services/api_service.dart`). If the live API returns something the
parser doesn't recognize, the error state will show the raw failure — send
me a sample response and I'll tighten the parsing to match exactly.

## What's implemented

| Requirement | Where |
|---|---|
| GET — retrieve & display data | `ReadProduct` → `lib/screens/product_list_screen.dart` |
| POST — add new data | `CreateProduct` → `lib/screens/product_form_screen.dart` |
| POST (Update) — update existing data | `UpdateProduct/:id` → `product_form_screen.dart` |
| DELETE (GET) — remove data | `DeleteProduct/:id` → confirm dialog + optimistic UI in `product_list_screen.dart` |
| UI built from the API | Product list (image, name, code, qty, prices), Add/Edit form |
| Loading & error states | Spinner while loading, retry card on failure, inline form errors, snackbars |
| Refresh after CRUD | List re-fetches after create/update; delete updates the list immediately with rollback on failure |

## Getting started

```bash
flutter pub get
flutter run
```

**Heads up:** the API is hosted on Render's free tier, which spins down
when idle. The **first** request after inactivity can take 20–50 seconds
to respond — the app's timeout is set to 20s to accommodate this, but if
you see a timeout error on first launch, just tap "Try Again" once the
server has woken up.

## Project structure

```
lib/
├── main.dart                        # App entry point
├── models/
│   └── product_model.dart           # Product model + JSON (de)serialization
├── services/
│   └── api_service.dart             # All HTTP calls to CRUD Ostad API
├── screens/
│   ├── product_list_screen.dart     # List + loading/error states + delete
│   └── product_form_screen.dart     # Add/Edit form (Create/Update), live Total Price
└── widgets/
    └── product_card.dart            # List item UI with product image
```

## Notes on error handling

- All API calls run through `try/catch` with a custom `ApiException`,
  covering timeouts (important given the free-tier cold start), network
  failures, and non-2xx status codes.
- The list screen shows a retry button on failure instead of a blank screen.
- Delete is optimistic (removes from the list immediately) and rolls back
  with an error snackbar if the server call fails.
- The form validates required fields and numeric fields client-side, and
  surfaces server-side errors inline. Total Price is auto-calculated from
  Qty × Unit Price as you type.

## Screenshots

Run the app and capture: the product list (loading, loaded, empty, error
states), the add form, the edit form, and a delete confirmation, per the
submission requirements.
