class AppStrings {
  // Onboarding
  static const String welcomeBack = 'Welcome Back!';
  static const String loginOrSignup = 'Login or signup to continue';
  static const String enterMobileNumber = 'Enter mobile number';
  static const String continueBtn = 'Continue';
  static const String enterOTP = 'Enter OTP';
  static const String weHaveSent6DigitCode = 'We have sent a 6-digit code to';
  static const String resendOTPIn = 'Resend OTP in';
  static const String incorrectOTP = 'Incorrect OTP';
  static const String enterCompleteOTP = 'Enter the complete 6-digit OTP.';
  static const String enterValidMobileNumber = 'Enter a valid 10-digit mobile number.';
  static const String letsGetToKnowYou = "Let's get to know you";
  static const String pleaseEnterYourDetails = 'Please enter your details';
  static const String fullName = 'Full Name';
  static const String emailOptional = 'Email (Optional)';
  static const String dateOfBirthOptional = 'DD / MM / YYYY (Optional)';
  static const String allowLocationAccess = 'Allow Location Access';
  static const String locationDescription = 'We need your location to show restaurants near you and provide fast delivery.';
  static const String useCurrentLocation = 'Use Current Location';
  static const String skipForNow = 'Skip for Now';
  static const String stayInTheLoop = 'Stay in the loop!';
  static const String notificationsDescription = 'Enable notifications to get order updates, offers and exciting deals.';
  static const String allowNotifications = 'Allow Notifications';
  static const String notNow = 'Not Now';

  // Home
  static const String home = 'Home';
  static const String search = 'Search';
  static const String cart = 'Cart';
  static const String orders = 'Orders';
  static const String profile = 'Profile';
  static const String deliverTo = 'Deliver to';
  static const String change = 'Change';
  static const String searchForFood = 'Search for momos, cheela, pav bhaji…';
  static const String hotAndFresh = 'Hot & Fresh';
  static const String tryNow = 'Try now';
  static const String topCategories = 'Top Categories';
  static const String viewAll = 'View All';
  static const String popularNearYou = 'Popular Near You';
  static const String todaysSpecial = "Today's Special";
  static const String reorder = 'Reorder';
  static const String bestOffersForYou = 'Best offers for you';
  static const String yourFavoriteItems = 'Your favorite items';
  static const String offers = 'Offers';
  static const String favorites = 'Favorites';
  static const String categories = 'Categories';

  // Food details
  static const String customizeYourOrder = 'Customize Your Order';
  static const String chooseQuantity = 'Choose Quantity';
  static const String spiceLevel = 'Spice Level';
  static const String addExtras = 'Add Extras';
  static const String servingStyle = 'Serving Style';
  static const String total = 'Total';
  static const String addToCart = 'Add to Cart';
  static const String goToCart = 'Go to Cart';
  static const String customize = 'Customize';

  // Cart
  static const String myCart = 'My Cart';
  static const String itemTotal = 'Item Total';
  static const String packagingFee = 'Packaging Fee';
  static const String deliveryFee = 'Delivery Fee';
  static const String free = 'FREE';
  static const String discount = 'Discount';
  static const String coinDiscount = 'Coin Discount';
  static const String gst = 'GST';
  static const String toPay = 'To Pay';
  static const String specialInstructions = 'Special Instructions';
  static const String applyCoupon = 'Apply Coupon';
  static const String proceedToCheckout = 'Proceed to Checkout';
  static const String yourCartIsEmpty = 'Your cart is empty!';
  static const String looksLikeYouHaventAddedAnything = 'Looks like you haven’t added anything to your cart yet.';
  static const String exploreMenu = 'Explore Menu';
  static const String goToHome = 'Go to Home';

  // Checkout
  static const String selectAddress = 'Select Address';
  static const String addNew = '+ Add New';
  static const String addAddress = 'Add Address';
  static const String saveAddress = 'Save Address';
  static const String deliverToThisAddress = 'Deliver to this address';
  static const String payment = 'Payment';
  static const String selectPaymentMethod = 'Select payment method';
  static const String amountToPay = 'Amount to Pay';
  static const String upi = 'UPI';
  static const String card = 'Card';
  static const String cashOnDelivery = 'Cash on Delivery';
  static const String pay = 'Pay';
  static const String placeOrder = 'Place Order';

  // Orders
  static const String myOrders = 'My Orders';
  static const String all = 'All';
  static const String ongoing = 'Ongoing';
  static const String completed = 'Completed';
  static const String cancelled = 'Cancelled';
  static const String orderDetails = 'Order Details';
  static const String addToCartBtn = 'Add to Cart';
  static const String orderConfirmed = 'Order Confirmed!';
  static const String trackOrder = 'Track Order';
  static const String backToHome = 'Back to Home';
  static const String orderTracking = 'Order Tracking';
  static const String liveTracking = 'Live Tracking';
  static const String cancelOrder = 'Cancel Order';
  static const String contactSupport = 'Contact Support';
  static const String delivered = 'Delivered';
  static const String preparing = 'Preparing';
  static const String outForDelivery = 'Out for Delivery';
  static const String placed = 'Placed';
  static const String accepted = 'Accepted';
  static const String ready = 'Ready';
  static const String riderAssigned = 'Rider Assigned';

  // Profile
  static const String editProfile = 'Edit Profile';
  static const String settings = 'Settings';
  static const String supportChat = 'Support Chat';
  static const String faq = 'FAQ';
  static const String aboutUs = 'About Us';
  static const String logout = 'Logout';
  static const String saveChanges = 'Save Changes';
  static const String myCoins = 'My Coins';
  static const String availableCoins = 'Available Coins';
  static const String redeemCoins = 'Redeem Coins';
  static const String rewards = 'Rewards';
  static const String notifications = 'Notifications';
  static const String areYouSureLogout = 'Are you sure you want to logout from your account?';
  static const String yesLogout = 'Yes, Logout';
  static const String cancel = 'Cancel';

  // Errors
  static const String somethingWentWrong = 'Something went wrong.';
  static const String unableToLoadMenu = 'Unable to load the menu.';
  static const String unableToLoadOrders = 'Unable to load your orders.';
  static const String notFound = 'Not found';
  static const String unavailableOrNoLongerExists = 'is unavailable or no longer exists.';
  static const String noInternetConnection = 'No internet connection';
  static const String retry = 'Retry';

  // Validation
  static const String pleaseEnterYourName = 'Please enter your name.';
  static const String enterValidEmailAddress = 'Enter a valid email address or leave it blank.';
  static const String nameRequired = 'Name is required.';
}

extension AppStringExt on String {
  String get rupee => '₹$this';
}
