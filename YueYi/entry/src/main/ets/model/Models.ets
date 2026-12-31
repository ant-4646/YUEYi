export interface Heritage {
  id: number;
  title: string;
  category: string;
  region: string;
  isLocal: boolean;
  cover: string;
  video: string;
  duration: string;
  materialName: string;
  purchaseUrl: string;
  intro: string;
  story: string;
  storyTitle: string;
  address: string;
  lat: number;
  lng: number;
  sort: number;
}

export interface Banner {
  id: number;
  title: string;
  subtitle: string;
  line: string;
  cover: string;
  heritageId: number;
}

export interface Workshop {
  id: number;
  name: string;
  heritageId: number;
  cover: string;
  address: string;
  intro: string;
  lat: number;
  lng: number;
  /** Workshop contact person (craftsman / teacher) */
  contactName: string;
  /** Masked phone (e.g. 136****8992): the real number is never shown; the workshop calls back after a request */
  phoneMasked: string;
  /** Public online channels: Douyin, Xiaohongshu, official account, website */
  online: string;
}

export interface Course {
  id: number;
  heritageId: number;
  title: string;
  subtitle: string;
  cover: string;
  lecturer: string;
  level: string;
  lessonCount: number;
  totalMinutes: number;
  intro: string;
}

export interface CourseLesson {
  id: number;
  courseId: number;
  title: string;
  video: string;
  startSec: number;
  endSec: number;
  duration: string;
  sort: number;
}

export interface CartItem {
  id: number;
  heritageId: number;
  name: string;
  cover: string;
  quantity: number;
  createdAt: number;
}

export interface EventTicket {
  id: number;
  userId: number;
  eventId: number;
  eventTitle: string;
  eventDate: string;
  address: string;
  amount: number;
  code: string;
  status: string;
  createdAt: number;
}

export interface CertificateStatus {
  progress: number;
  learningDone: boolean;
  assignmentStatus: string;
  ready: boolean;
}

export interface LearningRecord {
  userId: number;
  courseId: number;
  lastLessonId: number;
  completedLessons: string;
  totalSeconds: number;
  updatedAt: number;
}

export interface MapHit {
  name: string;
  address: string;
  lat: number;
  lng: number;
  type: string;
}

export interface HeritageEvent {
  id: number;
  heritageId: number;
  title: string;
  category: string;
  cover: string;
  startDate: string;
  endDate: string;
  timeType: string;
  recurrenceText: string;
  address: string;
  lat: number;
  lng: number;
  organizer: string;
  booking: string;
  description: string;
}

export interface CommentItem {
  id: number;
  heritageId: number;
  userName: string;
  avatar: string;
  content: string;
  createdAt: number;
}

export interface MapPlace {
  id: number;
  name: string;
  category: string;
  address: string;
  lat: number;
  lng: number;
  description: string;
  heritageId: number;
}

export interface ChatGroup {
  id: number;
  name: string;
  type: string;
  cover: string;
  memberCount: number;
  lastMessage: string;
  lastTime: string;
}

export interface ChatMessage {
  id: number;
  groupId: number;
  userName: string;
  avatar: string;
  content: string;
  createdAt: number;
  isMine: boolean;
}

export interface CheckInRecord {
  id: number;
  poiName: string;
  photo: string;
  caption: string;
  address: string;
  lat: number;
  lng: number;
  createdAt: number;
  isMine: boolean;
}

export interface UserProfile {
  id: number;
  phone: string;
  nickname: string;
  avatar: string;
}

export interface ProductItem {
  id: number;
  title: string;
  subtitle: string;
  cover: string;
  price: string;
}

export interface AppSettings {
  userId: number;
  fontScale: number;
  darkMode: boolean;
  aiEnabled: boolean;
  ttsEnabled: boolean;
  settingsDone: boolean;
  language: string;
  notifyEnabled: boolean;
  careMode: boolean;
}

export interface Submission {
  id: number;
  userId: number;
  name: string;
  category: string;
  description: string;
  address: string;
  contact: string;
  images: string;
  status: string;
  createdAt: number;
}

export interface AgentRecord {
  id: number;
  intent: string;
  toolName: string;
  riskLevel: string;
  confirmed: boolean;
  createdAt: number;
}

export interface HomeData {
  heritage: Heritage[];
  banners: Banner[];
  workshops: Workshop[];
  places: MapPlace[];
  groups: ChatGroup[];
  checkIns: CheckInRecord[];
}

export interface SearchResult {
  workshops: Workshop[];
  heritage: Heritage[];
  places: MapPlace[];
}

export function createEmptyHeritage(): Heritage {
  return {
    id: 0, title: '', category: '', region: '', isLocal: false,
    cover: '', video: '', duration: '', materialName: '', purchaseUrl: '',
    intro: '', story: '', storyTitle: '', address: '', lat: 0, lng: 0, sort: 0
  };
}

export function createEmptyWorkshop(): Workshop {
  return {
    id: 0, name: '', heritageId: 0, cover: '', address: '', intro: '', lat: 0, lng: 0,
    contactName: '', phoneMasked: '', online: ''
  };
}

export function createEmptyPlace(): MapPlace {
  return {
    id: 0, name: '', category: '', address: '', lat: 0, lng: 0, description: '', heritageId: 0
  };
}

export interface FriendRequest {
  id: number;
  fromUserId: number;
  fromName: string;
  toUserId: number;
  message: string;
  status: string;
  createdAt: number;
}

export interface Friend {
  id: number;
  userId: number;
  friendId: number;
  friendName: string;
  avatar: string;
  createdAt: number;
}

export interface ToolApplication {
  id: number;
  toolId: number;
  toolName: string;
  workshop: string;
  deposit: string;
  applicant: string;
  phone: string;
  startDate: string;
  days: number;
  needMail: number;
  address: string;
  note: string;
  status: string;
  createdAt: number;
}

export function createDefaultSettings(): AppSettings {
  return {
    userId: 0, fontScale: 1.0, darkMode: false, aiEnabled: true,
    ttsEnabled: true, settingsDone: false, language: 'zh-CN', notifyEnabled: true,
    careMode: false
  };
}
