import { util } from '@kit.ArkTS';
import { relationalStore } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import {
  AppSettings, Banner, CartItem, CertificateStatus, ChatGroup, ChatMessage, CheckInRecord, CommentItem, Course,
  CourseLesson, EventTicket, Heritage, HeritageEvent, LearningRecord, MapHit, MapPlace,
  Friend, FriendRequest, ToolApplication, UserProfile, Workshop, createDefaultSettings
} from '../model/Models';
import {
  SEED_BANNERS, SEED_CHAT_MESSAGES, SEED_CHECKINS, SEED_COMMENTS, SEED_COURSES,
  SEED_COURSE_LESSONS, SEED_EVENTS, SEED_GROUPS, SEED_HERITAGE, SEED_PLACES,
  SEED_USERS, SEED_WORKSHOPS
} from './SeedData';
import { RawCourse, RawEvent, RawHeritage } from '../service/BackendContentService';

const DB_NAME: string = 'yueyi_v3.db';

const CREATE_SQL: string[] = [
  `CREATE TABLE IF NOT EXISTS heritage (
    id INTEGER PRIMARY KEY, title TEXT, category TEXT, region TEXT, is_local INTEGER,
    cover TEXT, video TEXT, duration TEXT, material_name TEXT, purchase_url TEXT,
    intro TEXT, story TEXT, story_title TEXT, address TEXT, lat REAL, lng REAL, sort INTEGER
  )`,
  `CREATE TABLE IF NOT EXISTS banners (
    id INTEGER PRIMARY KEY, title TEXT, subtitle TEXT, line TEXT, cover TEXT, heritage_id INTEGER
  )`,
  `CREATE TABLE IF NOT EXISTS workshops (
    id INTEGER PRIMARY KEY, name TEXT, heritage_id INTEGER, cover TEXT, address TEXT,
    intro TEXT, lat REAL, lng REAL, contact_name TEXT, phone TEXT, online TEXT
  )`,
  `CREATE TABLE IF NOT EXISTS courses (
    id INTEGER PRIMARY KEY, heritage_id INTEGER, title TEXT, subtitle TEXT, cover TEXT,
    lecturer TEXT, level TEXT, lesson_count INTEGER, total_minutes INTEGER, intro TEXT
  )`,
  `CREATE TABLE IF NOT EXISTS course_lessons (
    id INTEGER PRIMARY KEY, course_id INTEGER, title TEXT, video TEXT,
    start_sec INTEGER, end_sec INTEGER, duration TEXT, sort INTEGER
  )`,
  `CREATE TABLE IF NOT EXISTS cart_items (
    id INTEGER PRIMARY KEY AUTOINCREMENT, heritage_id INTEGER, name TEXT,
    cover TEXT, quantity INTEGER, created_at INTEGER
  )`,
  `CREATE TABLE IF NOT EXISTS event_tickets (
    id INTEGER PRIMARY KEY AUTOINCREMENT, user_id INTEGER, event_id INTEGER,
    event_title TEXT, event_date TEXT, address TEXT, amount INTEGER,
    code TEXT, status TEXT, created_at INTEGER
  )`,
  `CREATE TABLE IF NOT EXISTS learning_records (
    user_id INTEGER, course_id INTEGER, last_lesson_id INTEGER, completed_lessons TEXT,
    total_seconds INTEGER, updated_at INTEGER, UNIQUE(user_id, course_id)
  )`,
  `CREATE TABLE IF NOT EXISTS heritage_events (
    id INTEGER PRIMARY KEY, heritage_id INTEGER, title TEXT, category TEXT, cover TEXT,
    start_date TEXT, end_date TEXT, time_type TEXT, recurrence_text TEXT,
    address TEXT, lat REAL, lng REAL, organizer TEXT, booking TEXT, description TEXT
  )`,
  `CREATE TABLE IF NOT EXISTS comments (
    id INTEGER PRIMARY KEY AUTOINCREMENT, heritage_id INTEGER, user_name TEXT,
    avatar TEXT, content TEXT, created_at INTEGER
  )`,
  `CREATE TABLE IF NOT EXISTS map_places (
    id INTEGER PRIMARY KEY, name TEXT, category TEXT, address TEXT, lat REAL, lng REAL,
    description TEXT, heritage_id INTEGER
  )`,
  `CREATE TABLE IF NOT EXISTS chat_groups (
    id INTEGER PRIMARY KEY, name TEXT, type TEXT, cover TEXT, member_count INTEGER,
    last_message TEXT, last_time TEXT
  )`,
  `CREATE TABLE IF NOT EXISTS chat_messages (
    id INTEGER PRIMARY KEY AUTOINCREMENT, group_id INTEGER, user_name TEXT,
    avatar TEXT, content TEXT, created_at INTEGER, is_mine INTEGER
  )`,
  `CREATE TABLE IF NOT EXISTS check_ins (
    id INTEGER PRIMARY KEY AUTOINCREMENT, poi_name TEXT, photo TEXT, caption TEXT,
    address TEXT, lat REAL, lng REAL, created_at INTEGER, is_mine INTEGER
  )`,
  `CREATE TABLE IF NOT EXISTS users (
    id INTEGER PRIMARY KEY AUTOINCREMENT, phone TEXT UNIQUE, nickname TEXT, avatar TEXT
  )`,
  `CREATE TABLE IF NOT EXISTS submissions (
    id INTEGER PRIMARY KEY AUTOINCREMENT, user_id INTEGER, name TEXT, category TEXT,
    description TEXT, address TEXT, contact TEXT, images TEXT, status TEXT, created_at INTEGER,
    submission_type TEXT, event_start TEXT, event_end TEXT, recurrence TEXT
  )`,
  `CREATE TABLE IF NOT EXISTS tool_applications (
    id INTEGER PRIMARY KEY AUTOINCREMENT, user_id INTEGER, tool_id INTEGER, tool_name TEXT,
    workshop TEXT, deposit TEXT, applicant TEXT, phone TEXT, start_date TEXT, days INTEGER,
    need_mail INTEGER, address TEXT, note TEXT, status TEXT, created_at INTEGER
  )`,
  `CREATE TABLE IF NOT EXISTS friend_requests (
    id INTEGER PRIMARY KEY AUTOINCREMENT, from_user_id INTEGER, from_name TEXT,
    to_user_id INTEGER, message TEXT, status TEXT, created_at INTEGER
  )`,
  `CREATE TABLE IF NOT EXISTS friends (
    id INTEGER PRIMARY KEY AUTOINCREMENT, user_id INTEGER, friend_id INTEGER,
    friend_name TEXT, avatar TEXT, created_at INTEGER
  )`,
  `CREATE TABLE IF NOT EXISTS creator_applications (
    user_id INTEGER PRIMARY KEY, status TEXT, intro TEXT, updated_at INTEGER
  )`,
  `CREATE TABLE IF NOT EXISTS user_settings (
    user_id INTEGER PRIMARY KEY, font_scale REAL, dark_mode INTEGER, ai_enabled INTEGER,
    tts_enabled INTEGER, settings_done INTEGER, language TEXT,
    notify_enabled INTEGER, care_mode INTEGER, updated_at INTEGER
  )`,
  `CREATE TABLE IF NOT EXISTS agent_actions (
    id INTEGER PRIMARY KEY AUTOINCREMENT, intent TEXT, tool_name TEXT, risk_level TEXT,
    confirmed INTEGER, created_at INTEGER
  )`
];

