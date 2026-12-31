import { http } from '@kit.NetworkKit';

/** Shape returned by the backend /tickets endpoint (see backend/app/api.py::_ticket_dict) */
export interface BackendTicket {
  id: number;
  eventId: number;
  eventTitle: string;
  eventDate: string;
  address: string;
  amount: number;
  code: string;
  status: string;
  createdAt: string;
}

interface ErrorBody {
  detail?: string;
}

/** Ticket API: the server wins once logged in; the page falls back to the local database when logged out or offline. */
export class TicketApiService {
  static baseUrl: string = 'http://10.0.2.2:8000/api/v1';

  private static async request(
    token: string, path: string, method: http.RequestMethod, body: string
  ): Promise<string> {
    const request = http.createHttp();
    try {
      const options: http.HttpRequestOptions = {
        method: method,
        header: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ' + token
        },
        connectTimeout: 5000,
        readTimeout: 8000
      };
      if (body.length > 0) {
        options.extraData = body;
      }
      const response = await request.request(TicketApiService.baseUrl + path, options);
      const text = typeof response.result === 'string' ? response.result : JSON.stringify(response.result);
      if (response.responseCode < 200 || response.responseCode >= 300) {
        let detail = 'HTTP ' + response.responseCode.toString();
        try {
          const parsed = JSON.parse(text) as ErrorBody;
          if (parsed.detail !== undefined && parsed.detail.length > 0) {
            detail = parsed.detail;
          }
        } catch (parseErr) {
          // Keep the raw status code in the message
        }
        throw new Error(detail);
      }
      return text;
    } finally {
      request.destroy();
    }
  }

  static async list(token: string): Promise<BackendTicket[]> {
    const text = await TicketApiService.request(token, '/tickets', http.RequestMethod.GET, '');
    return JSON.parse(text) as BackendTicket[];
  }

  static async create(token: string, eventId: number, amount: number): Promise<BackendTicket> {
    const text = await TicketApiService.request(token, '/tickets', http.RequestMethod.POST,
      JSON.stringify({ event_id: eventId, amount: amount }));
    return JSON.parse(text) as BackendTicket;
  }
}
