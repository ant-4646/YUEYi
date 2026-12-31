import { http } from '@kit.NetworkKit';

export interface WorkshopDetails {
  category: string;
  submit_type: string;
  event_start: string;
  event_end: string;
  recurrence: string;
}

export interface CallRequestItem {
  id: number;
  workshopId: number;
  workshopName: string;
  userPhone: string;
  note: string;
  status: string;
  createdAt: string;
}

export class WorkshopApiService {
  static baseUrl: string = 'http://10.0.2.2:8000/api/v1';

  static async report(
    token: string, name: string, address: string, contact: string, intro: string,
    cover: string = '', details?: WorkshopDetails
  ): Promise<void> {
    const request = http.createHttp();
    try {
      const response = await request.request(WorkshopApiService.baseUrl + '/workshops/report', {
        method: http.RequestMethod.POST,
        header: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ' + token
        },
        extraData: JSON.stringify({
          name: name, address: address, contact: contact, intro: intro, cover: cover, details: details
        }),
        connectTimeout: 5000,
        readTimeout: 8000
      });
      if (response.responseCode < 200 || response.responseCode >= 300) {
        throw new Error('HTTP ' + response.responseCode.toString());
      }
    } finally {
      request.destroy();
    }
  }

  /**
 * Request a callback: the app never shows the owner's number. It submits the
 * user's callback number plus the request to the backend, and the workshop
 * calls back from the console.
 */
  static async requestCall(
    token: string, workshopId: number, phone: string, note: string = ''
  ): Promise<string> {
    const request = http.createHttp();
    try {
      const headers: Record<string, string> = { 'Content-Type': 'application/json' };
      if (token.length > 0) {
        headers['Authorization'] = 'Bearer ' + token;
      }
      const response = await request.request(
        WorkshopApiService.baseUrl + '/workshops/' + workshopId.toString() + '/call-request', {
          method: http.RequestMethod.POST,
          header: headers,
          extraData: JSON.stringify({ phone: phone, note: note }),
          connectTimeout: 5000,
          readTimeout: 8000
        });
      if (response.responseCode < 200 || response.responseCode >= 300) {
        throw new Error('HTTP ' + response.responseCode.toString());
      }
      const body = typeof response.result === 'string'
        ? response.result : JSON.stringify(response.result);
      const data = JSON.parse(body) as Record<string, string>;
      return data['message'] !== undefined ? data['message'] : '已提交回电请求';
    } finally {
      request.destroy();
    }
  }

  /** Workshop-owner view: list the call requests this workshop has received */
  static async callRequests(workshopId: number): Promise<CallRequestItem[]> {
    const request = http.createHttp();
    try {
      const response = await request.request(
        WorkshopApiService.baseUrl + '/workshops/' + workshopId.toString() + '/call-requests', {
          method: http.RequestMethod.GET,
          connectTimeout: 5000,
          readTimeout: 8000
        });
      if (response.responseCode !== 200) {
        return [];
      }
      const body = typeof response.result === 'string'
        ? response.result : JSON.stringify(response.result);
      return JSON.parse(body) as CallRequestItem[];
    } catch (err) {
      return [];
    } finally {
      request.destroy();
    }
  }

  /** Mark a request as handled after the workshop calls back */
  static async markCallDone(workshopId: number, requestId: number): Promise<boolean> {
    const request = http.createHttp();
    try {
      const response = await request.request(
        WorkshopApiService.baseUrl + '/workshops/' + workshopId.toString() +
          '/call-requests/' + requestId.toString() + '/done', {
          method: http.RequestMethod.POST,
          header: { 'Content-Type': 'application/json' },
          connectTimeout: 5000,
          readTimeout: 8000
        });
      return response.responseCode >= 200 && response.responseCode < 300;
    } catch (err) {
      return false;
    } finally {
      request.destroy();
    }
  }
}
