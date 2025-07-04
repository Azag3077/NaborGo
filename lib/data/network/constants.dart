const apiKey = 1;
const apiVersion = 1;
const baseUrl = 'https://2b76-2c0f-2a80-afe-b310-51f1-e34a-373d-ebb3.ngrok-free.app/';
const customersRegular = '/customers/regular';
const customersFirebase = '/customers/firebase';
const vendorsRegular = '/vendors/regular';
const vendorsFirebase = '/vendors/firebase';
const authenticateRegular = '/authenticate/regular';
const authenticateFirebase = '/authenticate/firebase';
const deviceTokens = '/device-tokens';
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
const vendorOrderMessagesEndpoint = '/vendor/order-messages';
const postOrderMessagesEndpoint = '/post/order-messages';
const generatePaymentLinkEndpoint = '/invoices/generate-link';

// ENDPOINT PATHS
const orderMessagePath = 'order-message';

// NOTIFICATION ENDPOINTS
const notificationEndpoint = '/notifications';

// VERIFICATION CODE ENDPOINTS
const verificationCodes = '/verification-codes';

//  //  // TOKEN KEYS //  //  //
const accessTokenKey = 'access-token';
const refreshTokenKey = 'refresh-token';
const accessTokenExpirationDateKey = 'access-token-expiration-date';

// Web URL paths
const naborGoWebUrl = 'https://www.naborgo.com';
const termsOfUseUrl = '$naborGoWebUrl/terms';
const privacyPolicyUrl = '$naborGoWebUrl/privacy-policy';
const aboutUrl = '$naborGoWebUrl/about';

// // USER KEYS // //
const userKey = 'user';
const isOnBoardedKey = 'is-onboarded';
const biometricEnabledKey = 'biometric-enabled';

// // Hubs // //
const orderStatusNotifierHub = 'orderStatusNotifierHub';
const orderMessageChatHub = 'chathub/order-message';
const orderDisputeMessageChatHub = 'chathub/order-dispute-message';
const sendMessageHubMethod = 'SendMessage';
const vendorOrderSendMessageHubMethod = 'VendorOrderSendMessage';
const postOrderSendMessageHubMethod = 'PostOrderSendMessage';