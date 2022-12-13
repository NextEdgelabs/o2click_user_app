var webApi = {'domain': 'http://3.6.251.228:7200'}; //PROD

// var webApi = {'domain': 'http://192.168.0.100:7200'}; //DEV
// var webApi = {'domain': 'http://192.168.1.35:7200'}; // DEV Atharv HOME

// var webApi = {'domain': 'http://192.168.0.4:4444'}; // DEV Atharv Test Database
// var webApi = {'domain': 'http://192.168.1.38:4444'}; // DEV Atharv HOME Test Database

var endPoint = {
  //Authentication
  'isUserExists': '/api/user/isUserExists',
  'register': '/api/user/register',
  'updateUser': '/api/user/updateUser',
  'sendOTPtoUser': '/api/auth/sendOTPtoUser',
  'verifyOTPofUser': '/api/auth/verifyOTPofUser',
  'resendOTPtoUser': '/api/auth/resendOTPtoUser',
  'updateProfile': '/api/user/updateProfile',
  'deleteFCMToken': '/api/user/deleteFCMToken',
  'manageAddress': '/api/user/manageAddress',

  //Banners
  'fetchBanners': '/api/banner/fetchBanners',

  //AppConfigs
  'fetchAppConfigByCommonType': '/api/appConfig/fetchAppConfigByCommonType',
  'fetchAppConfig': '/api/appConfig/fetchAppConfig',

  // AppGeneralInfo
  'fetchPolicy': '/api/appGeneralInfo/fetchPolicy',

  // Service Module
  'fetchAllServices': '/api/service/fetchAllServices',

  // Work Order Module
  'createWorkOrder': '/api/workOrder/createWorkOrder',
  'fetchSingleWorkOrderById': '/api/workOrder/fetchSingleWorkOrderById',
  'fetchWorkOrdersByUserId': '/api/workOrder/fetchWorkOrdersByUserId',
  'fetchChatRoomById': '/api/workOrder/fetchChatRoomById',
  'updateWorkOrderTransactionStatus':
      '/api/workOrder/updateWorkOrderTransactionStatus',
  'updateWorkOrderStatus': '/api/workOrder/updateWorkOrderStatus',
  'submitFeedback': '/api/workOrder/submitFeedback',
  'checkEligibiltyForInstantCashbackDiscount':
      '/api/workOrder/checkEligibiltyForInstantCashbackDiscount',

  // Chat module
  'createNewMessage': '/api/chat/createNewMessage',
  'fetchMessages': '/api/chat/fetchMessages',

  // Notificaation
  'fetchUserNotifcation': '/api/notification/fetchUserNotifcation',
  'fetchNewNotifcationCount': '/api/notification/fetchNewNotifcationCount',
  'updateViewState': '/api/notification/updateViewState',

  //Transaction
  'fetchTransactionsByUserId': '/api/transaction/fetchTransactionsByUserId',
};
