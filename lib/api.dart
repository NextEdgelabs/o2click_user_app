// var webApi = {'domain': 'http://3.109.198.135:7200'}; //PROD

var webApi = {'domain': 'http://192.168.0.105:7200'}; // DEV Anuj
// var webApi = {'domain': 'http://192.168.0.4:7200'}; // DEV Atharv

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

  //AppConfigs
  'fetchAppConfigByCommonType': '/api/appConfig/fetchAppConfigByCommonType',
  'fetchAppConfig': '/api/appConfig/fetchAppConfig',

  // Service Module
  'fetchAllServices': '/api/service/fetchAllServices',
  'createServiceRequest': '/api/service/createServiceRequest',
  'fetchServiceRequestsByUserId': '/api/service/fetchServiceRequestsByUserId',
  'updateServiceRequestTransactionStatus':
      '/api/service/updateServiceRequestTransactionStatus',
  'updateServiceRequestStatus': '/api/service/updateServiceRequestStatus',

  // Chat module
  'createNewMessage': '/api/chat/createNewMessage',
  'fetchMessages': '/api/chat/fetchMessages',
};
