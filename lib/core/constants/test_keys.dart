/// Test keys used with `Key(...)` / `ValueKey(...)` in widgets.
///
/// Per PR guidelines: every widget Key must reference a constant from this
/// class. Add new constants here before using them in widgets.
class TestKeys {
  const TestKeys._();

  // ---------- Common ----------
  static const String autoDirection = 'autoDirection';
  static const String appScaffold = 'appScaffold';

  // ---------- Shared — responsive (AppScaffold / ResponsiveLayout) ----------
  static const String responsiveMobile = 'responsiveMobile';
  static const String responsiveWeb = 'responsiveWeb';

  // ---------- Shared — search field (AppSearchWidget) ----------
  static const String appSearchField = 'appSearchField';

  // ---------- Shared — text field (AppSearchWidget) ----------
  static const String lableText = 'lableText';
  // ---------- Shared — app bar (AppBarWidget) ----------
  static const String appBarWidget = 'appBarWidget';
  static const String appBarBackButton = 'appBarBackButton';
  static const String appBarTitle = 'appBarTitle';

  // ---------- Shared — filter tabs (AppFilterTabsWidget) ----------
  static const String appFilterTabs = 'appFilterTabs';
  static const String appFilterTab = 'appFilterTab';

  // ---------- Splash ----------
  static const String splashPage = 'splashPage';
  static const String splashLogo = 'splashLogo';

  // ---------- Login ----------
  static const String loginPage = 'loginPage';
  static const String loginScaffold = 'loginScaffold';
  static const String loginTitle = 'loginTitle';
  static const String loginSubtitle = 'loginSubtitle';
  static const String loginEmailField = 'loginEmailField';
  static const String loginPasswordField = 'loginPasswordField';
  static const String loginPasswordVisibilityToggle =
      'loginPasswordVisibilityToggle';
  static const String loginRememberMeCheckbox = 'loginRememberMeCheckbox';
  static const String loginRememberMeLabel = 'loginRememberMeLabel';
  static const String loginForgotPasswordButton = 'loginForgotPasswordButton';
  static const String loginGeneralError = 'loginGeneralError';
  static const String loginSubmitButton = 'loginSubmitButton';

  // ---------- Home shell (bottom navigation) ----------
  static const String homeShellScaffold = 'homeShellScaffold';
  static const String homeBottomNavBar = 'homeBottomNavBar';
  static const String homeNavHomeTab = 'homeNavHomeTab';
  static const String homeNavPharmacyManagementTab =
      'homeNavPharmacyManagementTab';
  static const String homeNavRateTab = 'homeNavRateTab';
  static const String homeNavUserManagementTab = 'homeNavUserManagementTab';

  // Home — individual tab screens
  static const String homeTabPage = 'homeTabPage';
  static const String homeDashboardTitle1 = 'homeDashboardTitle1';
  static const String homeDashboardTitle2 = 'homeDashboardTitle2';
  static const String homeDashboardTitle3 = 'homeDashboardTitle3';
  static const String homeDashboardTitle4 = 'homeDashboardTitle4';
  static const String homeDashboardSubTitle1 = 'homeDashboardSubTitle1';
  static const String homeDashboardSubTitle2 = 'homeDashboardSubTitle2';
  static const String homeDashboardSubTitle3 = 'homeDashboardSubTitle3';
  static const String homeDashboardSubTitle4 = 'homeDashboardSubTitle4';
  static const String homeDashboardTitle5 = 'homeDashboardTitle5';
  static const String homeDashboardTitle6 = 'homeDashboardTitle6';
  static const String homeDashboardTitle7 = 'homeDashboardTitle7';
  static const String homeDashboardSubTitle5 = 'homeDashboardSubTitle5';
  static const String homeDashboardSubTitle6 = 'homeDashboardSubTitle6';
  static const String homeDashboardSubTitle7 = 'homeDashboardSubTitle7';
  static const String homeRecentActivity = 'homeRecentActivity';
  static const String recentActivityEmpty = 'recentActivityEmpty';
  static const String recentActivityItem = 'recentActivityItem';
  static const String recentActivityDuration = 'recentActivityDuration';
  static const String homeQuickActions = 'homeQuickActions';
  static const String approveRating = 'approveRating';
  static const String verifyUsers = 'verifyUsers';
  static const String verifyPharmacies = 'verifyPharmacies';
  static const String verifyParmacies = 'verifyParmacies';

