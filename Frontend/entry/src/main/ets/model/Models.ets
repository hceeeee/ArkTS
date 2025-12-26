// 用户信息
export interface UserInfo {
  id: string;
  username: string;
  phone: string;
  avatar: string;
}

// 登录响应
export interface LoginResponse {
  token: string;
  userInfo: UserInfo;
}

// 笔记
export interface Note {
  id: string;
  userId: string;
  title: string;
  content: string;
  createdAt: string;
  updatedAt: string;
}

// 待办事项
export interface Todo {
  id: string;
  userId: string;
  content: string;
  completed: boolean;
  priority: string;
  dueDate: string | null;
  createdAt: string;
  updatedAt: string;
}

// API响应基础结构
export interface ApiResponse<T> {
  success: boolean;
  message?: string;
  data?: T;
}

// 首页概览数据
export interface HomeOverview {
  todayTodos: Todo[];
  recentNotes: Note[];
}

// 闪屏页数据
export interface SplashData {
  imageUrl: string;
}

// 引导页数据
export interface GuideData {
  images: string[];
}

// 隐私政策数据
export interface PrivacyData {
  content: string;
}

// 头像上传请求
export interface AvatarUploadRequest {
  avatar: string;
}

// 修改密码请求
export interface PasswordChangeRequest {
  oldPassword: string;
  newPassword: string;
}

// 笔记创建/更新请求
export interface NoteRequest {
  title: string;
  content: string;
}

// 待办创建/更新请求
export interface TodoRequest {
  content: string;
  priority: string;
  dueDate: string | null;
  completed?: boolean;
}

// 登录请求
export interface LoginRequest {
  username: string;
  password: string;
}

// 注册请求
export interface RegisterRequest {
  username: string;
  phone: string;
  password: string;
}

// 重置密码请求
export interface ResetPasswordRequest {
  phone: string;
  code: string;
  newPassword: string;
}

// 空请求体
export interface EmptyRequest {
}

// 日期选择结果
export interface DatePickerValue {
  year: number;
  month: number;
  day: number;
}
