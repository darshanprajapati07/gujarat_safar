/// Whether a product can be obtained. `unknown` is never shown to users:
/// availability is not guessed (spec section 35).
enum ProductAvailability { available, madeToOrder, unavailable, unknown }
