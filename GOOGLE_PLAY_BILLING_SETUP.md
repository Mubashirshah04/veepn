# Google Play Billing Setup Guide

## 1. Google Play Console Setup

### Create Products in Google Play Console:

1. **Go to Google Play Console** → Your App → Monetize → Products → Subscriptions

2. **Create 3 Products:**

   **Monthly Subscription:**
   - Product ID: `geg_vpn_monthly`
   - Name: GEG VPN Monthly
   - Description: Monthly VPN subscription with unlimited access
   - Price: $4.99/month
   - Billing period: 1 month
   - Grace period: 3 days
   - Free trial: 7 days (optional)

   **Yearly Subscription:**
   - Product ID: `geg_vpn_yearly`
   - Name: GEG VPN Yearly
   - Description: Yearly VPN subscription with 50% savings
   - Price: $29.99/year
   - Billing period: 1 year
   - Grace period: 3 days
   - Free trial: 7 days (optional)

   **Lifetime Purchase:**
   - Product ID: `geg_vpn_lifetime`
   - Name: GEG VPN Lifetime
   - Description: One-time lifetime purchase
   - Price: $99.99
   - Type: Managed product (one-time purchase)

### 2. App Signing

1. **Generate Upload Key:**
   ```bash
   keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

2. **Upload to Google Play Console:**
   - Go to Release → Setup → App signing
   - Upload your keystore file
   - Download the upload certificate

### 3. Testing

1. **Add Test Accounts:**
   - Go to Setup → License testing
   - Add test email addresses
   - Set response to "RESPOND_NORMALLY"

2. **Test Purchases:**
   - Use test accounts to make purchases
   - Verify subscription status in app
   - Test restore purchases functionality

### 4. Release

1. **Internal Testing:**
   - Upload APK/AAB to Internal testing track
   - Test with real Google accounts
   - Verify billing works correctly

2. **Production Release:**
   - Upload to Production track
   - Monitor billing reports
   - Handle customer support

## 5. Important Notes

- **Product IDs must match exactly** with the ones in the code
- **Test thoroughly** before production release
- **Handle edge cases** like network failures, payment failures
- **Implement proper error handling** for billing operations
- **Store purchase verification** on your server (recommended)

## 6. Code Integration

The app is already configured with:
- ✅ Real product IDs
- ✅ Billing permissions
- ✅ Purchase handling
- ✅ Error handling
- ✅ Purchase restoration
- ✅ Premium status management

## 7. Next Steps

1. Create products in Google Play Console
2. Test with internal testing track
3. Release to production
4. Monitor billing reports
5. Handle customer support

## 8. Support

For billing issues:
- Check Google Play Console billing reports
- Monitor app crash reports
- Handle refund requests through Play Console
- Implement proper customer support flow
