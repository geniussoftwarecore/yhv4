# Quotes Feature - API Integration Guide

## Overview
The Quotes feature has been updated to use real API calls instead of mock data. All CRUD operations (Create, Read, Update, Delete) now communicate with the backend Quotes Service.

## Changes Made

### 1. API Constants (`lib/core/api/api_constants.dart`)
- **Added**: `quotesServiceUrl` constant pointing to port 8008
- **Endpoint**: `http://localhost:8008/api/v1`

### 2. Quote Repository (`lib/core/api/repositories/quote_repository.dart`)
Enhanced with full CRUD operations:

#### Methods:
- **`getQuotes()`** - Fetch quotes with optional filters (customerId, status, search)
- **`getQuote(id)`** - Get a single quote by ID
- **`createQuote(request)`** - Create a new quote
- **`updateQuote(id, request)`** - Update an existing quote
- **`deleteQuote(id)`** - Delete a quote
- **`duplicateQuote(id)`** - Create a copy of an existing quote
- **`sendQuote(id)`** - Send quote to customer
- **`approveQuote(id, approvedBy)`** - Approve a quote
- **`rejectQuote(id)`** - Reject a quote

### 3. Quote Provider (`lib/features/quotes/presentation/providers/quote_provider.dart`)

#### Key Changes:
- **Dependency Injection**: Constructor now accepts `QuoteRepository` parameter
- **Removed**: Mock data generation method
- **Added**: `_convertQuoteModelToQuote()` converter method to transform API models
- **Updated Methods**:
  - `loadQuotes()` - Now fetches from API with caching support
  - `createQuote()` - Creates via API
  - `updateQuote()` - Updates via API
  - `deleteQuote()` - Deletes via API
  - `duplicateQuote()` - Duplicates via API

#### Example Usage:
```dart
// Initialize provider with repository
final dio = Dio();
final quoteRepo = QuoteRepository(dio);
final quoteProvider = QuoteProvider(quoteRepo);

// Load quotes
await quoteProvider.loadQuotes(status: 'draft');

// Create new quote
await quoteProvider.createQuote(newQuote);

// Update quote
await quoteProvider.updateQuote(updatedQuote);

// Delete quote
await quoteProvider.deleteQuote(quoteId);
```

## API Endpoints

| Method | Endpoint | Purpose |
|--------|----------|---------|
| GET | `/api/v1/quotes` | List quotes with filters |
| GET | `/api/v1/quotes/{id}` | Get single quote |
| POST | `/api/v1/quotes` | Create quote |
| PUT | `/api/v1/quotes/{id}` | Update quote |
| DELETE | `/api/v1/quotes/{id}` | Delete quote |
| POST | `/api/v1/quotes/{id}/duplicate` | Duplicate quote |
| POST | `/api/v1/quotes/{id}/send` | Send quote |
| POST | `/api/v1/quotes/{id}/approve` | Approve quote |
| POST | `/api/v1/quotes/{id}/reject` | Reject quote |

## Configuration

### Base URL
The API communicates with:
```
http://localhost:8008/api/v1
```

Adjust `APIConstants.quotesServiceUrl` if your backend runs on a different port or host.

### Authentication
The API client includes Bearer token support. Implement user authentication through the auth provider to automatically include tokens in requests.

## Caching Strategy

- **Cache Duration**: 5 minutes (configurable via `_cacheValidityMinutes`)
- **Cache Invalidation**: 
  - Automatic after 5 minutes
  - Manual via `forceRefresh: true` parameter
  - When any CRUD operation completes

## Error Handling

All API errors are caught and formatted for user display:
- 404 errors: "العرض غير موجود" (Quote not found)
- Connection timeouts: "انتهت مهلة الاتصال" (Connection timeout)
- Other errors: Dio exception message

## Next Steps

1. **Connect to Backend**: Ensure your Quotes Service is running on port 8008
2. **Test Endpoints**: Verify all API endpoints are properly implemented
3. **User ID Integration**: Update the `createdBy` field to use actual authenticated user ID
4. **Error Handling**: Enhance UI error messages based on error types
5. **Pagination**: Add support for large datasets with offset/limit parameters

## Notes

⚠️ **TODO**: The `createdBy` field in quote creation currently uses hardcoded value `1`. This should be updated to use the authenticated user's ID from the auth provider.

```dart
// TODO: Replace with actual authenticated user ID
createdBy: authProvider.currentUser.id, // Instead of: 1
```