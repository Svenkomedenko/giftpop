// ============================================================
//  PLAĆANJE / PAYMENTS
//  Kartice se nikad ne upisuju na ovoj stranici — samo na Stripeu ili PayPalu.
//  Card details are never entered on this site — only on Stripe or PayPal.
//
//  stripeLinks: id proizvoda iz products.js → Stripe Payment Link
//    1  Dugin papir / Rainbow scratch art paper          (7.90 EUR)
//    2  Čarobna bojanka / Magic water drawing book       (11.90 EUR)
//    3  LCD ploča / LCD writing tablet                   (15.90 EUR)
//  Vrijednost je javna poveznica, npr. 'https://buy.stripe.com/...'
//  Ne stavljaj tajne ključeve (sk_live, rk_live, whsec...).
//
//  paypalMe: PayPal.Me profil BEZ iznosa i BEZ kose crte na kraju.
//    Naplata otvara paypalMe + '/' + ukupno + 'EUR'
//    npr. https://paypal.me/username/19.80EUR
//
//  Prazan paypalMe ili prazan stripeLinks isključuje tu metodu
//  (gumb pokazuje "Plaćanje uskoro" / "Payment coming soon").
// ============================================================
window.GIFTPOP_PAYMENTS = {
  stripeLinks: { /* productId: 'https://buy.stripe.com/...' */ },
  paypalMe: 'https://paypal.me/Svenkomedenkoslatki',
  // paypalLinks: productId -> PayPal Business payment link (https://www.paypal.com/ncp/payment/...).
  // Empty '' = no link yet; checkout then falls back to the paypal.me button for that product.
  paypalLinks: { 1: 'https://www.paypal.com/ncp/payment/PLB-72DHUFXZCTN7', 2: 'https://www.paypal.com/ncp/payment/PLB-TZWXQZWLVLZV', 3: '' }
};