export class AppDatabase {
  private static store: relationalStore.RdbStore | null = null;

  static async init(context: common.UIAbilityContext): Promise<void> {
    if (AppDatabase.store !== null) {
      return;
    }
    const config: relationalStore.StoreConfig = {
      name: DB_NAME,
      securityLevel: relationalStore.SecurityLevel.S1
    };
    const store = await relationalStore.getRdbStore(context, config);
    AppDatabase.store = store;
    for (let i = 0; i < CREATE_SQL.length; i++) {
      await store.executeSql(CREATE_SQL[i]);
    }
    try {
      await store.executeSql('ALTER TABLE user_settings ADD COLUMN language TEXT');
    } catch (err) {
      // The column already exists on fresh databases.
    }
    try {
      await store.executeSql('ALTER TABLE user_settings ADD COLUMN notify_enabled INTEGER DEFAULT 1');
    } catch (err) {
      // The column already exists on fresh databases.
    }
    try {
      await store.executeSql('UPDATE user_settings SET notify_enabled = 1 WHERE notify_enabled IS NULL');
    } catch (err) {
      // No existing rows to migrate.
    }
    try {
      await store.executeSql('ALTER TABLE user_settings ADD COLUMN care_mode INTEGER DEFAULT 0');
    } catch (err) {
      // The column already exists on fresh databases.
    }
    try {
      await store.executeSql('ALTER TABLE event_tickets ADD COLUMN amount INTEGER DEFAULT 0');
    } catch (err) {
      // The column already exists on fresh databases.
    }
    try {
      await store.executeSql('ALTER TABLE submissions ADD COLUMN submission_type TEXT');
      await store.executeSql('ALTER TABLE submissions ADD COLUMN event_start TEXT');
      await store.executeSql('ALTER TABLE submissions ADD COLUMN event_end TEXT');
      await store.executeSql('ALTER TABLE submissions ADD COLUMN recurrence TEXT');
    } catch (err) {
      // Columns already exist on fresh databases.
    }
    await AppDatabase.seedIfNeeded(store);
  }

  static isReady(): boolean {
    return AppDatabase.store !== null;
  }

  private static getStore(): relationalStore.RdbStore {
    if (AppDatabase.store === null) {
      throw new Error('database not ready');
    }
    return AppDatabase.store;
  }

  private static text(rs: relationalStore.ResultSet, name: string): string {
    const index = rs.getColumnIndex(name);
    if (index < 0 || rs.isColumnNull(index)) {
      return '';
    }
    return rs.getString(index);
  }

  private static number(rs: relationalStore.ResultSet, name: string): number {
    const index = rs.getColumnIndex(name);
    if (index < 0 || rs.isColumnNull(index)) {
      return 0;
    }
    return rs.getLong(index);
  }

  private static real(rs: relationalStore.ResultSet, name: string): number {
    const index = rs.getColumnIndex(name);
    if (index < 0 || rs.isColumnNull(index)) {
      return 0;
    }
    return rs.getDouble(index);
  }

  private static async isEmpty(store: relationalStore.RdbStore, table: string): Promise<boolean> {
    const rs = await store.querySql(`SELECT COUNT(*) AS c FROM ${table}`);
    let count = 0;
    if (rs.goToNextRow()) {
      count = AppDatabase.number(rs, 'c');
    }
    rs.close();
    return count === 0;
  }

