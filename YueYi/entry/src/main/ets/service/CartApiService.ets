import { http } from '@kit.NetworkKit';

export interface BackendCartItem {
  id: number;
  productId: number;
  name: string;
  category: string;
  price: number;
  quantity: number;
  cover: string;
  subtotal: number;
}

interface CartResponse {
  items: BackendCartItem[];
  total: number;
}

export class CartApiService {
  static baseUrl: string = 'http://10.0.2.2:8000/api/v1';

  private static async request(
    token: string, path: string, method: http.RequestMethod, body: string
  ): Promise<string> {
    const request = http.createHttp();
    const headers: Record<string, string> = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ' + token
    };
    const options: http.HttpRequestOptions = {
      method: method, header: headers, connectTimeout: 5000, readTimeout: 8000
    };
    if (body.length > 0) {
      options.extraData = body;
    }
    try {
      const response = await request.request(CartApiService.baseUrl + path, options);
      const text = typeof response.result === 'string' ? response.result : JSON.stringify(response.result);
      if (response.responseCode < 200 || response.responseCode >= 300) {
        throw new Error('HTTP ' + response.responseCode.toString());
      }
      return text;
    } finally {
      request.destroy();
    }
  }

  static async list(token: string): Promise<CartResponse> {
    const text = await CartApiService.request(token, '/cart', http.RequestMethod.GET, '');
    return JSON.parse(text) as CartResponse;
  }

  static async add(token: string, productId: number, quantity: number): Promise<void> {
    await CartApiService.request(token, '/cart', http.RequestMethod.POST,
      JSON.stringify({ productId: productId, quantity: quantity }));
  }

  static async remove(token: string, itemId: number): Promise<void> {
    await CartApiService.request(token, '/cart/' + itemId.toString(), http.RequestMethod.DELETE, '');
  }
}
