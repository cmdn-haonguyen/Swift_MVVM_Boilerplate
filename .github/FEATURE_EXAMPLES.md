# `/generate-feature` Command - Real-World Examples

This document provides copy-paste ready examples for common feature types using the `/generate-feature` command.

---

## 📋 Table of Contents

1. [Simple Display (Read-Only)](#1-simple-display-read-only)
2. [Edit Form with Validation](#2-edit-form-with-validation)
3. [List with Pagination](#3-list-with-pagination)
4. [CRUD Operations](#4-crud-operations)
5. [Settings (Local Storage)](#5-settings-local-storage)
6. [Search & Filter](#6-search--filter)
7. [Multi-Step Form](#7-multi-step-form)
8. [Real-time Updates](#8-real-time-updates)
9. [Dashboard with Widgets](#9-dashboard-with-widgets)
10. [E-commerce Cart](#10-e-commerce-cart)

---

## 1. Simple Display (Read-Only)

**Use Case**: View user profile (no editing)

### Command:
```
/generate-feature UserProfile

Requirements:
- API: GET /api/v1/user/{userId}
- Display: avatar, name, email, bio, joinedDate, followerCount, followingCount
- Actions: Follow/Unfollow button, Message button
- Navigation: Tap to view full image
```

### What Gets Generated:
- `UserProfile` entity with all fields
- `FetchUserProfileUseCase` for fetching data
- `UserProfileViewModel` with loading/error states
- `UserProfileView` with beautiful profile layout
- Tests for all components

---

## 2. Edit Form with Validation

**Use Case**: Edit user profile with validation

### Command:
```
/generate-feature EditProfile

Requirements:
- API: PUT /api/v1/user/profile
- Request body: { name, bio, avatar }
- Fields to edit:
  * Name: Text field (required)
  * Bio: Text area (optional)
  * Avatar: Image picker
- Display: Pre-filled with current values
- Actions: Save, Cancel, Upload photo
- Validations:
  * Name: Required, 2-50 characters, no special chars
  * Bio: Optional, max 500 characters
  * Avatar: JPG/PNG only, max 5MB
- Error Handling:
  * 400: Validation error
  * 413: Image too large
  * 500: Server error
```

### What Gets Generated:
- `UpdateProfileUseCase` with validation logic
- `EditProfileViewModel` with form validation
- `EditProfileView` with text fields and image picker
- Validation helpers
- Image upload handling
- Complete test suite

---

## 3. List with Pagination

**Use Case**: Product listing with infinite scroll

### Command:
```
/generate-feature ProductList

Requirements:
- API: GET /api/v1/products?page={page}&limit=20
- Response: { products: [...], hasMore: bool, nextPage: int }
- Display per product:
  * Thumbnail image
  * Title
  * Price (formatted with currency)
  * Rating (stars)
  * Stock status badge
- Actions:
  * Pull to refresh
  * Load more on scroll (infinite)
  * Tap product to view details
  * Add to cart button
- Pagination: Page-based, 20 items per page
- Loading: Show skeleton loaders
- Empty state: "No products found"
```

### What Gets Generated:
- `Product` entity
- `FetchProductsUseCase` with pagination support
- `ProductListViewModel` with infinite scroll logic
- `ProductListView` with List and loading states
- `ProductCardView` component
- Skeleton loader views
- Pagination tests

---

## 4. CRUD Operations

**Use Case**: Task manager with create, read, update, delete

### Command:
```
/generate-feature TaskManager

Requirements:
- APIs:
  * GET /api/v1/tasks - List all tasks
  * GET /api/v1/tasks/{id} - Get single task
  * POST /api/v1/tasks - Create new task
  * PUT /api/v1/tasks/{id} - Update task
  * DELETE /api/v1/tasks/{id} - Delete task
- Task fields: title, description, dueDate, priority, isCompleted
- Display:
  * List view: title, due date, priority badge, completion checkbox
  * Detail view: All fields with edit button
- Actions:
  * Add new task (+ button)
  * Edit task (tap to edit)
  * Delete task (swipe to delete)
  * Toggle completion (checkbox)
  * Filter by: All, Completed, Pending
  * Sort by: Due date, Priority, Created date
- Validations:
  * Title: Required, 3-100 characters
  * Due date: Must be future date
  * Priority: Low/Medium/High
- Business Rules:
  * Cannot delete completed tasks > 30 days old
  * Auto-sort by due date
  * Show overdue badge if past due date
```

### What Gets Generated:
- `Task` entity with all fields
- 5 UseCases: Fetch, FetchSingle, Create, Update, Delete
- `TaskManagerViewModel` with CRUD operations
- `TaskListView` with filtering and sorting
- `TaskDetailView` for viewing/editing
- `AddTaskView` for creating new tasks
- Complete test coverage

---

## 5. Settings (Local Storage)

**Use Case**: App settings stored locally

### Command:
```
/generate-feature AppSettings

Requirements:
- No API (use UserDefaults)
- Settings sections:
  
  1. Appearance:
     - Theme: Light / Dark / System (enum)
     - Accent Color: Blue / Green / Red / Purple
  
  2. Notifications:
     - Enable Notifications: Toggle
     - Email Notifications: Toggle
     - Push Notifications: Toggle
  
  3. Privacy:
     - Analytics: Toggle
     - Crash Reports: Toggle
  
  4. About:
     - App Version (read-only)
     - Privacy Policy (link)
     - Terms of Service (link)

- Actions:
  * Save settings automatically on change
  * Reset to defaults button
  * Clear cache button (with confirmation)
  
- Storage:
  * UserDefaults with keys: "app.theme", "app.accentColor", etc.
  * Observe changes and apply immediately
```

### What Gets Generated:
- `AppSettings` entity
- `SettingsRepository` using UserDefaults
- `SaveSettingsUseCase`, `LoadSettingsUseCase`, `ResetSettingsUseCase`
- `AppSettingsViewModel` with reactive updates
- `AppSettingsView` with sections and toggles
- Settings persistence logic
- Tests with mocked UserDefaults

---

## 6. Search & Filter

**Use Case**: Product catalog with search and filters

### Command:
```
/generate-feature ProductCatalog

Requirements:
- API: GET /api/v1/products?search={query}&category={cat}&priceMin={min}&priceMax={max}&sort={field}&order={asc|desc}&page={page}
- Display per product: image, title, price, rating, category badge
- Search:
  * Search bar at top
  * Debounce: 300ms
  * Min characters: 2
  * Clear button
- Filters:
  * Category: All, Electronics, Clothing, Books, Home (multi-select)
  * Price Range: Slider (0 - 1000)
  * Rating: 1-5 stars minimum
  * In Stock Only: Toggle
- Sort Options:
  * Price: Low to High, High to Low
  * Rating: High to Low
  * Newest First
  * Best Selling
- Actions:
  * Apply filters button
  * Clear filters button
  * Pull to refresh
  * Infinite scroll
  * Tap product to view details
- UI:
  * Show active filter count badge
  * Filter sheet (bottom sheet)
  * Chips for active filters with X to remove
- Empty States:
  * No results: "No products match your criteria"
  * No products: "No products available"
```

### What Gets Generated:
- `Product` entity with filter fields
- `ProductFilter` model for filter state
- `SearchProductsUseCase` with filtering logic
- `ProductCatalogViewModel` with search and filter state
- `ProductCatalogView` with search bar
- `FilterSheetView` with all filter options
- Debounce logic for search
- Filter state management
- Complete test suite

---

## 7. Multi-Step Form

**Use Case**: Order checkout with multiple steps

### Command:
```
/generate-feature OrderCheckout

## API Endpoints
- POST /api/v1/orders/validate - Validate before checkout
- POST /api/v1/orders/checkout - Complete order
- GET /api/v1/shipping/calculate - Calculate shipping cost

## Flow Steps

### Step 1: Review Cart
- Display: Items list, quantities, prices, subtotal
- Actions: Edit quantities, Remove items, Continue to shipping
- Validation: Cart not empty, all items in stock

### Step 2: Shipping Address
- Fields:
  * Full Name (required, 2-100 chars)
  * Phone (required, 10 digits)
  * Street Address (required)
  * City (required)
  * State (dropdown, required)
  * Zip Code (required, 5 digits)
  * Address Type: Home / Office (radio)
- Actions: Use saved address, Enter new, Continue to payment
- Validation: All fields required, phone and zip format validation
- Display: Show saved addresses if any

### Step 3: Payment Method
- Options:
  * Credit Card
  * Debit Card
  * PayPal
  * Apple Pay
- Fields (if Credit/Debit Card):
  * Card Number (16 digits, with spacing)
  * Cardholder Name (required)
  * Expiry Date (MM/YY, future date)
  * CVV (3 digits, hidden)
  * Save for future use (toggle)
- Actions: Continue to review
- Validation:
  * Card number: Valid format, Luhn algorithm
  * Expiry: Must be future date
  * CVV: 3 digits

### Step 4: Order Review
- Display:
  * Order summary (all items)
  * Shipping address
  * Payment method (masked)
  * Subtotal, Shipping cost, Tax, Total
  * Estimated delivery date
- Actions: Place Order, Go Back to edit
- Loading: Show while processing

### Step 5: Confirmation
- Display:
  * Order ID
  * Confirmation message
  * Order details
  * Track Order button
- Actions: View Order Details, Continue Shopping

## Business Rules
- Min order: $10
- Max items per order: 50
- Free shipping if total > $50
- Tax rate: Based on shipping address state
- Order session timeout: 15 minutes
- Save incomplete orders as draft

## Error Handling
- Out of stock: Show alert, remove item, recalculate
- Payment failed: Stay on payment step, show error
- Network error: Save draft, allow resume later
- Validation error: Highlight field, show inline error
```

### What Gets Generated:
- Multi-step form architecture
- State machine for step navigation
- All UseCases for validation and processing
- Step-by-step ViewModels
- Individual views for each step
- Progress indicator
- Form validation logic
- Draft saving mechanism
- Complete error handling
- Comprehensive tests

---

## 8. Real-time Updates

**Use Case**: Chat conversation with real-time messages

### Command:
```
/generate-feature ChatConversation

Requirements:
- APIs:
  * GET /api/v1/chats/{chatId}/messages?before={cursor}&limit=50 - Load history
  * POST /api/v1/chats/{chatId}/messages - Send message
  * POST /api/v1/chats/{chatId}/messages/{msgId}/read - Mark as read
  * WebSocket: wss://api.example.com/chat/{chatId} - Real-time updates

- Message Types:
  * Text message
  * Image message
  * File attachment
  * System message (user joined, etc.)

- Display per message:
  * Text content
  * Sender info (name, avatar)
  * Timestamp
  * Status: Sending / Sent / Delivered / Read
  * Reply reference (if replying)

- UI Features:
  * Reverse chronological list (newest at bottom)
  * Auto-scroll to bottom on new message
  * "Scroll to bottom" button (if scrolled up)
  * Typing indicator ("John is typing...")
  * Date separators (group by date)
  * Time labels (show if > 5min gap)

- Actions:
  * Send text message
  * Send image (photo library / camera)
  * Long press message: Copy, Delete, Reply, Forward
  * Pull down to load older messages
  * Tap image to view fullscreen
  * Swipe reply

- Business Rules:
  * Max message length: 1000 characters
  * Max image size: 10MB
  * Auto-mark as read when message appears on screen
  * Show timestamp if > 5min gap between messages
  * Group consecutive messages from same sender
  * Retry failed messages

- Validations:
  * Message not empty (trim whitespace)
  * Image format: JPG, PNG, GIF only
  * Image size check before upload
  * Check connection before sending

- Real-time:
  * WebSocket connection management
  * Reconnect on disconnect
  * Queue messages when offline
  * Sync on reconnect
```

### What Gets Generated:
- `Message` entity with different types
- WebSocket manager
- Message queue for offline support
- UseCases: Send, Load, MarkRead, Upload
- `ChatConversationViewModel` with real-time updates
- `ChatConversationView` with message list
- `MessageBubbleView` component
- `TypingIndicatorView`
- Image picker and upload logic
- Complete test suite with WebSocket mocks

---

## 9. Dashboard with Widgets

**Use Case**: Analytics dashboard with multiple widgets

### Command:
```
/generate-feature Dashboard

Requirements:
- APIs:
  * GET /api/v1/dashboard/summary - Overall stats
  * GET /api/v1/dashboard/activities?limit=10 - Recent activities
  * GET /api/v1/dashboard/chart?period={week|month|year} - Chart data
  * GET /api/v1/dashboard/alerts - Important alerts

- Widgets:

  1. Stats Cards (4 cards in 2x2 grid):
     - Total Revenue: value, trend percentage, trend direction (↑/↓)
     - Total Orders: count, trend
     - New Customers: count, trend
     - Avg Order Value: amount, trend
  
  2. Revenue Chart:
     - Line chart for selected period
     - X-axis: dates, Y-axis: revenue
     - Toggle: Week / Month / Year
     - Tap point to see exact value
  
  3. Recent Activities (list):
     - Last 10 activities
     - Each: icon, title, description, time ago
     - "View all" link at bottom
     - Pull to refresh
  
  4. Alerts Widget:
     - Important notifications
     - Each: severity (info/warning/error), message, action button
     - Dismiss button
  
  5. Quick Actions (button grid):
     - Create Order
     - View Reports
     - Manage Products
     - Customer Support

- Actions:
  * Pull to refresh (refreshes all widgets)
  * Tap stat card to view details
  * Toggle chart period
  * Tap activity to view details
  * Tap quick action button
  * Dismiss alert

- Business Rules:
  * Auto-refresh every 5 minutes
  * Cache data for offline view (5 min)
  * Show loading skeleton on initial load
  * Show error state per widget if failed
  * Allow retry on failed widgets

- Loading States:
  * Skeleton loaders for each widget
  * Shimmer effect
  * Don't block other widgets if one fails

- Error Handling:
  * Show error per widget
  * Allow individual retry
  * Offline mode with cached data
```

### What Gets Generated:
- Multiple entities: DashboardSummary, Activity, ChartData, Alert
- Multiple UseCases for each widget
- `DashboardViewModel` managing all widgets
- Individual widget ViewModels
- `DashboardView` with grid layout
- Widget components:
  - `StatsCardView`
  - `RevenueChartView`
  - `ActivityListView`
  - `AlertsView`
  - `QuickActionsView`
- Skeleton loaders
- Auto-refresh logic
- Caching mechanism
- Complete test coverage

---

## 10. E-commerce Cart

**Use Case**: Shopping cart with full functionality

### Command:
```
/generate-feature ShoppingCart

## API Endpoints
- GET /api/v1/cart - Fetch current user's cart
  Response: { items: [{productId, name, price, quantity, image, maxStock}], subtotal, tax, shipping, total }
- POST /api/v1/cart/items - Add item to cart
  Request: { productId, quantity }
- PUT /api/v1/cart/items/{itemId} - Update item quantity
  Request: { quantity }
- DELETE /api/v1/cart/items/{itemId} - Remove item from cart
- DELETE /api/v1/cart - Clear entire cart
- POST /api/v1/cart/coupon - Apply coupon
  Request: { code }

## Display Requirements

### Cart Item Card:
- Product thumbnail (80x80)
- Product name (2 lines max, truncate)
- Price per unit
- Quantity controls: [-] [5] [+]
- Subtotal for this item
- Remove button (trash icon)
- Max stock indicator if approaching limit

### Cart Summary Section:
- Subtotal
- Shipping cost (or "FREE" if > $50)
- Tax (calculated)
- Discount (if coupon applied)
- Total (prominent)
- Coupon input field with "Apply" button
- Checkout button (full width, primary color)

### Empty State:
- Empty cart icon
- Message: "Your cart is empty"
- "Start Shopping" button

## User Actions
- Increase quantity: Tap [+] button
- Decrease quantity: Tap [-] button
- Remove item: Swipe left to delete OR tap trash icon
- Clear all items: "Clear Cart" button (with confirmation alert)
- Apply coupon: Enter code, tap "Apply"
- Remove coupon: X button next to applied coupon
- Proceed to checkout: Tap "Checkout" button
- Continue shopping: Back button or "Add More Items" link

## Business Rules
- Min quantity per item: 1
- Max quantity per item: 99 (or product's maxStock, whichever is lower)
- If user tries to exceed stock: Show alert "Only X items available"
- Auto-remove item if quantity becomes 0
- Debounce quantity changes: 500ms (don't call API on every tap)
- Free shipping threshold: $50
- Tax rate: 10% (or get from API)
- Coupon codes: Validate on server, show success/error message

## Validations
- Product must exist and be in stock
- Quantity must be positive integer
- Quantity must not exceed available stock
- Price must be > 0
- Coupon code: Alphanumeric, 5-20 characters

## Loading States
- Show skeleton loader on initial fetch
- Show spinner on quantity buttons while updating
- Disable checkout button while loading
- Show "Applying..." on coupon button

## Error Handling
- Network error: Show retry button, keep cached cart
- Out of stock: Show alert, remove item or reduce quantity
- Invalid coupon: Show error below input field
- Quantity exceeds stock: Show alert with max available
- Product not found: Remove from cart, show notification

## Animations
- Fade in/out on add/remove items
- Smooth number change on quantity update
- Shake animation on validation error
- Success checkmark on coupon applied

## Offline Support
- Cache cart data (5 minutes)
- Show cached cart with "Offline" banner
- Queue changes when offline
- Sync when back online
```

### What Gets Generated:
- `CartItem`, `Cart` entities with business logic
- Multiple UseCases: Fetch, Add, Update, Remove, Clear, ApplyCoupon
- `ShoppingCartViewModel` with:
  - Cart state management
  - Debounced quantity updates
  - Coupon validation
  - Total calculation
  - Loading states per action
- `ShoppingCartView` with:
  - Item list with animations
  - Quantity controls
  - Summary section
  - Coupon input
  - Empty state
- `CartItemCardView` component
- `CartSummaryView` component
- Debounce mechanism
- Complete error handling
- Offline support
- Animations
- Comprehensive test suite with all scenarios

---

## 💡 Tips for Writing Requirements

### 1. Be Specific About Data
✅ Good:
```
Display: name (String), age (Int), isActive (Bool), createdAt (Date)
```

❌ Bad:
```
Display: user info
```

### 2. Include All Error Scenarios
✅ Good:
```
Error Handling:
- 400: Validation error - show inline
- 401: Unauthorized - redirect to login
- 404: Not found - show not found view
- 500: Server error - show retry button
```

### 3. Specify UI Interactions
✅ Good:
```
Actions:
- Tap card: Navigate to detail
- Long press: Show context menu (Edit, Delete, Share)
- Swipe left: Quick delete
- Pull down: Refresh
```

### 4. Define Business Logic Clearly
✅ Good:
```
Business Rules:
- Min order: $10
- Max discount: 50%
- If total > $50: Free shipping
- If user is premium: Additional 10% off
```

### 5. Include Validation Details
✅ Good:
```
Validations:
- Email: Valid format (regex), required, max 100 chars
- Password: Min 8 chars, 1 uppercase, 1 lowercase, 1 number, 1 special char
- Phone: Exactly 10 digits, numeric only
```

---

## 🚀 Quick Reference

### Minimal Format (AI asks for details):
```
/generate-feature FeatureName
```

### Basic Format (Most common):
```
/generate-feature FeatureName

Requirements:
- API: <method> <path>
- Display: <field1>, <field2>
- Actions: <action1>, <action2>
```

### Detailed Format (Complex features):
```
/generate-feature FeatureName

## API Endpoints
- <list>

## Display Requirements
- <list>

## Actions
- <list>

## Business Rules
- <list>

## Validations
- <list>
```

---

**Pro Tip**: Copy one of these examples, modify to match your requirements, and paste directly into Copilot Chat! 🎯