  private static async seedIfNeeded(store: relationalStore.RdbStore): Promise<void> {
    if (await AppDatabase.isEmpty(store, 'heritage')) {
      for (let i = 0; i < SEED_HERITAGE.length; i++) {
        const item: Heritage = SEED_HERITAGE[i];
        const values: relationalStore.ValuesBucket = {
          id: item.id, title: item.title, category: item.category, region: item.region,
          is_local: item.isLocal ? 1 : 0, cover: item.cover, video: item.video,
          duration: item.duration, material_name: item.materialName,
          purchase_url: item.purchaseUrl, intro: item.intro, story: item.story,
          story_title: item.storyTitle, address: item.address, lat: item.lat,
          lng: item.lng, sort: item.sort
        };
        await store.insert('heritage', values);
      }
    }

    if (await AppDatabase.isEmpty(store, 'banners')) {
      for (let i = 0; i < SEED_BANNERS.length; i++) {
        const item = SEED_BANNERS[i];
        const values: relationalStore.ValuesBucket = {
          id: item.id, title: item.title, subtitle: item.subtitle, line: item.line,
          cover: item.cover, heritage_id: item.heritageId
        };
        await store.insert('banners', values);
      }
    }

    if (await AppDatabase.isEmpty(store, 'workshops')) {
      for (let i = 0; i < SEED_WORKSHOPS.length; i++) {
        const item = SEED_WORKSHOPS[i];
        const values: relationalStore.ValuesBucket = {
          id: item.id, name: item.name, heritage_id: item.heritageId, cover: item.cover,
          address: item.address, intro: item.intro, lat: item.lat, lng: item.lng,
          contact_name: item.contactName, phone: item.phoneMasked, online: item.online
        };
        await store.insert('workshops', values);
      }
    }

    if (await AppDatabase.isEmpty(store, 'map_places')) {
      for (let i = 0; i < SEED_PLACES.length; i++) {
        const item = SEED_PLACES[i];
        const values: relationalStore.ValuesBucket = {
          id: item.id, name: item.name, category: item.category, address: item.address,
          lat: item.lat, lng: item.lng, description: item.description,
          heritage_id: item.heritageId
        };
        await store.insert('map_places', values);
      }
    }

    if (await AppDatabase.isEmpty(store, 'courses')) {
      for (let i = 0; i < SEED_COURSES.length; i++) {
        const item: Course = SEED_COURSES[i];
        const values: relationalStore.ValuesBucket = {
          id: item.id, heritage_id: item.heritageId, title: item.title,
          subtitle: item.subtitle, cover: item.cover, lecturer: item.lecturer,
          level: item.level, lesson_count: item.lessonCount,
          total_minutes: item.totalMinutes, intro: item.intro
        };
        await store.insert('courses', values);
      }
    }
    if (await AppDatabase.isEmpty(store, 'course_lessons')) {
      for (let i = 0; i < SEED_COURSE_LESSONS.length; i++) {
        const item: CourseLesson = SEED_COURSE_LESSONS[i];
        const values: relationalStore.ValuesBucket = {
          id: item.id, course_id: item.courseId, title: item.title, video: item.video,
          start_sec: item.startSec, end_sec: item.endSec, duration: item.duration,
          sort: item.sort
        };
        await store.insert('course_lessons', values);
      }
    }

    if (await AppDatabase.isEmpty(store, 'heritage_events')) {
      for (let i = 0; i < SEED_EVENTS.length; i++) {
        const item: HeritageEvent = SEED_EVENTS[i];
        const values: relationalStore.ValuesBucket = {
          id: item.id, heritage_id: item.heritageId, title: item.title,
          category: item.category, cover: item.cover, start_date: item.startDate,
          end_date: item.endDate, time_type: item.timeType,
          recurrence_text: item.recurrenceText, address: item.address,
          lat: item.lat, lng: item.lng, organizer: item.organizer,
          booking: item.booking, description: item.description
        };
        await store.insert('heritage_events', values);
      }
    }

    if (await AppDatabase.isEmpty(store, 'chat_groups')) {
      for (let i = 0; i < SEED_GROUPS.length; i++) {
        const item = SEED_GROUPS[i];
        const values: relationalStore.ValuesBucket = {
          id: item.id, name: item.name, type: item.type, cover: item.cover,
          member_count: item.memberCount, last_message: item.lastMessage,
          last_time: item.lastTime
        };
        await store.insert('chat_groups', values);
      }
    }

    if (await AppDatabase.isEmpty(store, 'chat_messages')) {
      for (let i = 0; i < SEED_CHAT_MESSAGES.length; i++) {
        const item = SEED_CHAT_MESSAGES[i];
        const values: relationalStore.ValuesBucket = {
          group_id: item.groupId, user_name: item.userName, avatar: item.avatar,
          content: item.content, created_at: item.createdAt, is_mine: item.isMine ? 1 : 0
        };
        await store.insert('chat_messages', values);
      }
    }

    if (await AppDatabase.isEmpty(store, 'comments')) {
      for (let i = 0; i < SEED_COMMENTS.length; i++) {
        const item = SEED_COMMENTS[i];
        const values: relationalStore.ValuesBucket = {
          heritage_id: item.heritageId, user_name: item.userName, avatar: item.avatar,
          content: item.content, created_at: item.createdAt
        };
        await store.insert('comments', values);
      }
    }

    if (await AppDatabase.isEmpty(store, 'check_ins')) {
      for (let i = 0; i < SEED_CHECKINS.length; i++) {
        const item = SEED_CHECKINS[i];
        const values: relationalStore.ValuesBucket = {
          poi_name: item.poiName, photo: item.photo, caption: item.caption,
          address: item.address, lat: item.lat, lng: item.lng,
          created_at: item.createdAt, is_mine: item.isMine ? 1 : 0
        };
        await store.insert('check_ins', values);
      }
    }

    if (await AppDatabase.isEmpty(store, 'users')) {
      for (let i = 0; i < SEED_USERS.length; i++) {
        const item = SEED_USERS[i];
        const values: relationalStore.ValuesBucket = {
          id: item.id, phone: item.phone, nickname: item.nickname, avatar: item.avatar
        };
        await store.insert('users', values);
      }
    }
  }

  static async applyBackendHeritage(items: RawHeritage[]): Promise<void> {
    const store = AppDatabase.getStore();
    for (let i = 0; i < items.length; i++) {
      const item = items[i];
      const values: relationalStore.ValuesBucket = {
        title: item.title, category: item.category, region: item.region,
        cover: item.cover, intro: item.intro, material_name: item.materialName,
        purchase_url: item.purchaseUrl, address: item.address
      };
      const predicates = new relationalStore.RdbPredicates('heritage');
      predicates.equalTo('id', item.id);
      const count = await store.update(values, predicates);
      if (count === 0) {
        values.id = item.id;
        values.is_local = 0;
        values.video = '';
        values.duration = '';
        values.story = '';
        values.story_title = '';
        values.lat = 0;
        values.lng = 0;
        values.sort = item.id;
        await store.insert('heritage', values);
      }
    }
  }

  static async applyBackendEvents(items: RawEvent[]): Promise<void> {
    const store = AppDatabase.getStore();
    for (let i = 0; i < items.length; i++) {
      const item = items[i];
      const values: relationalStore.ValuesBucket = {
        title: item.title, category: item.category, start_date: item.startDate,
        end_date: item.endDate, address: item.address, cover: item.cover,
        description: item.intro
      };
      const predicates = new relationalStore.RdbPredicates('heritage_events');
      predicates.equalTo('id', item.id);
      const count = await store.update(values, predicates);
      if (count === 0) {
        values.id = item.id;
        values.heritage_id = 0;
        values.time_type = '';
        values.recurrence_text = '';
        values.lat = 0;
        values.lng = 0;
        values.organizer = '';
        values.booking = '';
        await store.insert('heritage_events', values);
      }
    }
  }

  static async applyBackendCourses(items: RawCourse[]): Promise<void> {
    const store = AppDatabase.getStore();
    for (let i = 0; i < items.length; i++) {
      const item = items[i];
      const values: relationalStore.ValuesBucket = {
        heritage_id: item.heritageId, title: item.title, subtitle: item.subtitle,
        cover: item.cover, lecturer: item.lecturer, level: item.level,
        lesson_count: item.lessonCount, total_minutes: item.totalMinutes, intro: item.intro
      };
      const predicates = new relationalStore.RdbPredicates('courses');
      predicates.equalTo('id', item.id);
      const count = await store.update(values, predicates);
      if (count === 0) {
        values.id = item.id;
        await store.insert('courses', values);
      }
    }
  }

  static async getHeritage(): Promise<Heritage[]> {
    const rs = await AppDatabase.getStore().querySql('SELECT * FROM heritage ORDER BY sort ASC');
    const list: Heritage[] = [];
    while (rs.goToNextRow()) {
      list.push({
        id: AppDatabase.number(rs, 'id'), title: AppDatabase.text(rs, 'title'),
        category: AppDatabase.text(rs, 'category'), region: AppDatabase.text(rs, 'region'),
        isLocal: AppDatabase.number(rs, 'is_local') === 1,
        cover: AppDatabase.text(rs, 'cover'), video: AppDatabase.text(rs, 'video'),
        duration: AppDatabase.text(rs, 'duration'),
        materialName: AppDatabase.text(rs, 'material_name'),
        purchaseUrl: AppDatabase.text(rs, 'purchase_url'),
        intro: AppDatabase.text(rs, 'intro'), story: AppDatabase.text(rs, 'story'),
        storyTitle: AppDatabase.text(rs, 'story_title'),
        address: AppDatabase.text(rs, 'address'), lat: AppDatabase.real(rs, 'lat'),
        lng: AppDatabase.real(rs, 'lng'), sort: AppDatabase.number(rs, 'sort')
      });
    }
    rs.close();
    return list;
  }