  static const String pharmacyManagementPage = 'pharmacyManagementPage';
  static const String ratePage = 'ratePage';

  // ---------- Users (doctors) tab ----------
  static const String doctorsPage = 'doctorsPage';
  static const String doctorsCount = 'doctorsCount';
  static const String doctorsSearchField = 'doctorsSearchField';
  static const String pharmacySearchField = 'pharmacySearchField';
  static const String errorViewMessage = 'errorViewMessage';
  static const String confirmDialog = 'confirmDialog';
  static const String confirmDialogConfirmButton = 'confirmDialogConfirmButton';
  static const String confirmDialogCancelButton = 'confirmDialogCancelButton';
  static const String errorViewRetryButton = 'errorViewRetryButton';
  static const String doctorsEmptyState = 'doctorsEmptyState';
  static const String doctorCardItem = 'doctorCardItem';
  static const String doctorCardName = 'doctorCardName';
  static const String doctorCardSubtitle = 'doctorCardSubtitle';
  static const String doctorDetailsPage = 'doctorDetailsPage';
  static const String doctorDetailsName = 'doctorDetailsName';
  static const String doctorDetailsCity = 'doctorDetailsCity';
  static const String doctorDetailsWorkTitle = 'doctorDetailsWorkTitle';
  static const String doctorDetailsSkillsTitle = 'doctorDetailsSkillsTitle';
  static const String doctorDetailsDeleteButton = 'doctorDetailsDeleteButton';
  static const String doctorDetailsAboutTab = 'doctorDetailsAboutTab';
  static const String doctorDetailsRatingTab = 'doctorDetailsRatingTab';
  static const String doctorRatingItem = 'doctorRatingItem';
  static const String doctorRatingsEmpty = 'doctorRatingsEmpty';
  static const String userManagementPage = 'userManagementPage';

  // rate — individual tab screens
  static const String numberOfPending = 'numberOfPending';
  static const String rateFilterTab = 'rateFilterTab';
  static const String textAvatarLabel = 'textAvatarLabel';
  static const String pharmacyRateLabel = 'pharmacyRateLabel';
  static const String userRateLabel = 'userRateLabel';
  static const String rateStarsLabel = 'rateStarsLabel';
  static const String rateDurationLabel = 'rateDurationLabel';
  static const String rateDescriptionLabel = 'rateDescriptionLabel';
  static const String rateButtonLabel = 'rateButtonLabel';
  static const String rateCardItem = 'rateCardItem';
  static const String rateEmptyState = 'rateEmptyState';

  // ---------- Rate details screen ----------
  static const String rateDetailsPage = 'rateDetailsPage';
  static const String rateDetailsPharmacyName = 'rateDetailsPharmacyName';
  static const String rateDetailsPharmacyAddress = 'rateDetailsPharmacyAddress';
  static const String rateDetailsUserName = 'rateDetailsUserName';
  static const String rateDetailsUserAddress = 'rateDetailsUserAddress';
  static const String rateDetailsStars = 'rateDetailsStars';
  static const String rateDetailsStatus = 'rateDetailsStatus';
  static const String rateDetailsDate = 'rateDetailsDate';
  static const String rateDetailsDescription = 'rateDetailsDescription';
  static const String rateDetailsRateLabel = 'rateDetailsRateLabel';
  static const String rateDetailsRatingGivenLabel =
      'rateDetailsRatingGivenLabel';
  static const String rateDetailsRatingTextLabel = 'rateDetailsRatingTextLabel';
  static const String rateDetailsContextLabel = 'rateDetailsContextLabel';
  static const String rateDetailsPostionContext = 'rateDetailsPostionContext';
  static const String rateDetailsShiftDateContext =
      'rateDetailsShiftDateContext';
  static const String rateDetailsPreviousRate = 'rateDetailsPreviousRate';
  static const String rateDetailsButtonLabel = 'rateDetailsButtonLabel';

