# SplashScreen Implementation Guide

The `SplashScreen` serves as the entry point for the Noctil application. It handles branding, service initialization, and complex routing logic based on user state and deep links.

## 1. Structure & Purpose
Located at `lib/screens/splash_screen.dart`, it is a `StatefulWidget` that executes a sequence of checks in `initState` to determine the next destination.

## 2. Dependencies
The splash screen relies on the following services:
- **`AppFlowService`**: Manages installation state, first-launch flags, and referral data.
- **`AuthService`**: Checks if the user is currently authenticated.

## 3. Initialization Logic (`_navigateToNext`)

The routing logic follows a specific three-step sequence:

### **Step 1: Branding Delay**
```dart
await Future.delayed(const Duration(seconds: 2));
```
Ensures the branding image is shown for a minimum duration.

### **Step 2: Attribution & Deep Link Polling**
If it's the user's first launch, the screen polls for referral codes or deep link data for up to 3 seconds. This prevents users from missing the "Invitation" flow if the data arrives slightly after app start.
```dart
if (appFlow.isFirstLaunch) {
  int retries = 0;
  while (retries < 6) {
    await appFlow.reload();
    if (appFlow.referralCode != null || appFlow.isInstallViaLink) break;
    await Future.delayed(const Duration(milliseconds: 500));
    retries++;
  }
}
```

### **Step 3: Routing Branch**
The final destination is chosen based on this hierarchy:
1. **`OnboardingScreen`**: If `isFirstLaunch` is true.
2. **`InvitationCodeScreen`**: If the app was installed via a link or a referral code is present.
3. **`LoginScreen`**: If the user is not logged in and hasn't seen the prompt yet.
4. **`HomeScreen`**: Default state for returning, authenticated users.

## 4. UI Layout
The UI is minimal to ensure fast load times, consisting of a full-screen background image:
```dart
Scaffold(
  backgroundColor: Theme.of(context).scaffoldBackgroundColor,
  body: Stack(
    fit: StackFit.expand,
    children: [
      Image.asset(
        'assets/images/onboarding/onboarding_splash.png',
        fit: BoxFit.cover,
      ),
    ],
  ),
);
```

## 5. How to Reuse
To use this splash screen in another project:
1. **Set as Home**: Ensure `SplashScreen` is the `home:` property of your `MaterialApp`.
2. **Initialize Services**: Ensure `AppFlowService` and `AuthService` are provided via `MultiProvider` in `main.dart`.
3. **Asset Management**: Verify `onboarding_splash.png` exists in your assets folder.