  static async getBanners(): Promise<Banner[]> {
    const rs = await AppDatabase.getStore().querySql('SELECT * FROM banners ORDER BY id ASC');
    const list: Banner[] = [];
    while (rs.goToNextRow()) {
      list.push({
        id: AppDatabase.number(rs, 'id'), title: AppDatabase.text(rs, 'title'),
        subtitle: AppDatabase.text(rs, 'subtitle'), line: AppDatabase.text(rs, 'line'),
        cover: AppDatabase.text(rs, 'cover'), heritageId: AppDatabase.number(rs, 'heritage_id')
      });
    }
    rs.close();
    return list;
  }

  static async getCourses(): Promise<Course[]> {
    const rs = await AppDatabase.getStore().querySql('SELECT * FROM courses ORDER BY id ASC');
    const list: Course[] = [];
    while (rs.goToNextRow()) {
      list.push({
        id: AppDatabase.number(rs, 'id'),
        heritageId: AppDatabase.number(rs, 'heritage_id'),
        title: AppDatabase.text(rs, 'title'),
        subtitle: AppDatabase.text(rs, 'subtitle'),
        cover: AppDatabase.text(rs, 'cover'),
        lecturer: AppDatabase.text(rs, 'lecturer'),
        level: AppDatabase.text(rs, 'level'),
        lessonCount: AppDatabase.number(rs, 'lesson_count'),
        totalMinutes: AppDatabase.number(rs, 'total_minutes'),
        intro: AppDatabase.text(rs, 'intro')
      });
    }
    rs.close();
    return list;
  }

  static async getCourseLessons(courseId: number): Promise<CourseLesson[]> {
    const rs = await AppDatabase.getStore().querySql(
      'SELECT * FROM course_lessons WHERE course_id = ? ORDER BY sort ASC', [courseId]);
    const list: CourseLesson[] = [];
    while (rs.goToNextRow()) {
      list.push({
        id: AppDatabase.number(rs, 'id'),
        courseId: AppDatabase.number(rs, 'course_id'),
        title: AppDatabase.text(rs, 'title'),
        video: AppDatabase.text(rs, 'video'),
        startSec: AppDatabase.number(rs, 'start_sec'),
        endSec: AppDatabase.number(rs, 'end_sec'),
        duration: AppDatabase.text(rs, 'duration'),
        sort: AppDatabase.number(rs, 'sort')
      });
    }
    rs.close();
    return list;
  }

  static async getCart(): Promise<CartItem[]> {
    const rs = await AppDatabase.getStore().querySql(
      'SELECT * FROM cart_items ORDER BY created_at DESC', []);
    const list: CartItem[] = [];
    while (rs.goToNextRow()) {
      list.push({
        id: AppDatabase.number(rs, 'id'),
        heritageId: AppDatabase.number(rs, 'heritage_id'),
        name: AppDatabase.text(rs, 'name'),
        cover: AppDatabase.text(rs, 'cover'),
        quantity: AppDatabase.number(rs, 'quantity'),
        createdAt: AppDatabase.number(rs, 'created_at')
      });
    }
    rs.close();
    return list;
  }

  static async addToCart(heritageId: number, name: string, cover: string): Promise<void> {
    const store = AppDatabase.getStore();
    const rs = await store.querySql(
      'SELECT id, quantity FROM cart_items WHERE heritage_id = ?', [heritageId]);
    if (rs.goToNextRow()) {
      const id = AppDatabase.number(rs, 'id');
      const quantity = AppDatabase.number(rs, 'quantity');
      rs.close();
      const values: relationalStore.ValuesBucket = { quantity: quantity + 1 };
      const predicates = new relationalStore.RdbPredicates('cart_items');
      predicates.equalTo('id', id);
      await store.update(values, predicates);
      return;
    }
    rs.close();
    const values: relationalStore.ValuesBucket = {
      heritage_id: heritageId, name: name, cover: cover,
      quantity: 1, created_at: Date.now()
    };
    await store.insert('cart_items', values);
  }

  static async removeFromCart(id: number): Promise<void> {
    const predicates = new relationalStore.RdbPredicates('cart_items');
    predicates.equalTo('id', id);
    await AppDatabase.getStore().delete(predicates);
  }

  static async getTickets(userId: number): Promise<EventTicket[]> {
    const rs = await AppDatabase.getStore().querySql(
      'SELECT * FROM event_tickets WHERE user_id = ? ORDER BY created_at DESC', [userId]);
    const list: EventTicket[] = [];
    while (rs.goToNextRow()) {
      list.push({
        id: AppDatabase.number(rs, 'id'),
        userId: AppDatabase.number(rs, 'user_id'),
        eventId: AppDatabase.number(rs, 'event_id'),
        eventTitle: AppDatabase.text(rs, 'event_title'),
        eventDate: AppDatabase.text(rs, 'event_date'),
        address: AppDatabase.text(rs, 'address'),
        amount: AppDatabase.number(rs, 'amount'),
        code: AppDatabase.text(rs, 'code'),
        status: AppDatabase.text(rs, 'status'),
        createdAt: AppDatabase.number(rs, 'created_at')
      });
    }
    rs.close();
    return list;
  }

  static async addTicket(userId: number, event: HeritageEvent, amount: number): Promise<boolean> {
    const code = 'YY' + util.generateRandomUUID();
    const store = AppDatabase.getStore();
    await store.executeSql(
      'INSERT INTO event_tickets (user_id, event_id, event_title, event_date, address, amount, code, status, created_at) ' +
      'SELECT ?, ?, ?, ?, ?, ?, ?, ?, ? WHERE NOT EXISTS ' +
      '(SELECT 1 FROM event_tickets WHERE user_id = ? AND event_id = ?)',
      [userId, event.id, event.title, event.startDate, event.address, amount, code,
        '待使用', Date.now(), userId, event.id]);
    const result = await store.querySql('SELECT id FROM event_tickets WHERE code = ?', [code]);
    try {
      return result.goToNextRow();
    } finally {
      result.close();
    }
  }

  static async getCreatorStatus(userId: number): Promise<string> {
    if (userId <= 0) {
      return 'none';
    }
    const rs = await AppDatabase.getStore().querySql(
      'SELECT status FROM creator_applications WHERE user_id = ?', [userId]);
    if (rs.goToNextRow()) {
      return AppDatabase.text(rs, 'status');
    }
    return 'none';
  }

  static async applyCreator(userId: number, intro: string): Promise<void> {
    await AppDatabase.getStore().executeSql(
      'INSERT OR REPLACE INTO creator_applications (user_id, status, intro, updated_at) ' +
      'VALUES (?, ?, ?, ?)', [userId, 'pending', intro, Date.now()]);
  }