  // pharmacymanagement — individual tab screens
  static const String numberOfRegistered = 'numberOfPendingPharmacies';
  static const String pharmacyCardItem = 'pharmacyCardItem';
  static const String pharmacyName = 'pharmacyName';
  static const String pharmacyVerified = 'pharmacyVerified';
  static const String pharmacyVerifiedDoneMark = 'pharmacyVerifiedDoneMark';
  static const String pharmacyLocation = 'pharmacyLocation';
  static const String pharmacyOwner = 'pharmacyOwner';
  static const String pharmacyTime = 'pharmacyTime';
  static const String searchBarWidget = 'searchBarWidget';
  static const String pharmacyFilterTab = 'pharmacyFilterTab';
  //pharmacy details
  static const String pharmacyEmptyState = 'pharmacyEmptyState';
  static const String pharmacyDetailsPage = 'pharmacyDetailsPage';
  static const String documentPreviewPage = 'documentPreviewPage';
  static const String documentPreviewError = 'documentPreviewError';
  static const String pharmacyDetailsVerifyButton =
      'pharmacyDetailsVerifyButton';
  static const String pharmacyDetailsVerifiedDoneMark =
      'pharmacyDetailsVerifiedDoneMark';
  static const String pharmacyDetailsRejectButton =
      'pharmacyDetailsRejectButton';
  static const String pharmacyDetailsName = 'pharmacyDetailsName';
  static const String pharmacyDetailsAddress = 'pharmacyDetailsAddress';
  static const String pharmacyDetailsOwnerTab = 'pharmacyDetailsOwnerTab';
  static const String pharmacyDetailsTab = 'pharmacyDetailsTab';

  static const String pharmacyDetailsPhoneNumber = 'pharmacyDetailsPhoneNumber';
  // Unique keys for each tab's AppScaffold (they used to reuse homeTabPage /
  // doctorsPage) and for the "Documents uploaded" headings.
  static const String homeTabScaffold = 'homeTabScaffold';
  static const String pharmacyManagementScaffold = 'pharmacyManagementScaffold';
  static const String rateScaffold = 'rateScaffold';
  static const String doctorsScaffold = 'doctorsScaffold';
  static const String pharmacyDetailsDocumentsTitle =
      'pharmacyDetailsDocumentsTitle';
  static const String pharmacyDetailsPhoneNumberValue =
      'pharmacyDetailsPhoneNumberValue';
  static const String pharmacyDetailsPharmacySection =
      'pharmacyDetailsPharmacySection';
  static const String pharmacyDetailsOwnerSection =
      'pharmacyDetailsOwnerSection';
  static const String pharmacyDetailsDocumentCard =
      'pharmacyDetailsDocumentCard';
  static const String pharmacyDetailsDocumentName =
      'pharmacyDetailsDocumentName';
  static const String pharmacyDetailsDocumentViewButton =
      'pharmacyDetailsDocumentViewButton';

  // static const String pharmacyDetailsEmail = 'pharmacyDetailsEmail';
  // static const String pharmacyDetailsWebsite = 'pharmacyDetailsWebsite';
  // static const String pharmacyDetailsLogo = 'pharmacyDetailsLogo';
  // static const String pharmacyDetailsTaxCard = 'pharmacyDetailsTaxCard';
  // static const String pharmacyDetailsStatus = 'pharmacyDetailsStatus';
  // static const String pharmacyDetailsButtonLabel = 'pharmacyDetailsButtonLabel';
}
