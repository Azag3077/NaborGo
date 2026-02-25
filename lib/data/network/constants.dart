const apiKey = 1;
const apiVersion = 1;

// Base URLs per environment
// - Default (DEV) points to the dev API
// - Override at build/run time with: --dart-define=BASE_URL=https://api.naborgo.com/
const devBaseUrl = 'https://api.dev.naborgo.com/';
const prodBaseUrl = 'https://api.naborgo.com/';

// The actual baseUrl used by the app.
// IMPORTANT: String.fromEnvironment returns an empty string when not defined.
// We intentionally do NOT set a default to make missing config fail-fast.
// Examples:
//   flutter run --dart-define=BASE_URL=https://api.dev.naborgo.com/
//   flutter run --release --dart-define=BASE_URL=https://api.naborgo.com/
const baseUrl = String.fromEnvironment('BASE_URL');

// Helper function to get effective base URL with fallback
String getEffectiveBaseUrl() {
  if (baseUrl.isNotEmpty) {
    return baseUrl;
  }
  
  // Fallback based on build mode
  const isRelease = bool.fromEnvironment('dart.vm.product');
  if (isRelease) {
    // Production build without BASE_URL should fail explicitly
    throw Exception(
      'BASE_URL is not defined for production build. '
      'Please provide it via --dart-define=BASE_URL=https://api.naborgo.com/'
    );
  }
  
  // Debug/profile builds fallback to devBaseUrl
  return devBaseUrl;
}
const customersRegular = '/customers/regular';
const customersFirebase = '/customers/firebase';
const vendorsRegular = '/vendors/regular';
const vendorsFirebase = '/vendors/firebase';
const vendorsBecomeVendor = '/vendors/become-vendor';
const authenticateRegular = '/authenticate/regular';
const authenticateFirebase = '/authenticate/firebase';
const deviceTokens = '/device-tokens';
const refreshTokensEndpoint = '/refresh-tokens';
const servicesEndpoint = '/services';
const vendorServicesEndpoint = '/vendor-services';
const vendorReviewsEndpoint = '/vendor-service/reviews';
const coordinatesEndpoint = '/users/me/coordinates';
const changePasswordEndpoint = '/users/me/change-password';
const resetPasswordEndpoint = '/users/me/reset-password';
const usersLastViewedRoleEndpoint = '/users/me/last-viewed-role';
const usersBankDetailsEndpoint = '/users/me/bank-details';

// ORDER ENDPOINTS
const orderEndpoint = '/orders';
const customerOrderEndpoint = '/customer/orders';
const vendorOrderEndpoint = '/vendor/orders';
const vendorOrderMessagesEndpoint = '/vendor/order-messages';
const postOrderMessagesEndpoint = '/post/order-messages';
const generatePaymentLinkEndpoint = '/invoices/generate-link';
const adsEndpoint = '/ads?placement=1';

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
const customerTermsUrl = '$naborGoWebUrl/terms/customer';
const vendorTermsUrl = '$naborGoWebUrl/terms/vendor';
const privacyPolicyUrl = '$naborGoWebUrl/privacy-policy';
const aboutUrl = '$naborGoWebUrl/about';

// App Store URLs
const androidStoreUrl = 'https://play.google.com/store/apps/details?id=com.inchperfy.naborgo';
const iosStoreUrl = 'https://apps.apple.com/app/naborgo/id6738693711';

// // USER KEYS // //
const userKey = 'user';
const userIdKey = 'userId';
const isOnBoardedKey = 'is-onboarded';
const biometricEnabledKey = 'biometric-enabled';

// // Hubs // //
const orderStatusNotifierHub = 'orderStatusNotifierHub';
const orderMessageChatHub = 'chathub/order-message';
const orderDisputeMessageChatHub = 'chathub/order-dispute-message';
const sendMessageHubMethod = 'SendMessage';


class ErrorType {
  static const validation = 'Validation';
}