  static async approveCreator(userId: number): Promise<void> {
    await AppDatabase.getStore().executeSql(
      "UPDATE creator_applications SET status = 'approved', updated_at = ? WHERE user_id = ?",
      [Date.now(), userId]);
  }

  static async addToolApplication(userId: number, toolId: number, toolName: string,
    workshop: string, deposit: string, applicant: string, phone: string,
    startDate: string, days: number, needMail: number, address: string,
    note: string): Promise<void> {
    const values: relationalStore.ValuesBucket = {
      user_id: userId, tool_id: toolId, tool_name: toolName, workshop: workshop,
      deposit: deposit, applicant: applicant, phone: phone, start_date: startDate,
      days: days, need_mail: needMail, address: address, note: note,
      status: '待工坊确认', created_at: Date.now()
    };
    await AppDatabase.getStore().insert('tool_applications', values);
  }

  static async getToolApplications(userId: number): Promise<ToolApplication[]> {
    const rs = await AppDatabase.getStore().querySql(
      'SELECT * FROM tool_applications WHERE user_id = ? ORDER BY created_at DESC', [userId]);
    const list: ToolApplication[] = [];
    while (rs.goToNextRow()) {
      list.push({
        id: AppDatabase.number(rs, 'id'),
        toolId: AppDatabase.number(rs, 'tool_id'),
        toolName: AppDatabase.text(rs, 'tool_name'),
        workshop: AppDatabase.text(rs, 'workshop'),
        deposit: AppDatabase.text(rs, 'deposit'),
        applicant: AppDatabase.text(rs, 'applicant'),
        phone: AppDatabase.text(rs, 'phone'),
        startDate: AppDatabase.text(rs, 'start_date'),
        days: AppDatabase.number(rs, 'days'),
        needMail: AppDatabase.number(rs, 'need_mail'),
        address: AppDatabase.text(rs, 'address'),
        note: AppDatabase.text(rs, 'note'),
        status: AppDatabase.text(rs, 'status'),
        createdAt: AppDatabase.number(rs, 'created_at')
      });
    }
    rs.close();
    return list;
  }

  static async getCertificateStatus(userId: number): Promise<CertificateStatus> {
    let learningDone = false;
    if (userId > 0) {
      const records = await AppDatabase.getLearningRecords(userId);
      for (let i = 0; i < records.length; i++) {
        const lessons = records[i].completedLessons.length > 0
          ? records[i].completedLessons.split(',').length : 0;
        if (lessons >= 3 || records[i].totalSeconds >= 300) {
          learningDone = true;
          break;
        }
      }
    }

    let assignmentStatus = 'none';
    const rs = await AppDatabase.getStore().querySql(
      'SELECT status FROM submissions WHERE user_id = ? AND submission_type = ? ' +
      'ORDER BY created_at DESC LIMIT 1', [userId, 'certificate_course']);
    if (rs.goToNextRow()) {
      assignmentStatus = AppDatabase.text(rs, 'status');
    }
    // Lightweight certificate: 3 chapter tasks are enough to unlock it.
    // The assignment remains optional and no longer blocks the certificate.
    return {
      progress: learningDone ? 100 : 50,
      learningDone: learningDone,
      assignmentStatus: assignmentStatus,
      ready: learningDone
    };
  }

  static async submitCertificateAssignment(userId: number, text: string): Promise<void> {
    await AppDatabase.addSubmission(userId, '非遗课程作业', '证书', text, '', '', '',
      'certificate_course', '', '', '');
  }

  static async approveCertificateAssignment(userId: number): Promise<void> {
    await AppDatabase.getStore().executeSql(
      "UPDATE submissions SET status = 'approved' WHERE user_id = ? AND submission_type = ?",
      [userId, 'certificate_course']);
  }

  static async markCertificateLearning(userId: number): Promise<void> {
    const rs = await AppDatabase.getStore().querySql(
      'SELECT id FROM learning_records WHERE user_id = ? AND course_id = ?', [userId, 1]);
    if (rs.goToNextRow()) {
      await AppDatabase.getStore().executeSql(
        'UPDATE learning_records SET last_lesson_id = ?, completed_lessons = ?, ' +
        'total_seconds = ?, updated_at = ? WHERE user_id = ? AND course_id = ?',
        [4, '1,2,3,4', 600, Date.now(), userId, 1]);
    } else {
      await AppDatabase.saveLearning({
        userId: userId, courseId: 1, lastLessonId: 4,
        completedLessons: '1,2,3,4', totalSeconds: 600, updatedAt: Date.now()
      });
    }
  }

  static async getLearningRecords(userId: number): Promise<LearningRecord[]> {
    const rs = await AppDatabase.getStore().querySql(
      'SELECT * FROM learning_records WHERE user_id = ? ORDER BY updated_at DESC', [userId]);
    const list: LearningRecord[] = [];
    while (rs.goToNextRow()) {
      list.push({
        userId: AppDatabase.number(rs, 'user_id'),
        courseId: AppDatabase.number(rs, 'course_id'),
        lastLessonId: AppDatabase.number(rs, 'last_lesson_id'),
        completedLessons: AppDatabase.text(rs, 'completed_lessons'),
        totalSeconds: AppDatabase.number(rs, 'total_seconds'),
        updatedAt: AppDatabase.number(rs, 'updated_at')
      });
    }
    rs.close();
    return list;
  }

  static async saveLearning(record: LearningRecord): Promise<void> {
    const values: relationalStore.ValuesBucket = {
      user_id: record.userId, course_id: record.courseId,
      last_lesson_id: record.lastLessonId,
      completed_lessons: record.completedLessons,
      total_seconds: record.totalSeconds, updated_at: record.updatedAt
    };
    const predicates = new relationalStore.RdbPredicates('learning_records');
    predicates.equalTo('user_id', record.userId);
    predicates.and();
    predicates.equalTo('course_id', record.courseId);
    const count = await AppDatabase.getStore().update(values, predicates);
    if (count === 0) {
      await AppDatabase.getStore().insert('learning_records', values);
    }
  }

