# ChillChain

ChillChain is a cold-chain logistics platform that connects farmers/customers, storage vendors, and delivery partners while tracking temperature end-to-end.

It includes a Flutter application (mobile/web/desktop) and a Node.js API service. 

## Live Demo
- Live link: [Coming soon](#)

## Problem & Solution

- Problem: Temperature-sensitive goods (produce, dairy, meat, pharmaceuticals) require reliable storage and monitored transport to prevent spoilage and loss.
- Solution: A unified platform where vendors manage cold-storage facilities and inventory, customers discover and book storage, and delivery partners fulfill orders with continuous temperature visibility and alerts.

## Key Capabilities

- Facility discovery, details, and booking
- Inventory management with temperature requirements
- Order lifecycle tracking (pending → confirmed → in-transit → delivered)
- Temperature logs and alerts for out-of-range readings
- Vendor dashboard for facilities, compartments, and expiring items

## Architecture Overview

- Frontend: Flutter (Dart) with Provider for state management
- Backend: Node.js (Express) with MongoDB (Mongoose), JWT authentication
- Realtime: Socket.IO for live updates
- Email: Nodemailer for notifications

Refer to:
- `API_DOCUMENTATION.md` for REST endpoints
- Postman collection `chillchain-api-tests.postman_collection.json`

## Domain Model Highlights

- Storage Facility: owner, address, compartments, pricing, verification
- Storage Booking: user, facility/compartment, dates, items, status
- Order: customer, vendor, items, delivery status, temperature logs
- Temperature Zones: ambient, cool, chilled, frozen

## Temperature Zones

- Frozen (≈ -25°C to -18°C): long-term frozen storage
- Chilled (≈ 0°C to 4°C): dairy, meat, fish
- Cool (≈ 8°C to 15°C): fruits, vegetables, chocolate
- Ambient (≈ 15°C to 25°C): insulated but not actively cooled


## Project Layout (high level)

```
lib/                     # Flutter app source
chillchain-backend/      # Node.js/Express API
API_DOCUMENTATION.md     # API reference
*.postman_collection.json# Postman tests
```

