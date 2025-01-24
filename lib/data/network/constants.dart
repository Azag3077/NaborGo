const apiKey = 1;
const apiVersion = 1;
const baseUrl = 'https://work4me-backend-fb6406599911.herokuapp.com';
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