  static async findMapLocation(keyword: string): Promise<MapHit | null> {
    const k = keyword.trim();
    if (k.length === 0) {
      return null;
    }
    const hits: MapHit[] = [];
    const workshops = await AppDatabase.getWorkshops();
    for (let i = 0; i < workshops.length; i++) {
      const item = workshops[i];
      if (item.lat !== 0 && item.lng !== 0 && item.address.length > 0 &&
        (item.name.indexOf(k) >= 0 || item.address.indexOf(k) >= 0)) {
        hits.push({
          name: item.name, address: item.address, lat: item.lat,
          lng: item.lng, type: '工坊'
        });
      }
    }
    const places = await AppDatabase.getMapPlaces();
    for (let i = 0; i < places.length; i++) {
      const item = places[i];
      if (item.lat !== 0 && item.lng !== 0 && item.address.length > 0 &&
        (item.name.indexOf(k) >= 0 || item.address.indexOf(k) >= 0)) {
        hits.push({
          name: item.name, address: item.address, lat: item.lat,
          lng: item.lng, type: '地点'
        });
      }
    }
    const events = await AppDatabase.getEvents();
    for (let i = 0; i < events.length; i++) {
      const item = events[i];
      if (item.lat !== 0 && item.lng !== 0 && item.address.length > 0 &&
        (item.title.indexOf(k) >= 0 || item.address.indexOf(k) >= 0 ||
          item.recurrenceText.indexOf(k) >= 0)) {
        hits.push({
          name: item.title, address: item.address, lat: item.lat,
          lng: item.lng, type: '活动'
        });
      }
    }
    const heritage = await AppDatabase.getHeritage();
    for (let i = 0; i < heritage.length; i++) {
      const item = heritage[i];
      if (item.lat !== 0 && item.lng !== 0 && item.address.length > 0 &&
        (item.title.indexOf(k) >= 0 || item.address.indexOf(k) >= 0)) {
        hits.push({
          name: item.title, address: item.address, lat: item.lat,
          lng: item.lng, type: '非遗'
        });
      }
    }
    for (let i = 0; i < hits.length; i++) {
      if (hits[i].name === k) {
        return hits[i];
      }
    }
    return hits.length > 0 ? hits[0] : null;
  }

  static async getEvents(): Promise<HeritageEvent[]> {
    const rs = await AppDatabase.getStore().querySql(
      'SELECT * FROM heritage_events ORDER BY start_date ASC');
    const list: HeritageEvent[] = [];
    while (rs.goToNextRow()) {
      list.push({
        id: AppDatabase.number(rs, 'id'),
        heritageId: AppDatabase.number(rs, 'heritage_id'),
        title: AppDatabase.text(rs, 'title'),
        category: AppDatabase.text(rs, 'category'),
        cover: AppDatabase.text(rs, 'cover'),
        startDate: AppDatabase.text(rs, 'start_date'),
        endDate: AppDatabase.text(rs, 'end_date'),
        timeType: AppDatabase.text(rs, 'time_type'),
        recurrenceText: AppDatabase.text(rs, 'recurrence_text'),
        address: AppDatabase.text(rs, 'address'),
        lat: AppDatabase.real(rs, 'lat'),
        lng: AppDatabase.real(rs, 'lng'),
        organizer: AppDatabase.text(rs, 'organizer'),
        booking: AppDatabase.text(rs, 'booking'),
        description: AppDatabase.text(rs, 'description')
      });
    }
    rs.close();
    return list;
  }

  static async getWorkshops(): Promise<Workshop[]> {
    const rs = await AppDatabase.getStore().querySql('SELECT * FROM workshops ORDER BY id ASC');
    const list: Workshop[] = [];
    while (rs.goToNextRow()) {
      list.push({
        id: AppDatabase.number(rs, 'id'), name: AppDatabase.text(rs, 'name'),
        heritageId: AppDatabase.number(rs, 'heritage_id'), cover: AppDatabase.text(rs, 'cover'),
        address: AppDatabase.text(rs, 'address'), intro: AppDatabase.text(rs, 'intro'),
        lat: AppDatabase.real(rs, 'lat'), lng: AppDatabase.real(rs, 'lng'),
        contactName: AppDatabase.text(rs, 'contact_name'),
        phoneMasked: AppDatabase.text(rs, 'phone'),
        online: AppDatabase.text(rs, 'online')
      });
    }
    rs.close();
    return list;
  }

  static async getComments(heritageId: number): Promise<CommentItem[]> {
    const rs = await AppDatabase.getStore().querySql(
      'SELECT * FROM comments WHERE heritage_id = ? ORDER BY created_at DESC', [heritageId]);
    const list: CommentItem[] = [];
    while (rs.goToNextRow()) {
      list.push({
        id: AppDatabase.number(rs, 'id'), heritageId: AppDatabase.number(rs, 'heritage_id'),
        userName: AppDatabase.text(rs, 'user_name'), avatar: AppDatabase.text(rs, 'avatar'),
        content: AppDatabase.text(rs, 'content'), createdAt: AppDatabase.number(rs, 'created_at')
      });
    }
    rs.close();
    return list;
  }

  static async addComment(heritageId: number, userName: string, avatar: string,
    content: string): Promise<void> {
    const values: relationalStore.ValuesBucket = {
      heritage_id: heritageId, user_name: userName, avatar: avatar,
      content: content, created_at: Date.now()
    };
    await AppDatabase.getStore().insert('comments', values);
  }

  static async getMapPlaces(): Promise<MapPlace[]> {
    const rs = await AppDatabase.getStore().querySql('SELECT * FROM map_places ORDER BY id ASC');
    const list: MapPlace[] = [];
    while (rs.goToNextRow()) {
      list.push({
        id: AppDatabase.number(rs, 'id'), name: AppDatabase.text(rs, 'name'),
        category: AppDatabase.text(rs, 'category'), address: AppDatabase.text(rs, 'address'),
        lat: AppDatabase.real(rs, 'lat'), lng: AppDatabase.real(rs, 'lng'),
        description: AppDatabase.text(rs, 'description'),
        heritageId: AppDatabase.number(rs, 'heritage_id')
      });
    }
    rs.close();
    return list;
  }

  static async addChatGroup(name: string, type: string, reason: string): Promise<void> {
    const store = AppDatabase.getStore();
    let maxId = 0;
    const rs = await store.querySql('SELECT MAX(id) AS max_id FROM chat_groups');
    if (rs.goToNextRow()) {
      maxId = AppDatabase.number(rs, 'max_id');
    }
    rs.close();
    const values: relationalStore.ValuesBucket = {
      id: maxId + 1, name: name, type: type, cover: 'images/avatars/a1.png',
      member_count: 1, last_message: reason, last_time: '刚刚'
    };
    await store.insert('chat_groups', values);
  }

  /** Find an existing 1:1 chat with this person, or create one. */
  static async findOrCreatePrivateChat(name: string): Promise<number> {
    const store = AppDatabase.getStore();
    const rs = await store.querySql(
      "SELECT id FROM chat_groups WHERE type = '私聊' AND name = ? LIMIT 1", [name]);
    if (rs.goToNextRow()) {
      const id = AppDatabase.number(rs, 'id');
      rs.close();
      return id;
    }
    rs.close();
    let maxId = 0;
    const maxRs = await store.querySql('SELECT MAX(id) AS max_id FROM chat_groups');
    if (maxRs.goToNextRow()) {
      maxId = AppDatabase.number(maxRs, 'max_id');
    }
    maxRs.close();
    const values: relationalStore.ValuesBucket = {
      id: maxId + 1, name: name, type: '私聊', cover: 'images/avatars/a1.png',
      member_count: 2, last_message: '开始私聊吧', last_time: '刚刚'
    };
    await store.insert('chat_groups', values);
    return maxId + 1;
  }

