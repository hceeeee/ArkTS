import http from '@ohos.net.http';
import { ApiConfig, StorageKeys } from './Constants';

export interface HttpResponse {
  success: boolean;
  data: object | null;
  message: string;
}

export class HttpUtil {
  private static getToken(): string {
    const storage = AppStorage.get<string>(StorageKeys.TOKEN);
    return storage || '';
  }

  static async get(path: string): Promise<HttpResponse> {
    const httpRequest = http.createHttp();
    const url = `${ApiConfig.BASE_URL}${path}`;
    
    try {
      const response = await httpRequest.request(url, {
        method: http.RequestMethod.GET,
        header: {
          'Content-Type': 'application/json',
          'Authorization': `Bearer ${HttpUtil.getToken()}`
        },
        connectTimeout: ApiConfig.TIMEOUT,
        readTimeout: ApiConfig.TIMEOUT
      });

      httpRequest.destroy();

      if (response.responseCode === 200 || response.responseCode === 201) {
        const result = JSON.parse(response.result as string) as HttpResponse;
        return result;
      } else {
        const errorResult = JSON.parse(response.result as string) as HttpResponse;
        return {
          success: false,
          data: null,
          message: errorResult.message || '请求失败'
        };
      }
    } catch (error) {
      httpRequest.destroy();
      console.error(`[HTTP] GET ${path} error:`, JSON.stringify(error));
      return {
        success: false,
        data: null,
        message: '网络请求失败'
      };
    }
  }

  static async post(path: string, data: object): Promise<HttpResponse> {
    const httpRequest = http.createHttp();
    const url = `${ApiConfig.BASE_URL}${path}`;

    try {
      const response = await httpRequest.request(url, {
        method: http.RequestMethod.POST,
        header: {
          'Content-Type': 'application/json',
          'Authorization': `Bearer ${HttpUtil.getToken()}`
        },
        extraData: JSON.stringify(data),
        connectTimeout: ApiConfig.TIMEOUT,
        readTimeout: ApiConfig.TIMEOUT
      });

      httpRequest.destroy();

      if (response.responseCode === 200 || response.responseCode === 201) {
        const result = JSON.parse(response.result as string) as HttpResponse;
        return result;
      } else {
        const errorResult = JSON.parse(response.result as string) as HttpResponse;
        return {
          success: false,
          data: null,
          message: errorResult.message || '请求失败'
        };
      }
    } catch (error) {
      httpRequest.destroy();
      console.error(`[HTTP] POST ${path} error:`, JSON.stringify(error));
      return {
        success: false,
        data: null,
        message: '网络请求失败'
      };
    }
  }

  static async put(path: string, data: object): Promise<HttpResponse> {
    const httpRequest = http.createHttp();
    const url = `${ApiConfig.BASE_URL}${path}`;

    try {
      const response = await httpRequest.request(url, {
        method: http.RequestMethod.PUT,
        header: {
          'Content-Type': 'application/json',
          'Authorization': `Bearer ${HttpUtil.getToken()}`
        },
        extraData: JSON.stringify(data),
        connectTimeout: ApiConfig.TIMEOUT,
        readTimeout: ApiConfig.TIMEOUT
      });

      httpRequest.destroy();

      if (response.responseCode === 200 || response.responseCode === 201) {
        const result = JSON.parse(response.result as string) as HttpResponse;
        return result;
      } else {
        const errorResult = JSON.parse(response.result as string) as HttpResponse;
        return {
          success: false,
          data: null,
          message: errorResult.message || '请求失败'
        };
      }
    } catch (error) {
      httpRequest.destroy();
      console.error(`[HTTP] PUT ${path} error:`, JSON.stringify(error));
      return {
        success: false,
        data: null,
        message: '网络请求失败'
      };
    }
  }

  static async delete(path: string): Promise<HttpResponse> {
    const httpRequest = http.createHttp();
    const url = `${ApiConfig.BASE_URL}${path}`;

    try {
      const response = await httpRequest.request(url, {
        method: http.RequestMethod.DELETE,
        header: {
          'Content-Type': 'application/json',
          'Authorization': `Bearer ${HttpUtil.getToken()}`
        },
        connectTimeout: ApiConfig.TIMEOUT,
        readTimeout: ApiConfig.TIMEOUT
      });

      httpRequest.destroy();

      if (response.responseCode === 200 || response.responseCode === 201) {
        const result = JSON.parse(response.result as string) as HttpResponse;
        return result;
      } else {
        const errorResult = JSON.parse(response.result as string) as HttpResponse;
        return {
          success: false,
          data: null,
          message: errorResult.message || '请求失败'
        };
      }
    } catch (error) {
      httpRequest.destroy();
      console.error(`[HTTP] DELETE ${path} error:`, JSON.stringify(error));
      return {
        success: false,
        data: null,
        message: '网络请求失败'
      };
    }
  }
}
