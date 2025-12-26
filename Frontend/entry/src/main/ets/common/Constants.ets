
export class DunhuangColors {
  // 主色调 - 壁画黄
  static readonly PRIMARY: string = '#D4B483';
  // 辅助色 - 氧化绿
  static readonly SECONDARY: string = '#556B2F';
  // 强调色 - 矿物蓝
  static readonly ACCENT: string = '#4169E1';
  // 背景色 - 古纸色
  static readonly BACKGROUND: string = '#FDF5E6';
  // 深色背景
  static readonly BACKGROUND_DARK: string = '#2C1810';
  // 文字颜色
  static readonly TEXT_PRIMARY: string = '#2C1810';
  static readonly TEXT_SECONDARY: string = '#5D4E37';
  static readonly TEXT_LIGHT: string = '#8B7355';
  // 白色
  static readonly WHITE: string = '#FFFFFF';
  // 错误色
  static readonly ERROR: string = '#C41E3A';
  // 成功色
  static readonly SUCCESS: string = '#228B22';
  // 警告色
  static readonly WARNING: string = '#DAA520';
  // 分割线
  static readonly DIVIDER: string = '#E8DCC8';
  // 卡片背景
  static readonly CARD_BG: string = '#FFFAF0';
  // 优先级颜色
  static readonly PRIORITY_HIGH: string = '#C41E3A';
  static readonly PRIORITY_MEDIUM: string = '#DAA520';
  static readonly PRIORITY_LOW: string = '#556B2F';
}

// API配置 - 鸿蒙模拟器访问本机服务使用 10.0.2.2
export class ApiConfig {
  static readonly BASE_URL: string = 'http://10.0.2.2:3000';
  static readonly TIMEOUT: number = 30000;
}

// 存储键
export class StorageKeys {
  static readonly TOKEN: string = 'user_token';
  static readonly USER_INFO: string = 'user_info';
  static readonly IS_FIRST_LAUNCH: string = 'is_first_launch';
  static readonly REMEMBER_PASSWORD: string = 'remember_password';
  static readonly SAVED_USERNAME: string = 'saved_username';
  static readonly SAVED_PASSWORD: string = 'saved_password';
}

// 路由路径
export class RouterPaths {
  static readonly SPLASH: string = 'pages/SplashPage';
  static readonly GUIDE: string = 'pages/GuidePage';
  static readonly LOGIN: string = 'pages/LoginPage';
  static readonly REGISTER: string = 'pages/RegisterPage';
  static readonly FORGOT_PASSWORD: string = 'pages/ForgotPasswordPage';
  static readonly PRIVACY: string = 'pages/PrivacyPage';
  static readonly MAIN: string = 'pages/MainPage';
  static readonly NOTE_DETAIL: string = 'pages/NoteDetailPage';
  static readonly TODO_DETAIL: string = 'pages/TodoDetailPage';
  static readonly CHANGE_PASSWORD: string = 'pages/ChangePasswordPage';
  static readonly ABOUT: string = 'pages/AboutPage';
}
