// var webApi = {'domain': 'https://api.o2click.in'}; //PROD

// var webApi = {'domain': 'http://192.168.29.188:7200'}; //DEV
// var webApi = {'domain': 'http://172.20.10.5:7200'}; //Atharv Hotspot
var webApi = {'domain': 'http://192.168.1.33:7200'}; // DEV Atharv HOME
// var webApi = {'domain': 'http://192.168.242.18:7200'}; // Ranjit IP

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
  'changeNumberAndSave': '/api/user/changeNumberAndSave',

  //Banners
  'fetchBanners': '/api/banner/fetchBanners',

  //AppConfigs
  'fetchAppConfigByCommonType': '/api/appConfig/fetchAppConfigByCommonType',
  'fetchAppConfig': '/api/appConfig/fetchAppConfig',
  'getStateCity': '/api/appConfig/getStateCity',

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
  'getCancellationEligibility': '/api/workOrder/getCancellationEligibility',
  'convertToExpress': '/api/workOrder/convertToExpress',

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
