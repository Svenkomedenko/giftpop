// ============================================================
//  PAYMENTS
//  Card details are never entered on this site – only on PayPal.
//
//  paypalLinks: product id from products.js -> PayPal Business payment link
//    (https://www.paypal.com/ncp/payment/...). Empty '' or a missing id =
//    checkout shows a disabled "PayPal checkout coming soon" button.
//  stripeLinks: not used (the Stripe block is hidden).
//  Never put secret keys here.
// ============================================================
window.GIFTPOP_PAYMENTS = {
  stripeLinks: {},
  paypalMe: '',
  paypalLinks: { 1: 'https://www.paypal.com/ncp/payment/PLB-72DHUFXZCTN7', 2: 'https://www.paypal.com/ncp/payment/PLB-TZWXQZWLVLZV', 3: '' }
};
