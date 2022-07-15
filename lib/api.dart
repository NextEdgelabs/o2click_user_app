var webApi = {'domain': 'http://3.109.6.67:8010'}; //PROD 2

var endPoint = {
  //Authentication

  'isUserExists': '/api/user/isUserExists',
  'register': '/api/user/register',
  'updateUser': '/api/user/updateUser',
  'sendOTP': '/api/auth/sendOTP',
  'verifyOTP': '/api/auth/verifyOTP',
  'resendOTP': '/api/auth/resendOTP',
  'updateProfile': '/api/user/updateProfile',
  'deleteFCMToken': '/api/user/deleteFCMToken',

  //AppConfigs
  'fetchAppConfigByCommonType': '/api/appConfig/fetchAppConfigByCommonType',
  'fetchAppConfig': '/api/appConfig/fetchAppConfig',
};
