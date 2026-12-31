import { http } from '@kit.NetworkKit';

interface LoginResult {
  token: string;
}

interface StatusResult {
  status: string;
}

interface ApplyResult {
  status: string;
}

/**
 * Creator-center API adapter.
 *
 * Emulator: 10.0.2.2 points to the Windows host.
 * Real device: replace baseUrl with the LAN IP / HTTPS domain of the backend.
 */
export class CreatorApiService {
  static baseUrl: string = 'http://10.0.2.2:8000/api/v1';

  private static async request(
    path: string, method: http.RequestMethod, body: string, token: string
  ): Promise<string> {
    const request = http.createHttp();
    const headers: Record<string, string> = { 'Content-Type': 'application/json' };
    if (token.length > 0) {
      headers['Authorization'] = 'Bearer ' + token;
    }
    const options: http.HttpRequestOptions = {
      method: method,
      header: headers,
      connectTimeout: 5000,
      readTimeout: 8000
    };
    if (body.length > 0) {
      options.extraData = body;
    }
    try {
      const response = await request.request(CreatorApiService.baseUrl + path, options);
      const text = typeof response.result === 'string' ? response.result : JSON.stringify(response.result);
      if (response.responseCode === 401) {
        throw new Error('服务登录已失效');
      }
      if (response.responseCode < 200 || response.responseCode >= 300) {
        throw new Error('服务返回 ' + response.responseCode.toString());
      }
      return text;
    } finally {
      request.destroy();
    }
  }

  static async login(phone: string, code: string): Promise<string> {
    const body = JSON.stringify({ phone: phone, code: code });
    const text = await CreatorApiService.request('/auth/login', http.RequestMethod.POST, body, '');
    const result = JSON.parse(text) as LoginResult;
    return result.token;
  }

  private static tokenFor(phone: string): string {
    const token = AppStorage.get<string>('backendToken') ?? '';
    if (AppStorage.get<boolean>('isLoggedIn') !== true ||
      AppStorage.get<string>('phone') !== phone || token.length === 0) {
      throw new Error('请重新登录以连接服务');
    }
    return token;
  }

  static async getStatus(phone: string): Promise<string> {
    const text = await CreatorApiService.request('/creator/status', http.RequestMethod.GET, '',
      CreatorApiService.tokenFor(phone));
    return (JSON.parse(text) as StatusResult).status;
  }

  static async apply(phone: string, intro: string): Promise<string> {
    const body = JSON.stringify({ intro: intro });
    const text = await CreatorApiService.request('/creator/apply', http.RequestMethod.POST, body,
      CreatorApiService.tokenFor(phone));
    return (JSON.parse(text) as ApplyResult).status;
  }
}
