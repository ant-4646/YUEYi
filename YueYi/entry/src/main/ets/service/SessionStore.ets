import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';

/** Session snapshot persisted to Preferences so a cold start does not force a new login. */
export interface SessionSnapshot {
  loggedIn: boolean;
  token: string;
  nickname: string;
  avatar: string;
  userId: number;
  phone: string;
}

export function emptySession(): SessionSnapshot {
  return {
    loggedIn: false,
    token: '',
    nickname: '未登录',
    avatar: 'images/avatars/guest.png',
    userId: 0,
    phone: ''
  };
}

const STORE_NAME = 'yueyi_session';

export class SessionStore {
  private static opening: Promise<preferences.Preferences> | null = null;

  /** Call once from EntryAbility.onCreate; afterwards load/save wait for initialisation automatically. */
  static init(context: common.UIAbilityContext): void {
    if (SessionStore.opening === null) {
      SessionStore.opening = preferences.getPreferences(context, STORE_NAME);
    }
  }

  private static async store(): Promise<preferences.Preferences | null> {
    if (SessionStore.opening === null) {
      return null;
    }
    try {
      return await SessionStore.opening;
    } catch (err) {
      return null;
    }
  }

  static async save(snapshot: SessionSnapshot): Promise<void> {
    const store = await SessionStore.store();
    if (store === null) {
      return;
    }
    try {
      await store.put('loggedIn', snapshot.loggedIn);
      await store.put('token', snapshot.token);
      await store.put('nickname', snapshot.nickname);
      await store.put('avatar', snapshot.avatar);
      await store.put('userId', snapshot.userId);
      await store.put('phone', snapshot.phone);
      await store.flush();
    } catch (err) {
      // A persistence failure must not break the current session
    }
  }

  static async load(): Promise<SessionSnapshot> {
    const store = await SessionStore.store();
    if (store === null) {
      return emptySession();
    }
    try {
      const loggedIn = await store.get('loggedIn', false) as boolean;
      const userId = await store.get('userId', 0) as number;
      const token = await store.get('token', '') as string;
      const nickname = await store.get('nickname', '未登录') as string;
      const avatar = await store.get('avatar', 'images/avatars/guest.png') as string;
      const phone = await store.get('phone', '') as string;
      return {
        loggedIn: loggedIn && userId > 0,
        token: token,
        nickname: nickname,
        avatar: avatar,
        userId: userId,
        phone: phone
      };
    } catch (err) {
      return emptySession();
    }
  }

  static async clear(): Promise<void> {
    await SessionStore.save(emptySession());
  }
}
