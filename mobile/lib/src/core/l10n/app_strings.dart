/// Bilingual Urdu-first (RTL) + English (LTR) string table for all 22 screens.
class AppStrings {
  const AppStrings({required this.isUrdu});

  final bool isUrdu;

  String t(String ur, String en) => isUrdu ? ur : en;

  String get appName => t('ٹاسکلی', 'Taskly');
  String get tagline => t('قریبی ہنرمند، بھروسے کے ساتھ', 'Find. Connect. Get it done.');
  String get chooseLanguage => t('اپنی زبان چنیں', 'Choose your language');
  String get continueLabel => t('آگے بڑھیں', 'Continue');
  String get whoAreYou => t('آپ کون ہیں؟', 'Who are you?');
  String get needWorkDone => t('مجھے کام کروانا ہے', 'I need work done');
  String get lookingForWork => t('مجھے کام چاہیے', 'I am looking for work');
  String get enterPhone => t('اپنا موبائل نمبر لکھیں', 'Enter your mobile number');
  String get phoneSafeNote => t('آپ کا نمبر محفوظ رہے گا', 'Your phone number stays private');
  String get otpHint => t('پھر 4 ہندسوں کا کوڈ لکھیں', 'Enter the 4-digit verification code');

  // Navigation
  String get navHome => t('ہوم', 'Home');
  String get navMyJobs => t('میرے کام', 'My Jobs');
  String get navRequests => t('درخواستیں', 'Requests');
  String get navMessages => t('پیغامات', 'Messages');
  String get navNotifications => t('اطلاعات', 'Notifications');
  String get navProfile => t('پروفائل', 'Profile');

  // Worker
  String get newJobs => t('نئے کام', 'New Jobs');
  String get myRequests => t('میری درخواستیں', 'My Requests');
  String get myWork => t('میرا کام', 'My Work');
  String get myProfile => t('میری پروفائل', 'My Profile');
  String get interested => t('دلچسپی ہے', 'Interested');
  String get skip => t('چھوڑیں', 'Skip');
  String get urgent => t('فوری', 'Urgent');
  String get verifiedCustomer => t('تصدیق شدہ گاہک', 'Verified Customer');
  String get verifiedProvider => t('تصدیق شدہ کاریگر', 'Verified Provider');
  String get listen => t('سنیں', 'Listen');
  String get noCvRequired => t('سی وی کی ضرورت نہیں', 'No CV required');
  String get saveProfile => t('محفوظ کریں', 'Save Profile');
  String get hiringRequests => t('کام کی پیشکشیں', 'Hiring Requests');
  String get acceptRequest => t('پیشکش قبول کریں', 'Accept Request');
  String get declineRequest => t('مسترد کریں', 'Decline Request');
  String get startWork => t('کام شروع کریں', 'Start Work');
  String get markCompleted => t('کام مکمل ہوگیا', 'Mark Completed');

  // Customer
  String get postAJob => t('نیا کام پوسٹ کریں', 'Post a Job');
  String get postAnotherJob => t('+ نیا کام پوسٹ کریں', '+ Post Another Job');
  String get selectCategory => t('سروس منتخب کریں', 'Select Service Category');
  String get jobPreview => t('کام کا جائزہ', 'Job Preview');
  String get publishJob => t('کام شائع کریں', 'Publish & Confirm');
  String get interestedWorkers => t('دلچسپی رکھنے والے کاریگر', 'Interested Workers');
  String get providerProfile => t('کاریگر کی پروفائل', 'Provider Profile');
  String get viewProfile => t('پروفائل دیکھیں', 'View Profile');
  String get selectWorker => t('منتخب کریں', 'Select');
  String get sendRequest => t('درخواست بھیجیں', 'Send Request');
  String get sendSelectionRequest => t('انتخاب کی درخواست بھیجیں', 'Send Selection Request');
  String get viewDetails => t('تفصیل دیکھیں', 'View Details');
  String get cancel => t('منسوخ کریں', 'Cancel');

  // Shared
  String get chatAndNotifications => t('چیٹ اور اطلاعات', 'Chat & Notifications');
  String get profileAndSettings => t('پروفائل اور سیٹنگز', 'Profile & Settings');
  String get editProfile => t('پروفائل تبدیل کریں', 'Edit Profile');
  String get logout => t('لاگ آؤٹ', 'Logout');
  String get deleteAccount => t('اکاؤنٹ ختم کریں', 'Delete Account');
  String get privacyPhoneNote => t(
        'آپ کا فون نمبر صرف اس وقت شیئر ہوتا ہے جب کاریگر درخواست قبول کرے۔',
        'Phone number is kept private until the worker accepts your request.',
      );
  String get firstAcceptanceNote => t(
        'پہلی درست قبولیت پر کام پکا ہو جائے گا اور باقی درخواستیں بند ہو جائیں گی۔',
        'Your phone number and exact address are shared only after acceptance. First valid acceptance confirms the assignment.',
      );
}
