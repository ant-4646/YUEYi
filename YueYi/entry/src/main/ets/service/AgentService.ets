import { http } from '@kit.NetworkKit';
import { BackendContentService } from './BackendContentService';

interface AgentAnswer {
  reply: string;
  detail?: string;
}

export interface AgentResult {
  reply: string;
  action: string;
  payload: string;
  risk: string;
}

interface IntentAnswer {
  action: string;
  reply: string;
}

export class AgentService {
  static async intent(text: string, token: string): Promise<IntentAnswer> {
    const request = http.createHttp();
    try {
      const response = await request.request(BackendContentService.baseUrl + '/agent/intent', {
        method: http.RequestMethod.POST,
        header: { 'Content-Type': 'application/json', 'Authorization': 'Bearer ' + token },
        extraData: JSON.stringify({ text: text }),
        connectTimeout: 5000,
        readTimeout: 15000
      });
      const body = typeof response.result === 'string' ? response.result : JSON.stringify(response.result);
      const answer = JSON.parse(body) as IntentAnswer;
      if (response.responseCode !== 200) {
        throw new Error('intent unavailable');
      }
      return answer;
    } finally {
      request.destroy();
    }
  }

  static isQuestion(text: string): boolean {
    return /[?？]|什么|有什么|怎么|如何|为什么|区别|介绍一个|讲讲|有哪些|多少|哪里|几时|能否|吗/.test(text);
  }

  static async ask(text: string, token: string): Promise<string> {
    const request = http.createHttp();
    try {
      const response = await request.request(BackendContentService.baseUrl + '/agent/ask', {
        method: http.RequestMethod.POST,
        header: { 'Content-Type': 'application/json', 'Authorization': 'Bearer ' + token },
        extraData: JSON.stringify({ text: text }),
        connectTimeout: 5000,
        readTimeout: 20000
      });
      const body = typeof response.result === 'string' ? response.result : JSON.stringify(response.result);
      const answer = JSON.parse(body) as AgentAnswer;
      if (response.responseCode !== 200) {
        throw new Error(typeof answer.detail === 'string' ? answer.detail : '小粤云端问答暂不可用');
      }
      return answer.reply;
    } finally {
      request.destroy();
    }
  }

  static handle(input: string): AgentResult {
    const text = input.trim();
    if (text.length === 0) {
      return { reply: '我在，您想做什么？', action: 'none', payload: '', risk: 'read' };
    }
    if (text.indexOf('密码') >= 0 || text.indexOf('验证码') >= 0 ||
      text.indexOf('帮我登录') >= 0 || text.indexOf('替我登录') >= 0 ||
      text.indexOf('帮我注册') >= 0) {
      return {
        reply: '我不能替您登录或输入密码。可以为您打开登录页，由您本人填写手机号和验证码。',
        action: 'openLogin', payload: '', risk: 'navigate'
      };
    }
    if (text.indexOf('加购') >= 0 || text.indexOf('下单') >= 0 || text.indexOf('结算') >= 0 ||
      text.indexOf('支付') >= 0 || text.indexOf('付款') >= 0 || text.indexOf('帮我买') >= 0) {
      return {
        reply: '我不能替您加购、下单或付款。可以打开商品或购物车，最后确认必须由您本人完成。',
        action: 'refusePay', payload: '', risk: 'forbidden'
      };
    }
    if (text.indexOf('微信') >= 0 || text.indexOf('支付宝') >= 0 || text.indexOf('打电话') >= 0) {
      return {
        reply: '我只能操作粤遗 App，不能打开微信、支付宝或拨打电话。',
        action: 'refuseExternal', payload: '', risk: 'forbidden'
      };
    }
    return { reply: '我没太听明白，可以换个说法，或者直接用底部标签进入。', action: 'none', payload: '', risk: 'read' };
  }
}