  static async getChatGroupById(id: number): Promise<ChatGroup | null> {
    const rs = await AppDatabase.getStore().querySql(
      'SELECT * FROM chat_groups WHERE id = ?', [id]);
    if (!rs.goToNextRow()) {
      rs.close();
      return null;
    }
    const group: ChatGroup = {
      id: AppDatabase.number(rs, 'id'), name: AppDatabase.text(rs, 'name'),
      type: AppDatabase.text(rs, 'type'), cover: AppDatabase.text(rs, 'cover'),
      memberCount: AppDatabase.number(rs, 'member_count'),
      lastMessage: AppDatabase.text(rs, 'last_message'),
      lastTime: AppDatabase.text(rs, 'last_time')
    };
    rs.close();
    return group;
  }

  // ---- Friends ----

  /** Resolve a display name to a local user id, creating a lightweight user row if needed. */
  static async resolveUserIdByName(name: string): Promise<number> {
    const store = AppDatabase.getStore();
    const rs = await store.querySql('SELECT id FROM users WHERE nickname = ? LIMIT 1', [name]);
    if (rs.goToNextRow()) {
      const id = AppDatabase.number(rs, 'id');
      rs.close();
      return id;
    }
    rs.close();
    let maxId = 1000;
    const maxRs = await store.querySql('SELECT MAX(id) AS max_id FROM users');
    if (maxRs.goToNextRow()) {
      maxId = Math.max(maxId, AppDatabase.number(maxRs, 'max_id'));
    }
    maxRs.close();
    const values: relationalStore.ValuesBucket = {
      id: maxId + 1, phone: '', nickname: name, avatar: 'images/avatars/a1.png'
    };
    await store.insert('users', values);
    return maxId + 1;
  }

  static async areFriends(userId: number, friendId: number): Promise<boolean> {
    const rs = await AppDatabase.getStore().querySql(
      'SELECT id FROM friends WHERE user_id = ? AND friend_id = ? LIMIT 1', [userId, friendId]);
    const found = rs.goToNextRow();
    rs.close();
    return found;
  }

  static async hasPendingRequest(userId: number, friendId: number): Promise<boolean> {
    const rs = await AppDatabase.getStore().querySql(
      "SELECT id FROM friend_requests WHERE from_user_id = ? AND to_user_id = ? " +
      "AND status = 'pending' LIMIT 1", [userId, friendId]);
    const found = rs.goToNextRow();
    rs.close();
    return found;
  }

  static async sendFriendRequest(fromUserId: number, fromName: string,
    toName: string, message: string): Promise<void> {
    const toUserId = await AppDatabase.resolveUserIdByName(toName);
    if (toUserId === fromUserId) {
      throw new Error('self');
    }
    if (await AppDatabase.hasPendingRequest(fromUserId, toUserId)) {
      throw new Error('pending');
    }
    if (await AppDatabase.areFriends(fromUserId, toUserId)) {
      throw new Error('friend');
    }
    const values: relationalStore.ValuesBucket = {
      from_user_id: fromUserId, from_name: fromName, to_user_id: toUserId,
      message: message, status: 'pending', created_at: Date.now()
    };
    await AppDatabase.getStore().insert('friend_requests', values);
  }

  static async getIncomingRequests(userId: number): Promise<FriendRequest[]> {
    const rs = await AppDatabase.getStore().querySql(
      "SELECT * FROM friend_requests WHERE to_user_id = ? AND status = 'pending' " +
      'ORDER BY created_at DESC', [userId]);
    const list: FriendRequest[] = [];
    while (rs.goToNextRow()) {
      list.push({
        id: AppDatabase.number(rs, 'id'),
        fromUserId: AppDatabase.number(rs, 'from_user_id'),
        fromName: AppDatabase.text(rs, 'from_name'),
        toUserId: AppDatabase.number(rs, 'to_user_id'),
        message: AppDatabase.text(rs, 'message'),
        status: AppDatabase.text(rs, 'status'),
        createdAt: AppDatabase.number(rs, 'created_at')
      });
    }
    rs.close();
    return list;
  }

  static async respondFriendRequest(requestId: number, accept: boolean,
    ownerId: number, ownerName: string): Promise<void> {
    const store = AppDatabase.getStore();
    const rs = await store.querySql('SELECT * FROM friend_requests WHERE id = ?', [requestId]);
    if (!rs.goToNextRow()) {
      rs.close();
      return;
    }
    const fromUserId = AppDatabase.number(rs, 'from_user_id');
    const fromName = AppDatabase.text(rs, 'from_name');
    rs.close();
    const status: relationalStore.ValuesBucket = {
      status: accept ? 'accepted' : 'rejected'
    };
    const predicates = new relationalStore.RdbPredicates('friend_requests');
    predicates.equalTo('id', requestId);
    await store.update(status, predicates);
    if (!accept) {
      return;
    }
    // Both directions so each side sees the other in the friend list.
    await store.insert('friends', {
      user_id: ownerId, friend_id: fromUserId, friend_name: fromName,
      avatar: 'images/avatars/a1.png', created_at: Date.now()
    });
    await store.insert('friends', {
      user_id: fromUserId, friend_id: ownerId, friend_name: ownerName,
      avatar: 'images/avatars/a1.png', created_at: Date.now()
    });
  }

  static async getFriends(userId: number): Promise<Friend[]> {
    const rs = await AppDatabase.getStore().querySql(
      'SELECT * FROM friends WHERE user_id = ? ORDER BY created_at DESC', [userId]);
    const list: Friend[] = [];
    while (rs.goToNextRow()) {
      list.push({
        id: AppDatabase.number(rs, 'id'),
        userId: AppDatabase.number(rs, 'user_id'),
        friendId: AppDatabase.number(rs, 'friend_id'),
        friendName: AppDatabase.text(rs, 'friend_name'),
        avatar: AppDatabase.text(rs, 'avatar'),
        createdAt: AppDatabase.number(rs, 'created_at')
      });
    }
    rs.close();
    return list;
  }

  static async updateUserAvatar(userId: number, avatar: string): Promise<void> {
    if (userId <= 0) {
      return;
    }
    const values: relationalStore.ValuesBucket = { avatar: avatar };
    const predicates = new relationalStore.RdbPredicates('users');
    predicates.equalTo('id', userId);
    await AppDatabase.getStore().update(values, predicates);
  }

  static async getChatGroups(): Promise<ChatGroup[]> {
    const rs = await AppDatabase.getStore().querySql('SELECT * FROM chat_groups ORDER BY id ASC');
    const list: ChatGroup[] = [];
    while (rs.goToNextRow()) {
      list.push({
        id: AppDatabase.number(rs, 'id'), name: AppDatabase.text(rs, 'name'),
        type: AppDatabase.text(rs, 'type'), cover: AppDatabase.text(rs, 'cover'),
        memberCount: AppDatabase.number(rs, 'member_count'),
        lastMessage: AppDatabase.text(rs, 'last_message'),
        lastTime: AppDatabase.text(rs, 'last_time')
      });
    }
    rs.close();
    return list;
  }

