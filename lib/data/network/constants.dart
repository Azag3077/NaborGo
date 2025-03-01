const apiKey = 1;
const apiVersion = 1;
const baseUrl = 'https://9915-2c0f-2a80-a27-ae10-355d-4240-c07f-2a68.ngrok-free.app';
const customers = '/customers/regular';
const deviceTokens = '/device-tokens';
const vendors = '/vendors/regular';
const authenticate = '/authenticate/regular';
const refreshTokensEndpoint = '/refresh-tokens';
const servicesEndpoint = '/services';
const vendorServicesEndpoint = '/vendor-services';
const vendorReviewsEndpoint = '/reviews';
const coordinatesEndpoint = '/users/me/coordinates';
const changePasswordEndpoint = '/users/me/change-password';

// ORDER ENDPOINTS
const orderEndpoint = '/orders';
const customerOrderEndpoint = '/customer/orders';
const vendorOrderEndpoint = '/vendor/orders';
const orderMessagesEndpoint = '/order-messages';
const generatePaymentLinkEndpoint = '/invoices/generate-link';

// VERIIFICATION CODE ENDPOINTS
const verificationCodes= '/verification-codes';

//  //  // TOKEN KEYS //  //  //
const accessTokenKey = 'access-token';
const refreshTokenKey = 'refresh-token';
const accessTokenExpirationDateKey = 'access-token-expiration-date';

// // USER KEYS // //
const userKey = 'user';
const isOnBoardedKey = 'is-onboarded';
const biometricEnabledKey = 'biometric-enabled';

// // Hubs // //
const chatHub = '/chathub';
