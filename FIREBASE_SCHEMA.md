# Shared Firebase product catalog

Both apps should use the Firebase project `opti-cart-e3194` and the top-level
Cloud Firestore collection `products`. Each document ID is the product ID.

| Field | Type | Written by | Used for |
| --- | --- | --- | --- |
| `name` | string | Admin | Product title |
| `title` | string | Admin alias | Name expected by opti_cart's current product UI |
| `brand` | string | Admin | Brand label |
| `category` | string | Admin | Category / browse filter |
| `sku` | string | Admin | Seller inventory identifier |
| `description` | string | Admin | Product description |
| `price` | number | Admin | Current selling price |
| `discountPrice` | number | Admin alias | Selling price expected by opti_cart's current product UI |
| `originalPrice` | number | Admin | MRP / crossed-out price |
| `stock` | integer | Admin | Available quantity |
| `imageUrls` | array of strings | Admin | Product photos; first URL is the cover |
| `imageUrl` | string | Admin alias | Cover URL expected by opti_cart's current product UI |
| `imagePublicIds` | array of strings | Admin | Cloudinary asset IDs for later cleanup |
| `imageProvider` | string | Admin | Image host (`cloudinary`) |
| `sellerId` | string | Admin/auth | Seller ownership |
| `active` | boolean | Admin | Publish state; buyers should only list `true` |
| `deliveryLabel` | string | Admin/default | Buyer delivery promise |
| `returnDays` | integer | Admin | Return window |
| `isGenuine` | boolean | Admin | Genuine-product badge |
| `rating` | number | Buyer/review system | Average rating, initially `0` |
| `reviewCount` | integer | Buyer/review system | Review count, initially `0` |
| `createdAt` | Firestore timestamp | Admin | Creation time |
| `updatedAt` | Firestore timestamp | Admin | Last update; admin catalog ordering |

Ratings and review counts belong to the buyer review flow. They are initialized
to zero by the admin app and should be updated by trusted review logic rather
than seller edits. The admin form currently uploads one selected photo and
writes it as the shared `imageUrls` array so the schema can support multiple
photos.

## Buyer app integration status (checked against OPTI_CART.zip)

The latest uploaded opti_cart source does not currently subscribe to Firestore
products. `lib/screens/Home/home_screen.dart` builds its catalog only from
`mProduct_details` in `lib/json_data/dumy_products.dart`. Therefore, admin
product writes alone cannot make a product appear in that app or on the
friend's device. The buyer app must restore a live query to
`products.where('active', isEqualTo: true)` and map each Firestore document into
its UI model. Use `doc.id` as the stable product identity, `name` (or `title`)
as the title, `originalPrice` as the crossed-out price, `price` (canonical) as
the selling price, and the first `imageUrls` value (or `imageUrl`) as the cover
photo. The admin also writes the compatible title, discountPrice, and imageUrl
aliases. When adapting a document, use `originalPrice` for the UI's MRP `price`
and `discountPrice` for its sale `discountPrice`; otherwise its static-demo
pricing convention will display the wrong values.

The current buyer checkout writes to the top-level `orders` collection. Its
order fields include `userId`, `userEmail`, `userName`, `items`, `itemCount`,
`totalAmount`, `paymentMethod`, `status`, and `createdAt`. The line items only
include an app-local `id`, title, price, quantity, and imageUrl. They do not
include the Firestore product document ID or seller UID. The admin reads
`seller_orders` documents with `sellerId`, so it cannot safely associate these
current `orders` with a seller. For seller-scoped orders, checkout must create
one `seller_orders` document per seller, with that seller's UID, the buyer
fields, and line items containing Firestore product IDs; the admin's existing
rules and screens are built around that contract.

The buyer currently records a `paymentMethod` label and order total; the
uploaded source does not provide a payment transaction/reference ID or a
separate payment status. The admin cannot show gateway settlement/payment
details until the buyer/payment integration writes those fields.

The product screen listens to Firestore product documents, so a changed
`products/{productId}.stock` value appears live in the admin app. The admin now
listens to its seller-scoped order stream and atomically decrements the product
stock by the order item's quantity while marking the order as adjusted. This is
idempotent across admin app restarts and multiple signed-in admin devices. If
an adjusted order is cancelled, the admin restores its quantity once.

This client-side sync runs when a seller is signed in and the admin app is
connected; if the app was closed at checkout, pending orders are processed when
the seller next opens it. The current rules validate that stock is sufficient
when an order is created, but the buyer checkout may also decrement stock. If
it does so without setting `inventoryAdjusted`, this admin sync will deduct a
second time. The order writer and admin must use one inventory decrement owner.
The inventory marker rules below must be published for this sync to work.

## Seller data ownership

Seller sign-in uses Firebase Authentication email/password accounts. Every
product stores the authenticated seller UID in `sellerId`; the admin catalog,
orders, customers, and dashboard query only records owned by that UID. Product
photos are uploaded to Cloudinary using the configured unsigned upload preset.
Firestore stores the Cloudinary URL in `imageUrls` and its asset ID in
`imagePublicIds`; the buyer app reads the URL from `imageUrls`.

When the buyer app is updated to the shared seller-order contract, buyers who
are signed in create seller-scoped `seller_orders` documents. Each record
includes the buyer ID and contact fields plus only that seller's product line.
Seller order reads and status changes are limited to the matching seller UID.
Customer summaries are derived from those seller order records.

## Firebase setup to finish in Console

The supplied `google-services.json` registers package
`com.example.opti_cart_`. The admin Android ID is `com.example.opticart_admin`.
Register that second Android app in the same Firebase project and use its
generated Firebase options for production builds. Keep each app's Android
application ID unique. Enable the Email/Password provider in Firebase
Authentication and Cloud Firestore. Deploy the included `firestore.rules` and
`firestore.indexes.json` to the `opti-cart-e3194` project before using seller
accounts. Never use open test-mode rules for the shared catalog. Product image
files are hosted by Cloudinary; Firestore stores only their URLs and public
asset IDs.

Before deploying, review and merge these rules with any existing rules in the
shared project. From this folder, the Firebase CLI deploy command is
`firebase deploy --only firestore:rules,firestore:indexes`.

The latest uploaded buyer app writes orders to `orders` and does not yet create
seller-scoped records; see the integration status above. Cloudinary unsigned
upload presets are public client configuration; restrict the preset to image
formats and monitor the account usage. Deleting a product removes its Firestore
document, but does not delete the image from Cloudinary; remove unused assets
in the Cloudinary console.