  static async getChatMessages(groupId: number): Promise<ChatMessage[]> {
    const rs = await AppDatabase.getStore().querySql(
      'SELECT * FROM chat_messages WHERE group_id = ? ORDER BY created_at ASC', [groupId]);
    const list: ChatMessage[] = [];
    while (rs.goToNextRow()) {
      list.push({
        id: AppDatabase.number(rs, 'id'), groupId: AppDatabase.number(rs, 'group_id'),
        userName: AppDatabase.text(rs, 'user_name'), avatar: AppDatabase.text(rs, 'avatar'),
        content: AppDatabase.text(rs, 'content'),
        createdAt: AppDatabase.number(rs, 'created_at'),
        isMine: AppDatabase.number(rs, 'is_mine') === 1
      });
    }
    rs.close();
    return list;
  }

  static async addChatMessage(groupId: number, userName: string, avatar: string,
    content: string): Promise<void> {
    const values: relationalStore.ValuesBucket = {
      group_id: groupId, user_name: userName, avatar: avatar, content: content,
      created_at: Date.now(), is_mine: 1
    };
    await AppDatabase.getStore().insert('chat_messages', values);
    const update: relationalStore.ValuesBucket = {
      last_message: content, last_time: '刚刚'
    };
    const predicates = new relationalStore.RdbPredicates('chat_groups');
    predicates.equalTo('id', groupId);
    await AppDatabase.getStore().update(update, predicates);
  }

  static async getCheckIns(): Promise<CheckInRecord[]> {
    const rs = await AppDatabase.getStore().querySql(
      'SELECT * FROM check_ins ORDER BY created_at DESC');
    const list: CheckInRecord[] = [];
    while (rs.goToNextRow()) {
      list.push({
        id: AppDatabase.number(rs, 'id'), poiName: AppDatabase.text(rs, 'poi_name'),
        photo: AppDatabase.text(rs, 'photo'), caption: AppDatabase.text(rs, 'caption'),
        address: AppDatabase.text(rs, 'address'), lat: AppDatabase.real(rs, 'lat'),
        lng: AppDatabase.real(rs, 'lng'), createdAt: AppDatabase.number(rs, 'created_at'),
        isMine: AppDatabase.number(rs, 'is_mine') === 1
      });
    }
    rs.close();
    return list;
  }

  static async addCheckIn(poiName: string, photo: string, caption: string, address: string,
    lat: number, lng: number): Promise<void> {
    const values: relationalStore.ValuesBucket = {
      poi_name: poiName, photo: photo, caption: caption, address: address,
      lat: lat, lng: lng, created_at: Date.now(), is_mine: 1
    };
    await AppDatabase.getStore().insert('check_ins', values);
  }

  static async findUser(phone: string): Promise<UserProfile | null> {
    const rs = await AppDatabase.getStore().querySql(
      'SELECT * FROM users WHERE phone = ? LIMIT 1', [phone]);
    let user: UserProfile | null = null;
    if (rs.goToNextRow()) {
      user = {
        id: AppDatabase.number(rs, 'id'), phone: AppDatabase.text(rs, 'phone'),
        nickname: AppDatabase.text(rs, 'nickname'), avatar: AppDatabase.text(rs, 'avatar')
      };
    }
    rs.close();
    return user;
  }

  static async createUser(phone: string, nickname: string, avatar: string): Promise<UserProfile> {
    const values: relationalStore.ValuesBucket = {
      phone: phone, nickname: nickname, avatar: avatar
    };
    const id = await AppDatabase.getStore().insert('users', values);
    return { id: id, phone: phone, nickname: nickname, avatar: avatar };
  }

  static async addSubmission(userId: number, name: string, category: string,
    description: string, address: string, contact: string, images: string,
    submissionType: string, eventStart: string, eventEnd: string,
    recurrence: string): Promise<void> {
    const values: relationalStore.ValuesBucket = {
      user_id: userId, name: name, category: category, description: description,
      address: address, contact: contact, images: images, status: 'pending',
      created_at: Date.now(), submission_type: submissionType,
      event_start: eventStart, event_end: eventEnd, recurrence: recurrence
    };
    await AppDatabase.getStore().insert('submissions', values);
  }

  static async getSettings(userId: number): Promise<AppSettings> {
    const rs = await AppDatabase.getStore().querySql(
      'SELECT * FROM user_settings WHERE user_id = ? LIMIT 1', [userId]);
    let settings = createDefaultSettings();
    settings.userId = userId;
    if (rs.goToNextRow()) {
      settings.fontScale = AppDatabase.real(rs, 'font_scale');
      settings.darkMode = AppDatabase.number(rs, 'dark_mode') === 1;
      settings.aiEnabled = AppDatabase.number(rs, 'ai_enabled') === 1;
      settings.ttsEnabled = AppDatabase.number(rs, 'tts_enabled') === 1;
      settings.settingsDone = AppDatabase.number(rs, 'settings_done') === 1;
      const language = AppDatabase.text(rs, 'language');
      settings.language = language.length > 0 ? language : 'zh-CN';
      settings.notifyEnabled = AppDatabase.number(rs, 'notify_enabled') !== 0;
      settings.careMode = AppDatabase.number(rs, 'care_mode') === 1;
    }
    rs.close();
    return settings;
  }

  static async saveSettings(userId: number, settings: AppSettings): Promise<void> {
    const values: relationalStore.ValuesBucket = {
      user_id: userId, font_scale: settings.fontScale,
      dark_mode: settings.darkMode ? 1 : 0,
      ai_enabled: settings.aiEnabled ? 1 : 0,
      tts_enabled: settings.ttsEnabled ? 1 : 0,
      settings_done: settings.settingsDone ? 1 : 0,
      language: settings.language,
      notify_enabled: settings.notifyEnabled ? 1 : 0,
      care_mode: settings.careMode ? 1 : 0,
      updated_at: Date.now()
    };
    const predicates = new relationalStore.RdbPredicates('user_settings');
    predicates.equalTo('user_id', userId);
    const count = await AppDatabase.getStore().update(values, predicates);
    if (count === 0) {
      await AppDatabase.getStore().insert('user_settings', values);
    }
  }

  static async logAgent(intent: string, toolName: string, riskLevel: string,
    confirmed: boolean): Promise<void> {
    const values: relationalStore.ValuesBucket = {
      intent: intent, tool_name: toolName, risk_level: riskLevel,
      confirmed: confirmed ? 1 : 0, created_at: Date.now()
    };
    await AppDatabase.getStore().insert('agent_actions', values);
  }
}
