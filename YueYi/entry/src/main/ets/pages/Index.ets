import { AppDatabase } from '../data/AppDatabase';
import {
  Banner, ChatGroup, CheckInRecord, Course, CourseLesson, Heritage, HeritageEvent,
  MapPlace, ProductItem, UserProfile, Workshop, createEmptyHeritage
} from '../model/Models';
import { AgentResult } from '../service/AgentService';
import { SpeechService } from '../service/SpeechService';
import { AppHeader } from '../components/AppHeader';
import { AppTabBar } from '../components/AppTabBar';
import { XiaoYue } from '../components/XiaoYue';
import { HomePage } from './HomePage';
import { HeritageDetail } from './HeritageDetail';
import { SearchResultPage } from './SearchResultPage';
import { MapPage } from './MapPage';
import { MessagesPage } from './MessagesPage';
import { ChatRoomPage } from './ChatRoomPage';
import { ProfilePage } from './ProfilePage';
import { PersonalInfoPage } from './PersonalInfoPage';
import { FriendRequestsPage } from './FriendRequestsPage';
import { FriendsPage } from './FriendsPage';
import { CreateGroupPage } from './CreateGroupPage';
import { SettingsPage } from './SettingsPage';
import { LoginPage } from './LoginPage';
import { SubmitWorkshopPage } from './SubmitWorkshopPage';
import { SubmitSuccessPage } from './SubmitSuccessPage';
import { CameraPage } from './CameraPage';
import { AgentPanel } from './AgentPanel';
import { VideoListPage } from './VideoListPage';
import { EventDetail } from './EventDetail';
import { CourseDetail } from './CourseDetail';
import { MicroExperiencePage } from './MicroExperiencePage';
import { LearningArchive } from './LearningArchive';
import { RealMapPage } from './RealMapPage';
import { TicketsPage } from './TicketsPage';
import { AmountPage } from './AmountPage';
import { CartPage } from './CartPage';
import { ToolSharePage } from './ToolSharePage';
import { WorkshopReportPage } from './WorkshopReportPage';
import { ChatSearchPage } from './ChatSearchPage';
import { ScopedSearchPage } from './ScopedSearchPage';
import { ProductDetailPage } from './ProductDetailPage';
import { TicketDetailPage } from './TicketDetailPage';
import { CertificatePage } from './CertificatePage';
import { CertificateListPage } from './CertificateListPage';
import { CreatorCenterPage } from './CreatorCenterPage';
import { BackendContentService } from '../service/BackendContentService';
import { SessionStore } from '../service/SessionStore';
import { LogisticsPage } from './LogisticsPage';
import { WorkshopOwnerPage } from './WorkshopOwnerPage';
import { Palette, cardBg, fs, inkColor, pageBg, subColor } from '../common/Theme';

interface ShortVideoItem {
  id: number;
  title: string;
  subtitle: string;
  cover: string;
  video: string;
  creator: string;
  placeName: string;
  address: string;
  lat: number;
  lng: number;
  courseId: number;
  eventId: number;
  productName: string;
  productPrice: string;
  actionType: string;
}

interface VideoCommentItem {
  name: string;
  avatar: string;
  text: string;
}

@Entry
@Component
struct Index {
  @State ready: boolean = false;
  @State activeTab: number = 0;
  @State selectedTab: number = 0;
  @State friendDot: boolean = false;
  @State pendingFriendCount: number = 0;
  @State homeTab: number = 0;
  @State followedIds: number[] = [];
  @State mallFilter: number = 0;
  @State scopedSearchScope: string = 'mall';
  @State scopedSearchCategory: string = '全部';
  @State chatSearchKeyword: string = '';
  @State homeVideoMode: boolean = false;
  @State videoIndex: number = 0;
  @State videoFeedTab: number = 0;
  @State showVideoComments: boolean = false;
  @State commentText: string = '';
  @State followedVideoIds: number[] = [];
  private videoSwiper: SwiperController = new SwiperController();
  private commentsVideo1: VideoCommentItem[] = [
    { name: '陈伯', avatar: 'images/avatars/a1.png', text: '一针一线，真的很考验耐心。' },
    { name: '林小姐', avatar: 'images/avatars/a2.png', text: '镜头里的广绣光泽太美了。' },
    { name: '阿粤', avatar: 'images/avatars/a3.png', text: '周末去永庆坊看看实物。' },
    { name: '木雕阿明', avatar: 'images/avatars/a2.png', text: '岭南手艺，值得慢慢看。' },
    { name: '老广', avatar: 'images/avatars/a1.png', text: '看见这些，想起小时候的骑楼。' },
    { name: '菲菲', avatar: 'images/avatars/a3.png', text: '已收藏，想带孩子去体验。' },
    { name: '阿华', avatar: 'images/avatars/a2.png', text: '广绣的针脚细看真有层次。' },
    { name: '小敏', avatar: 'images/avatars/a3.png', text: '这种短片比课本有意思。' },
    { name: '陈师奶', avatar: 'images/avatars/a1.png', text: '广州人表示很亲切。' },
    { name: '阿杰', avatar: 'images/avatars/a2.png', text: '想去陈家祠看灰塑。' },
    { name: '木棉', avatar: 'images/avatars/a3.png', text: '一针一线都是时间。' },
    { name: '小粤', avatar: 'images/avatars/a1.png', text: '上滑看下一条。' }
  ];
  private commentsVideo2: VideoCommentItem[] = [
    { name: '陈师傅', avatar: 'images/avatars/a1.png', text: '竹篾要选有韧性的，扎出来才有神。' },
    { name: '阿华', avatar: 'images/avatars/a2.png', text: '原来狮头不是机器压出来的。' },
    { name: '林小姐', avatar: 'images/avatars/a3.png', text: '鼓点一响，整个人都精神了。' },
    { name: '阿粤', avatar: 'images/avatars/a1.png', text: '小时候在祖庙看过醒狮。' },
    { name: '老广', avatar: 'images/avatars/a2.png', text: '手工扎的狮头，眼神都不一样。' },
    { name: '小粤', avatar: 'images/avatars/a3.png', text: '想去看一次现场采青。' },
    { name: '阿杰', avatar: 'images/avatars/a1.png', text: '扎狮头原来这么多工序。' },
    { name: '小敏', avatar: 'images/avatars/a2.png', text: '陈师傅讲得很清楚。' },
    { name: '木棉', avatar: 'images/avatars/a3.png', text: '鼓点一响就想跟着走。' },
    { name: '阿华', avatar: 'images/avatars/a1.png', text: '小时候最怕狮头凑近。' },
    { name: '菲菲', avatar: 'images/avatars/a2.png', text: '想学扎一个小狮头。' },
    { name: '陈师奶', avatar: 'images/avatars/a3.png', text: '佛山醒狮，威水。' }
  ];
  private commentsVideo3: VideoCommentItem[] = [
    { name: '周师傅', avatar: 'images/avatars/a1.png', text: '晒莨要看天，雨天只能等。' },
    { name: '菲菲', avatar: 'images/avatars/a2.png', text: '一匹布要晒一年，太不容易。' },
    { name: '陈伯', avatar: 'images/avatars/a3.png', text: '河泥和薯莨的味道，很岭南。' },
    { name: '阿粤', avatar: 'images/avatars/a1.png', text: '穿过香云纱，走路会沙沙响。' },
    { name: '林小姐', avatar: 'images/avatars/a2.png', text: '想买一条香云纱围巾。' },
    { name: '木雕阿明', avatar: 'images/avatars/a3.png', text: '这种工艺纪录片应该多拍。' },
    { name: '阿华', avatar: 'images/avatars/a1.png', text: '原来河泥这么关键。' },
    { name: '小敏', avatar: 'images/avatars/a2.png', text: '晒莨场看起来好壮观。' },
    { name: '陈师奶', avatar: 'images/avatars/a3.png', text: '香云纱越穿越软。' },
    { name: '阿杰', avatar: 'images/avatars/a1.png', text: '想去顺德看一次。' },
    { name: '木棉', avatar: 'images/avatars/a2.png', text: '一匹布要晒一年，等得起。' },
    { name: '小粤', avatar: 'images/avatars/a3.png', text: '晴天才能晒，靠天吃饭。' }
  ];
  private commentsVideo4: VideoCommentItem[] = [
    { name: '糖画师傅', avatar: 'images/avatars/a1.png', text: '线要稳，手不能抖。' },
    { name: '小粤', avatar: 'images/avatars/a2.png', text: '3 分钟画一条，试试就知道难。' },
    { name: '阿华', avatar: 'images/avatars/a3.png', text: '小时候校门口有糖画摊。' },
    { name: '菲菲', avatar: 'images/avatars/a1.png', text: '画得这么好看，舍不得吃。' },
    { name: '老广', avatar: 'images/avatars/a2.png', text: '糖画也是非遗，应该让孩子看看。' },
    { name: '林小姐', avatar: 'images/avatars/a3.png', text: '求一个糖画入门教程。' },
    { name: '阿华', avatar: 'images/avatars/a1.png', text: '线条一断就前功尽弃。' },
    { name: '小敏', avatar: 'images/avatars/a2.png', text: '看起来很解压。' },
    { name: '陈师奶', avatar: 'images/avatars/a3.png', text: '以前庙会很多糖画摊。' },
    { name: '阿杰', avatar: 'images/avatars/a1.png', text: '想画一条自己的龙。' },
    { name: '木棉', avatar: 'images/avatars/a2.png', text: '手稳真的很重要。' },
    { name: '菲菲', avatar: 'images/avatars/a3.png', text: '周末就去试试。' }
  ];
  @State userVideos: ShortVideoItem[] = [];
  private shortVideos: ShortVideoItem[] = [
    {
      id: 1, title: '看见岭南',
      subtitle: '一针一线，一凿一塑，都是日子留下来的光。',
      cover: 'images/banners/b2.png', video: 'video/heritage.mp4',
      creator: '粤遗', placeName: '永庆坊', address: '广州市荔湾区恩宁路99号',
      lat: 23.116, lng: 113.238, courseId: 1, eventId: 1,
      productName: '广彩瓷盘 · 成品', productPrice: '¥168', actionType: 'place'
    },
    {
      id: 2, title: '醒狮头为什么一定要手工扎？',
      subtitle: '机器压得出形状，压不出神态。',
      cover: 'images/covers/awakeninglion.png', video: '',
      creator: '佛山狮头扎作 · 陈师傅', placeName: '佛山祖庙',
      address: '佛山市禅城区祖庙路21号', lat: 23.025, lng: 113.110,
      courseId: 3, eventId: 3, productName: '佛山狮头摆件 · 成品', productPrice: '¥198',
      actionType: 'ticket'
    },
    {
      id: 3, title: '香云纱：一匹布要晒一年',
      subtitle: '薯莨、河泥和太阳，缺一不可。',
      cover: 'images/covers/xiangyunsha.png', video: '',
      creator: '香云纱工坊', placeName: '伦教晒莨场',
      address: '佛山市顺德区伦教街道', lat: 22.877, lng: 113.211,
      courseId: 4, eventId: 5, productName: '香云纱围巾 · 成品', productPrice: '¥238',
      actionType: 'course'
    },
    {
      id: 4, title: '画一条自己的糖画线',
      subtitle: '不求像，先把线画稳。',
      cover: 'images/covers/huusu.png', video: '',
      creator: '粤遗挑战', placeName: '陈家祠',
      address: '广州市荔湾区中山七路恩龙里34号', lat: 23.129, lng: 113.246,
      courseId: 2, eventId: 2, productName: '广绣团扇 · 成品', productPrice: '¥128',
      actionType: 'shop'
    }
  ];
  private tabSwiper: SwiperController = new SwiperController();
  @State routeOverlay: string = '';
  @State pendingOverlay: string = '';
  @State agentBack: string = '';
  @State heritage: Heritage[] = [];
  @State banners: Banner[] = [];
  @State workshops: Workshop[] = [];
  @State events: HeritageEvent[] = [];
  @State courses: Course[] = [];
  @State courseLessons: CourseLesson[] = [];
  @State places: MapPlace[] = [];
  @State groups: ChatGroup[] = [];
  @State checkIns: CheckInRecord[] = [];
  @State selectedHeritage: Heritage = createEmptyHeritage();
  @State selectedProduct: ProductItem = {
    id: 0, title: '', subtitle: '', cover: 'images/covers/guangcai.png', price: ''
  };
  @State profileOrigin: boolean = false;
  @State overlayTab: number = 0;
  @State overlayVideo: boolean = false;
  @State certificateTitle: string = '非遗学习纪念证书';
  @State certificateCourse: string = '';
  @State certificateDate: string = '';
  @State selectedEvent: HeritageEvent = {
    id: 0, heritageId: 0, title: '', category: '', cover: '',
    startDate: '', endDate: '', timeType: '', recurrenceText: '',
    address: '', lat: 0, lng: 0, organizer: '', booking: '', description: ''
  };
  @State selectedCourse: Course = {
    id: 0, heritageId: 0, title: '', subtitle: '', cover: '', lecturer: '',
    level: '', lessonCount: 0, totalMinutes: 0, intro: ''
  };
  @State selectedGroup: ChatGroup = {
    id: 0, name: '', type: '', cover: '', memberCount: 0, lastMessage: '', lastTime: ''
  };
  @State searchKeyword: string = '';
  @State mapFocusEventId: number = 0;
  @State mapFocusName: string = '';
  @State mapFocusAddress: string = '';
  @State mapFocusLat: number = 0;
  @State mapFocusLng: number = 0;
  @StorageLink('isLoggedIn') isLoggedIn: boolean = false;
  @StorageLink('nickname') nickname: string = '未登录';
  @StorageLink('avatar') avatar: string = 'images/avatars/guest.png';
  @StorageLink('userId') userId: number = 0;
  @StorageLink('language') language: string = 'zh-CN';
  @StorageLink('hideTabBar') hideTabBar: boolean = false;
  @StorageLink('darkMode') darkMode: boolean = false;
  @StorageLink('fontScale') fontScale: number = 1;
  @StorageLink('aiEnabled') aiEnabled: boolean = true;
  @StorageLink('ttsEnabled') ttsEnabled: boolean = true;
  @StorageLink('notifyEnabled') notifyEnabled: boolean = true;
  @StorageLink('careMode') careMode: boolean = false;
  @StorageLink('settingsDone') settingsDone: boolean = false;

  aboutToAppear(): void {
    AppStorage.setOrCreate('isLoggedIn', false);
    AppStorage.setOrCreate('nickname', '未登录');
    AppStorage.setOrCreate('avatar', 'images/avatars/guest.png');
    AppStorage.setOrCreate('userId', 0);
    AppStorage.setOrCreate('language', 'zh-CN');
    AppStorage.setOrCreate('hideTabBar', false);
    AppStorage.setOrCreate('darkMode', false);
    AppStorage.setOrCreate('fontScale', 1.0);
    AppStorage.setOrCreate('aiEnabled', true);
    AppStorage.setOrCreate('ttsEnabled', true);
    AppStorage.setOrCreate('notifyEnabled', true);
    AppStorage.setOrCreate('careMode', false);
    const emptySearchHistory: string[] = [];
    AppStorage.setOrCreate('searchHistory', emptySearchHistory);
    AppStorage.setOrCreate('settingsDone', false);
    this.restoreThenLoad();
  }

  /** Restore the persisted session before fetching data so a restart does not log the user out. */
  private async restoreThenLoad(): Promise<void> {
    const session = await SessionStore.load();
    if (session.loggedIn) {
      AppStorage.setOrCreate('isLoggedIn', true);
      AppStorage.setOrCreate('nickname', session.nickname);
      AppStorage.setOrCreate('avatar', session.avatar);
      AppStorage.setOrCreate('userId', session.userId);
      AppStorage.setOrCreate('phone', session.phone);
      AppStorage.setOrCreate('backendToken', session.token);
      try {
        const settings = await AppDatabase.getSettings(session.userId);
        this.fontScale = settings.fontScale;
        this.darkMode = settings.darkMode;
        this.aiEnabled = settings.aiEnabled;
        this.ttsEnabled = settings.ttsEnabled;
        this.notifyEnabled = settings.notifyEnabled;
        this.careMode = settings.careMode;
        this.language = settings.language;
        this.settingsDone = settings.settingsDone;
      } catch (err) {
        // Fall back to defaults when user settings cannot be read
      }
    }
    await this.loadAll();
  }

  private async loadAll(): Promise<void> {
    try {
      if (!AppDatabase.isReady()) {
        await new Promise<void>((resolve: () => void) => setTimeout(resolve, 500));
      }
      this.heritage = await AppDatabase.getHeritage();
      this.banners = await AppDatabase.getBanners();
      this.workshops = await AppDatabase.getWorkshops();
      this.events = await AppDatabase.getEvents();
      this.courses = await AppDatabase.getCourses();
      this.places = await AppDatabase.getMapPlaces();
      this.groups = await AppDatabase.getChatGroups();
      this.checkIns = await AppDatabase.getCheckIns();
      if (!this.isLoggedIn) {
        const guest = await AppDatabase.getSettings(0);
        this.language = guest.language;
        this.darkMode = guest.darkMode;
        this.fontScale = guest.fontScale;
        this.aiEnabled = guest.aiEnabled;
        this.ttsEnabled = guest.ttsEnabled;
        this.notifyEnabled = guest.notifyEnabled;
        this.careMode = guest.careMode;
      }
      this.ready = true;
      this.syncContentFromBackend();
      this.syncMapPlaces();
    } catch (err) {
      console.error('load data failed');
      this.ready = true;
    }
  }

  private async syncContentFromBackend(): Promise<void> {
    try {
      const heritage = await BackendContentService.fetchHeritage();
      const events = await BackendContentService.fetchEvents();
      const courses = await BackendContentService.fetchCourses();
      await AppDatabase.applyBackendHeritage(heritage);
      await AppDatabase.applyBackendEvents(events);
      await AppDatabase.applyBackendCourses(courses);
      this.heritage = await AppDatabase.getHeritage();
      this.events = await AppDatabase.getEvents();
      this.courses = await AppDatabase.getCourses();
    } catch (err) {
      // Keep local content when the backend is offline.
      console.info('backend content sync skipped');
    }
  }

  private async syncMapPlaces(): Promise<void> {
    try {
      const remotePlaces = await BackendContentService.fetchPlaces();
      const localPlaces = await AppDatabase.getMapPlaces();
      this.places = localPlaces.filter((place: MapPlace) =>
        !remotePlaces.some((remote: MapPlace) => remote.id === place.id)).concat(remotePlaces);
    } catch (err) {
      console.info('backend map sync skipped');
    }
  }

  private pageOfTab(tab: number): number {
    return tab === 0 ? 0 : tab === 1 ? 1 : tab === 3 ? 2 : 3;
  }

  private tabOfPage(page: number): number {
    return page === 0 ? 0 : page === 1 ? 1 : page === 2 ? 3 : 4;
  }

  private forceTabPage(tab: number): void {
    const page = this.pageOfTab(tab);
    if (tab !== 4) {
      this.profileOrigin = false;
    }
    this.activeTab = tab;
    this.selectedTab = tab;
    this.tabSwiper.changeIndex(page, false);
    setTimeout(() => {
      this.tabSwiper.changeIndex(page, false);
      this.activeTab = tab;
      this.selectedTab = tab;
    }, 80);
  }

  private switchTab(tab: number): void {
    if (tab === 1) {
      this.syncMapPlaces();
    }
    if (tab !== 0 || this.homeVideoMode) {
      this.homeVideoMode = false;
    }
    this.mapFocusName = tab === 1 ? this.mapFocusName : '';
    this.mapFocusAddress = tab === 1 ? this.mapFocusAddress : '';
    this.forceTabPage(tab);
  }

  private openLogin(): void {
    this.pendingOverlay = this.routeOverlay;
    this.openOverlay('login');
  }

  private openOverlay(route: string, tab: number = -1): void {
    this.overlayVideo = this.homeVideoMode && this.activeTab === 0;
    this.overlayTab = tab >= 0 ? tab : this.activeTab;
    this.routeOverlay = route;
  }

  private openProfileRoute(route: string): void {
    this.profileOrigin = true;
    this.overlayVideo = false;
    this.overlayTab = 4;
    this.forceTabPage(4);
    this.routeOverlay = route;
  }

  private closeOverlayBack(): void {
    const fromProfile = this.profileOrigin;
    const returnTab = fromProfile ? 4 : this.overlayTab;
    const returnVideo = this.overlayVideo;
    this.routeOverlay = '';
    this.pendingOverlay = '';
    this.profileOrigin = false;
    this.overlayVideo = false;
    if (returnVideo) {
      this.homeVideoMode = true;
      this.forceTabPage(0);
    } else {
      this.forceTabPage(returnTab);
    }
  }

  private closeOverlayToTab(): void {
    this.closeOverlayBack();
  }

  private async onLoginSuccess(user: UserProfile): Promise<void> {
    this.isLoggedIn = true;
    this.nickname = user.nickname;
    this.avatar = user.avatar;
    this.userId = user.id;
    try {
      const settings = await AppDatabase.getSettings(user.id);
      this.fontScale = settings.fontScale;
      this.darkMode = settings.darkMode;
      this.aiEnabled = settings.aiEnabled;
      this.ttsEnabled = settings.ttsEnabled;
      this.notifyEnabled = settings.notifyEnabled;
      this.careMode = settings.careMode;
      this.settingsDone = settings.settingsDone;
      this.language = settings.language;
    } catch (err) {
      this.settingsDone = false;
    }
    if (!this.settingsDone) {
      this.openOverlay('onboarding');
    } else {
      this.routeOverlay = this.pendingOverlay;
      this.pendingOverlay = '';
    }
    // Keep the visible Swiper page in sync with the highlighted tab after login;
    // otherwise the bar highlights the Profile tab while the page underneath is the home feed.
    this.selectedTab = this.selectedTab;
    this.tabSwiper.changeIndex(this.pageOfTab(this.selectedTab), false);
    setTimeout(() => {
      this.tabSwiper.changeIndex(this.pageOfTab(this.selectedTab), false);
    }, 80);
    this.refreshFriendDot();
  }

  private logout(): void {
    AppStorage.setOrCreate('backendToken', '');
    AppStorage.setOrCreate('phone', '');
    SessionStore.clear().catch(() => {});
    this.isLoggedIn = false;
    this.nickname = '未登录';
    this.avatar = 'images/avatars/guest.png';
    this.userId = 0;
    this.settingsDone = false;
    this.getUIContext().getPromptAction().showToast({ message: '已退出登录', duration: 1800 });
  }

  private async saveCurrentSettings(): Promise<void> {
    await AppDatabase.saveSettings(this.userId, {
      userId: this.userId, fontScale: this.fontScale, darkMode: this.darkMode,
      aiEnabled: this.aiEnabled, ttsEnabled: this.ttsEnabled, settingsDone: this.settingsDone,
      language: this.language, notifyEnabled: this.notifyEnabled,
      careMode: this.careMode
    });
  }

  private openHeritage(item: Heritage): void {
    this.selectedHeritage = item;
    this.openOverlay('detail');
  }

  private async openCourse(item: Course): Promise<void> {
    this.selectedCourse = item;
    try {
      this.courseLessons = await AppDatabase.getCourseLessons(item.id);
    } catch (err) {
      this.courseLessons = [];
    }
    this.openOverlay('course');
  }

  /** Shadow-puppet micro experience, entered from the 15-minute play card or a course detail page */
  private openMicroExperience(): void {
    this.openOverlay('micro');
  }

  private currentVideo(): ShortVideoItem {
    const list = this.videoList();
    return list.length > 0 ? list[this.videoIndex] : this.shortVideos[0];
  }

  private shortLabel(text: string): string {
    return text.length > 12 ? text.substring(0, 12) + '...' : text;
  }

  private videoCourseLabel(): string {
    const item = this.currentVideo();
    for (let i = 0; i < this.courses.length; i++) {
      if (this.courses[i].id === item.courseId) {
        return this.shortLabel(this.courses[i].title + '的课程');
      }
    }
    return this.shortLabel('非遗课程');
  }

  private videoEventLabel(): string {
    const item = this.currentVideo();
    for (let i = 0; i < this.events.length; i++) {
      if (this.events[i].id === item.eventId) {
        return this.shortLabel('活动 · ' + this.events[i].title);
      }
    }
    return this.shortLabel('购票');
  }

  private openVideoMap(): void {
    const item = this.currentVideo();
    this.homeVideoMode = false;
    const event = this.events.find((entry: HeritageEvent) => entry.id === item.eventId);
    const isNearby = event !== undefined && Math.abs(event.lat - item.lat) < 0.003 &&
      Math.abs(event.lng - item.lng) < 0.003;
    this.openMap(item.placeName, item.address, item.lat, item.lng, isNearby ? item.eventId : 0);
  }

  private openVideoCourse(): void {
    const item = this.currentVideo();
    for (let i = 0; i < this.courses.length; i++) {
      if (this.courses[i].id === item.courseId) {
        this.openCourse(this.courses[i]);
        return;
      }
    }
    this.getUIContext().getPromptAction().showToast({ message: '课程暂未开放', duration: 1600 });
  }

  private openVideoTicket(): void {
    const item = this.currentVideo();
    for (let i = 0; i < this.events.length; i++) {
      if (this.events[i].id === item.eventId) {
        this.selectedEvent = this.events[i];
        this.openOverlay('ticketdetail');
        return;
      }
    }
    this.getUIContext().getPromptAction().showToast({ message: '活动暂未开放购票', duration: 1600 });
  }

  private openVideoShop(): void {
    const item = this.currentVideo();
    this.selectedProduct = {
      id: 100 + item.id,
      title: item.productName,
      subtitle: '视频同款 · 工坊直发',
      cover: item.cover,
      price: item.productPrice
    };
    this.openOverlay('product');
  }

  private openVideoSearch(): void {
    this.searchKeyword = '';
    this.mapFocusName = '';
    this.mapFocusAddress = '';
    this.openOverlay('search');
  }

  private openSearch(keyword: string): void {
    this.searchKeyword = keyword;
    this.mapFocusName = '';
    this.mapFocusAddress = '';
    if (this.activeTab === 1 && keyword.trim().length > 0) {
      this.searchMapDirect(keyword);
      return;
    }
    this.openOverlay('search');
  }

  private async searchMapDirect(keyword: string): Promise<void> {
    try {
      const hit = await AppDatabase.findMapLocation(keyword);
      if (hit !== null) {
        this.openMap(hit.name, hit.address, hit.lat, hit.lng);
        return;
      }
    } catch (err) {
      // Fall back to the full result page.
    }
    this.openOverlay('search');
  }

  private openMap(name: string, address: string, lat: number, lng: number, eventId: number = 0): void {
    this.mapFocusEventId = eventId;
    this.mapFocusName = name;
    this.mapFocusAddress = address;
    this.mapFocusLat = lat;
    this.mapFocusLng = lng;
    this.switchTab(1);
    this.routeOverlay = '';
  }

  private openWorkshopMap(item: Workshop): void {
    this.openMap(item.name, item.address, item.lat, item.lng);
  }

  private openChatSearch(keyword: string): void {
    this.chatSearchKeyword = keyword;
    if (!this.isLoggedIn) {
      this.openLogin();
      this.pendingOverlay = 'chatsearch';
      return;
    }
    this.openOverlay('chatsearch');
  }

  private openAgent(): void {
    if (this.aiEnabled) {
      this.agentBack = this.routeOverlay;
      this.openOverlay('agent');
    } else {
      this.getUIContext().getPromptAction().showToast({ message: '小粤已在设置中关闭', duration: 1800 });
    }
  }

  private closeAgent(): void {
    this.routeOverlay = this.agentBack;
    this.agentBack = '';
  }

  private findHeritageByKeyword(keyword: string): Heritage | null {
    for (let i = 0; i < this.heritage.length; i++) {
      if (this.heritage[i].title.indexOf(keyword) >= 0) {
        return this.heritage[i];
      }
    }
    return null;
  }

  private async handleAgent(result: AgentResult): Promise<void> {
    await AppDatabase.logAgent(result.reply, result.action, result.risk, true);
    if (result.action === 'openHeritage') {
      const item = this.findHeritageByKeyword(result.payload);
      if (item !== null) {
        this.openHeritage(item);
      }
    } else if (result.action === 'openMap') {
      this.switchTab(1);
      this.routeOverlay = '';
    } else if (result.action === 'openMessages') {
      this.switchTab(3);
      this.routeOverlay = '';
    } else if (result.action === 'openHome') {
      this.switchTab(0);
      this.routeOverlay = '';
    } else if (result.action === 'openSettings') {
      this.openOverlay('settings');
    } else if (result.action === 'openTickets') {
      if (this.isLoggedIn) {
        this.openOverlay('tickets');
      } else {
        this.openLogin();
        this.pendingOverlay = 'tickets';
      }
    } else if (result.action === 'openVideos') {
      this.openOverlay('videos');
    } else if (result.action === 'openSubmit') {
      // XiaoYue's add-workshop action opens the public workshop report form, the same one the map uses
      this.openOverlay('workshopreport');
    } else if (result.action === 'openCamera') {
      this.openOverlay('camera');
    } else if (result.action === 'openLogin') {
      this.openLogin();
    } else if (result.action === 'openCart') {
      if (this.isLoggedIn) {
        this.openOverlay('cart');
      } else {
        this.openLogin();
        this.pendingOverlay = 'cart';
      }
    } else if (result.action === 'openMall') {
      this.routeOverlay = '';
      this.homeTab = 2;
      this.switchTab(0);
    } else if (result.action === 'openCertificates') {
      if (this.isLoggedIn) {
        this.openOverlay('certificatelist');
      } else {
        this.openLogin();
        this.pendingOverlay = 'certificatelist';
      }
    } else if (result.action === 'openCreator') {
      this.openOverlay('creator');
    } else if (result.action === 'openArchive') {
      this.openOverlay('archive');
    } else if (result.action === 'openLogistics') {
      this.openOverlay('logistics');
    } else if (result.action === 'openAmount') {
      this.openOverlay('amount');
    } else if (result.action === 'openProfile') {
      this.routeOverlay = '';
      this.switchTab(4);
    } else if (result.action === 'openSearch') {
      this.openOverlay('search');
    } else if (result.action === 'readPage') {
      if (this.routeOverlay === 'detail') {
        await SpeechService.speak(this.selectedHeritage.intro);
      } else {
        await SpeechService.speak('粤遗，广东非遗数字地图。您可以看非遗、找工坊、拍照打卡。');
      }
    } else if (result.action === 'toggleDark') {
      this.darkMode = !this.darkMode;
      await this.saveCurrentSettings();
    } else if (result.action === 'fontUp') {
      this.fontScale = this.fontScale >= 1.375 ? 1.0 : Math.min(1.375, this.fontScale + 0.125);
      await this.saveCurrentSettings();
    } else if (result.action === 'disableAi') {
      this.aiEnabled = false;
      await this.saveCurrentSettings();
      this.routeOverlay = '';
    }
  }

  private async refreshFriendDot(): Promise<void> {
    if (!this.isLoggedIn || this.userId <= 0) {
      this.friendDot = false;
      return;
    }
    try {
      const list = await AppDatabase.getIncomingRequests(this.userId);
      this.friendDot = list.length > 0;
      this.pendingFriendCount = list.length;
    } catch (err) {
      this.friendDot = false;
    }
  }

  private async sendFriendRequestTo(name: string): Promise<void> {
    try {
      await AppDatabase.sendFriendRequest(this.userId,
        this.nickname.length > 0 ? this.nickname : '粤遗用户', name,
        '你好，我想加你为好友');
      this.getUIContext().getPromptAction().showToast({
        message: '好友申请已发送给 ' + name, duration: 2200
      });
    } catch (err) {
      const code = (err as Error).message;
      let text = '发送失败，请重试';
      if (code === 'self') {
        text = '不能添加自己为好友';
      } else if (code === 'pending') {
        text = '已经发送过申请，等待对方通过';
      } else if (code === 'friend') {
        text = '你们已经是好友了';
      }
      this.getUIContext().getPromptAction().showToast({ message: text, duration: 2200 });
    }
  }

  private async createGroup(name: string, type: string, reason: string): Promise<void> {
    try {
      await AppDatabase.addChatGroup(name, type, reason);
      this.groups = await AppDatabase.getChatGroups();
      this.getUIContext().getPromptAction().showToast({
        message: '群聊已创建：' + name, duration: 2000
      });
    } catch (err) {
      this.getUIContext().getPromptAction().showToast({
        message: '创建失败，请重试', duration: 2000
      });
    }
  }

  private async publishDone(name: string, caption: string, media: string,
    mediaType: string): Promise<void> {
    const isVideo = mediaType === 'video';
    const post: ShortVideoItem = {
      id: 1000 + this.userVideos.length,
      title: caption.length > 0 ? caption : ('今天在' + name + '打卡'),
      subtitle: isVideo ? '我的打卡视频' : '我的打卡',
      cover: !isVideo && media.length > 0 && media.indexOf('file://') < 0
        ? media : 'images/covers/guangcai.png',
      video: isVideo ? media : 'video/heritage.mp4',
      creator: (this.nickname.length > 0 && this.nickname !== '未登录') ? this.nickname : '我',
      placeName: name, address: name, lat: 0, lng: 0,
      courseId: 0, eventId: 0, productName: '', productPrice: '', actionType: ''
    };
    this.userVideos = [post, ...this.userVideos];
    this.routeOverlay = '';
    this.switchTab(1);
    this.checkIns = await AppDatabase.getCheckIns();
    this.getUIContext().getPromptAction().showToast({
      message: isVideo ? '视频已发布，已加入推荐流' : '打卡已发布，并生成一条短视频', duration: 2400
    });
  }

  private submitDone(): void {
    this.openOverlay('success');
  }

  private videoList(): ShortVideoItem[] {
    if (this.videoFeedTab === 0) {
      return [...this.userVideos, ...this.shortVideos];
    }
    return this.shortVideos.filter((item: ShortVideoItem) =>
      this.followedVideoIds.indexOf(item.id) >= 0);
  }

  private isVideoFollowed(id: number): boolean {
    return this.followedVideoIds.indexOf(id) >= 0;
  }

  private toggleVideoFollow(item: ShortVideoItem): void {
    if (this.isVideoFollowed(item.id)) {
      this.followedVideoIds = this.followedVideoIds.filter((id: number) => id !== item.id);
      this.getUIContext().getPromptAction().showToast({ message: '已取消关注', duration: 1600 });
    } else {
      this.followedVideoIds = [...this.followedVideoIds, item.id];
      this.getUIContext().getPromptAction().showToast({
        message: '已关注 ' + item.creator, duration: 1800
      });
    }
  }

  private switchVideoFeed(tab: number): void {
    this.homeVideoMode = true;
    this.forceTabPage(0);
    if (tab === this.videoFeedTab) {
      return;
    }
    this.showVideoComments = false;
    this.videoFeedTab = tab;
    this.videoIndex = 0;
    this.videoSwiper.changeIndex(0, false);
  }

  private currentVideoComments(): VideoCommentItem[] {
    const list = this.videoList();
    if (list.length === 0) {
      return [];
    }
    const current = list[this.videoIndex];
    if (current === undefined) {
      return this.commentsVideo1;
    }
    if (current.id === 2) {
      return this.commentsVideo2;
    }
    if (current.id === 3) {
      return this.commentsVideo3;
    }
    if (current.id === 4) {
      return this.commentsVideo4;
    }
    return this.commentsVideo1;
  }

  @Builder
  videoComments() {
    Column({ space: 0 }) {
      Row() {
        Text('评论 ' + this.currentVideoComments().length.toString())
          .fontSize(fs(14, this.fontScale))
          .fontWeight(FontWeight.Bold)
          .fontColor(inkColor(this.darkMode))
        Blank()
        Text('收起')
          .fontSize(fs(11, this.fontScale))
          .fontColor(subColor(this.darkMode))
          .onClick(() => { this.showVideoComments = false; })
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 10, bottom: 6 })

      Row({ space: 16 }) {
        Text('全部评论')
          .fontSize(fs(11, this.fontScale))
          .fontWeight(FontWeight.Medium)
          .fontColor(inkColor(this.darkMode))
          .border({ width: { bottom: 2 }, color: Palette.cinnabar })
          .padding({ bottom: 4 })
        Text('最新')
          .fontSize(fs(11, this.fontScale))
          .fontColor(subColor(this.darkMode))
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 2, bottom: 4 })

      Divider()
        .width('90%')
        .strokeWidth(1)
        .color('#D8CCBB')
        .margin({ top: 2, bottom: 2 })

      List({ space: 0 }) {
        ForEach(this.currentVideoComments(), (comment: VideoCommentItem) => {
          ListItem() {
            Row({ space: 8 }) {
              Image($rawfile(comment.avatar)).width(28).height(28).borderRadius(14)
              Column({ space: 3 }) {
                Text(comment.name)
                  .fontSize(fs(10, this.fontScale))
                  .fontColor(subColor(this.darkMode))
                Text(comment.text)
                  .fontSize(fs(12, this.fontScale))
                  .fontColor(inkColor(this.darkMode))
                  .maxLines(2)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
            }
            .width('100%')
            .padding({ top: 9, bottom: 9 })
            .border({ width: { bottom: 1 }, color: this.darkMode ? '#33423A' : '#E8DED0' })
          }
        }, (comment: VideoCommentItem) => comment.name + comment.text)
      }
      .layoutWeight(1)
      .width('100%')
      .padding({ left: 20, right: 20 })
      .alignListItem(ListItemAlign.Start)
      .scrollBar(BarState.On)
      .edgeEffect(EdgeEffect.Spring)

    }
    .width('100%')
    .height('50%')
    .position({ x: 0, y: '50%' })
    .backgroundColor(cardBg(this.darkMode))
    .borderRadius({ topLeft: 18, topRight: 18 })
  }

  private sendVideoComment(): void {
    if (this.commentText.trim().length === 0) {
      return;
    }
    this.commentText = '';
    this.getUIContext().getPromptAction().showToast({
      message: '评论已发送', duration: 1600
    });
  }

  @Builder
  videoSlide(item: ShortVideoItem) {
    Stack({ alignContent: Alignment.Bottom }) {
      if (item.video.length > 0) {
        Video({
          src: item.video.indexOf('video/') === 0 ? $rawfile(item.video) : item.video,
          previewUri: item.cover.indexOf('images/') === 0 || item.cover.indexOf('video/') === 0
            ? $rawfile(item.cover) : item.cover
        })
          .width('100%').height('100%')
          .objectFit(ImageFit.Cover)
          .autoPlay(true)
          .controls(false)
          .loop(true)
          .muted(true)
          .hitTestBehavior(HitTestMode.None)
      } else {
        Image($rawfile(item.cover))
          .width('100%').height('100%')
          .objectFit(ImageFit.Cover)
          .hitTestBehavior(HitTestMode.None)
      }

      Column()
        .width('100%').height('100%')
        .linearGradient({
          angle: 180,
          colors: [['#33000000', 0], ['#00000000', 0.38], ['#E6000000', 1]]
        })

      Column({ space: 8 }) {
        Row({ space: 8 }) {
          Image($rawfile('images/avatars/a1.png'))
            .width(34).height(34)
            .borderRadius(17)
            .border({ width: 1, color: '#99FFFDF8' })
          Text(item.creator)
            .fontSize(fs(13, this.fontScale))
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFDF8')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        .width('100%')
        Text(item.title)
          .fontSize(fs(28, this.fontScale))
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFDF8')
          .width('100%')
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(item.subtitle)
          .fontSize(fs(13, this.fontScale))
          .fontColor('#E8FFFDF8')
          .width('100%')
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .alignItems(HorizontalAlign.Start)
      .width('100%')
      .padding({ left: 24, right: 24, bottom: this.showVideoComments ? 18 : 118 })
      .zIndex(100)
      .hitTestBehavior(HitTestMode.Block)
    }
    .width('100%').height('100%')
    .backgroundColor('#000000')
  }

  @Builder
  homeVideoPage() {
    Stack({ alignContent: Alignment.Top }) {
      if (this.videoList().length === 0) {
        Column({ space: 10 }) {
          Text('无关注')
            .fontSize(fs(20, this.fontScale))
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFDF8')
          Text('在“推荐”里点视频右上角的“关注”。')
            .fontSize(fs(12, this.fontScale))
            .fontColor('#CCFFFDF8')
          Text('去看推荐')
            .fontSize(fs(13, this.fontScale))
            .fontColor('#FFFDF8')
            .padding({ left: 18, right: 18, top: 9, bottom: 9 })
            .border({ width: 1, color: '#99FFFDF8' })
            .borderRadius(20)
            .onClick(() => this.switchVideoFeed(0))
        }
        .width('100%').height('100%')
        .justifyContent(FlexAlign.Center)
      } else {
        Swiper(this.videoSwiper) {
          ForEach(this.videoList(), (item: ShortVideoItem) => {
            this.videoSlide(item)
          }, (item: ShortVideoItem) => item.id.toString())
        }
        .vertical(true)
        .indicator(false)
        .loop(false)
        .duration(300)
        .curve(Curve.EaseOut)
        .onChange((index: number) => { this.videoIndex = index; })
        .width('100%').height(this.showVideoComments ? '50%' : '100%')
      }

      if (this.showVideoComments) {
        this.videoComments()
      }

      Row({ space: 16 }) {
        Text('商城')
          .fontSize(fs(14, this.fontScale))
          .fontWeight(FontWeight.Normal)
          .fontColor('#99FFFDF8')
          .onClick(() => {
            this.homeVideoMode = false;
            this.homeTab = 2;
            this.forceTabPage(0);
          })
        Text('我的关注')
          .fontSize(fs(14, this.fontScale))
          .fontWeight(this.videoFeedTab === 1 ? FontWeight.Bold : FontWeight.Normal)
          .fontColor(this.videoFeedTab === 1 ? '#FFFDF8' : '#99FFFDF8')
          .onClick(() => this.switchVideoFeed(1))
        Text('推荐')
          .fontSize(fs(14, this.fontScale))
          .fontWeight(this.videoFeedTab === 0 ? FontWeight.Bold : FontWeight.Normal)
          .fontColor(this.videoFeedTab === 0 ? '#FFFDF8' : '#99FFFDF8')
          .onClick(() => this.switchVideoFeed(0))
        Blank()
        Stack({ alignContent: Alignment.Center }) {
          Image($rawfile('images/icons/search.png'))
            .width(18).height(18)
            .fillColor('#FFFDF8')
            .onClick(() => this.openVideoSearch())
        }
        .width(38).height(38)
        .backgroundColor('#4D000000')
        .borderRadius(19)
        .hitTestBehavior(HitTestMode.Block)
        .zIndex(20)
        .onClick(() => this.openVideoSearch())
      }
      .width('100%')
      .padding({ left: 18, right: 18, top: 14 })
      .position({ x: 0, y: 0 })

      if (!this.showVideoComments && this.videoList().length > 0) {
        Row({ space: 8 }) {
          Stack({ alignContent: Alignment.Center }) {
            Image($rawfile(this.isVideoFollowed(this.currentVideo().id)
              ? 'images/icons/check.svg' : 'images/icons/follow.svg'))
              .width(14).height(14)
          }
          .width(28).height(28)
          .backgroundColor(Color.Transparent)
          .borderRadius(14)
          .onClick(() => this.toggleVideoFollow(this.currentVideo()))

          Stack({ alignContent: Alignment.Center }) {
            Image($rawfile('images/icons/send.svg')).width(14).height(14)
          }
          .width(28).height(28)
          .backgroundColor(Color.Transparent)
          .borderRadius(14)
          .onClick(() => {
            this.getUIContext().getPromptAction().showToast({
              message: '已发送给朋友', duration: 1600
            });
          })

          Stack({ alignContent: Alignment.Center }) {
            Image($rawfile('images/icons/comment.svg')).width(14).height(14)
          }
          .width(28).height(28)
          .backgroundColor(Color.Transparent)
          .borderRadius(14)
          .onClick(() => { this.showVideoComments = true; })
        }
        .position({ x: '31%', y: '70.5%' })
        .zIndex(60)
      }

      if (!this.showVideoComments && this.videoList().length > 0) {
        Row({ space: 8 }) {
          if (this.currentVideo().lat !== 0 && this.currentVideo().lng !== 0) {
            Button('在地图上看 ›')
              .fontSize(fs(12, this.fontScale))
              .fontColor('#251C17')
              .backgroundColor('#FFF8ED')
              .height(36)
              .padding({ left: 12, right: 12 })
              .accessibilityText('在地图上看' + this.currentVideo().placeName)
              .onClick(() => this.openVideoMap())
          }
          if (this.currentVideo().actionType === 'course') {
            Text(this.videoCourseLabel())
              .fontSize(fs(10, this.fontScale))
              .fontColor('#FFFDF8')
              .border({ width: 1, color: '#99FFFDF8' })
              .padding({ left: 9, right: 9, top: 5, bottom: 5 })
              .borderRadius(12)
              .onClick(() => this.openVideoCourse())
          } else if (this.currentVideo().actionType === 'ticket') {
            Text(this.videoEventLabel())
              .fontSize(fs(10, this.fontScale))
              .fontColor('#FFFDF8')
              .border({ width: 1, color: '#99FFFDF8' })
              .padding({ left: 9, right: 9, top: 5, bottom: 5 })
              .borderRadius(12)
              .onClick(() => this.openVideoTicket())
          } else if (this.currentVideo().actionType === 'shop') {
            Text(this.shortLabel('购物 · ' + this.currentVideo().productName))
              .fontSize(fs(10, this.fontScale))
              .fontColor('#FFFDF8')
              .border({ width: 1, color: '#99FFFDF8' })
              .padding({ left: 9, right: 9, top: 5, bottom: 5 })
              .borderRadius(12)
              .onClick(() => this.openVideoShop())
          }
        }
        .padding({ left: 24, right: 24 })
        .position({ x: 0, y: '64.5%' })
        .zIndex(55)
      }
    }
    .width('100%').height('100%')
    .backgroundColor('#000000')
    .parallelGesture(
      PanGesture({ direction: PanDirection.Right, distance: 30 })
        .onActionEnd(() => {
          if (this.videoFeedTab === 0) {
            this.switchVideoFeed(1);
          } else {
            this.homeVideoMode = false;
            this.homeTab = 2;
          }
        })
    )
  }

  /** Take over the back button: close overlays, then leave video mode, then go home, and only then let the system exit. */
  onBackPress(): boolean {
    if (this.routeOverlay === 'agent') {
      this.closeAgent();
      return true;
    }
    if (this.routeOverlay !== '') {
      this.closeOverlayBack();
      return true;
    }
    if (this.homeVideoMode) {
      this.homeVideoMode = false;
      return true;
    }
    if (this.activeTab !== 0) {
      this.switchTab(0);
      return true;
    }
    return false;
  }

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      if (!this.ready) {
        Column({ space: 10 }) {
          Image($rawfile('images/xiaoyue.png')).width(92).height(92)
          Text('粤遗')
            .fontSize(30)
            .fontWeight(FontWeight.Bold)
            .fontColor(inkColor(this.darkMode))
          Text('正在整理岭南的非遗…')
            .fontSize(12)
            .fontColor(subColor(this.darkMode))
        }
        .width('100%').height('100%')
        .justifyContent(FlexAlign.Center)
        .backgroundColor(pageBg(this.darkMode))
      } else {
        Column() {
          if (this.routeOverlay === '') {
            if (this.activeTab !== 4 && this.activeTab !== 1 &&
              !(this.activeTab === 3 && !this.isLoggedIn) &&
              !(this.activeTab === 0 && this.homeVideoMode)) {
              AppHeader({
                showSearch: true,
                tapToOpenSearch: true,
                showMallFilter: this.activeTab === 0 && this.homeTab === 2,
                mallFilter: this.mallFilter,
                onMallFilter: (index: number) => { this.mallFilter = index; },
                searchPlaceholder: this.activeTab === 3 ? '搜索群聊或人' :
                  (this.homeTab === 1 ? '搜索我的关注' :
                    (this.homeTab === 2
                      ? (this.mallFilter === 1 ? '搜索活动或门票' : '搜索商品或工具')
                      : '非遗搜索')),
                searchText: this.activeTab === 1 && this.mapFocusAddress.length > 0 ? this.mapFocusAddress : this.searchKeyword,
                onSearch: (keyword: string) => {
                  if (this.activeTab === 3) {
                    this.openChatSearch(keyword);
                  } else {
                    this.openSearch(keyword);
                  }
                },
                onOpenSearch: () => {
                  if (this.activeTab === 3) {
                    this.openChatSearch('');
                  } else if (this.activeTab === 0 && this.homeTab === 1) {
                    this.scopedSearchScope = 'follow';
                    this.openOverlay('scopedsearch');
                  } else if (this.activeTab === 0 && this.homeTab === 2) {
                    this.scopedSearchScope = 'mall';
                    this.scopedSearchCategory =
                      ['全部', '购票', '成品', '半成品', '工具共享', '材料'][this.mallFilter];
                    this.openOverlay('scopedsearch');
                  } else {
                    this.openSearch('');
                  }
                },
                onLogin: () => {
                  if (this.isLoggedIn) {
                    this.switchTab(4);
                    this.routeOverlay = '';
                  } else {
                    this.openLogin();
                  }
                },
                onAgent: () => this.openAgent()
              })
            }
            Swiper(this.tabSwiper) {
              Column() {
                if (this.homeVideoMode) {
                  this.homeVideoPage()
                } else {
                  HomePage({
                    homeTab: $homeTab,
                    followedIds: $followedIds,
                    mallFilter: $mallFilter,
                    heritage: this.heritage, banners: this.banners, workshops: this.workshops,
                    events: this.events, courses: this.courses,
                    onOpenHeritage: (item: Heritage) => this.openHeritage(item),
                    onOpenMap: (item: Workshop) => this.openWorkshopMap(item),
                    onOpenVideos: () => { this.openOverlay('videos'); },
                    onOpenEvent: (item: HeritageEvent) => {
                      this.selectedEvent = item;
                      this.openOverlay('event');
                    },
                    onOpenProduct: (item: ProductItem) => {
                      this.selectedProduct = item;
                      this.openOverlay('product');
                    },
                    onOpenTicketDetail: (item: HeritageEvent) => {
                      this.selectedEvent = item;
                      this.openOverlay('ticketdetail');
                    },
                    onOpenCourse: (item: Course) => this.openCourse(item),
                    onOpenMicro: () => this.openMicroExperience(),
                    onOpenSubmit: () => { this.openOverlay('submit'); },
                    onOpenTickets: () => {
                      if (this.isLoggedIn) {
                        this.openOverlay('tickets');
                      } else {
                        this.openLogin();
                        this.pendingOverlay = 'tickets';
                      }
                    },
                    onOpenCart: () => { this.openOverlay('cart'); },
                    onOpenTools: () => { this.openOverlay('toolshare'); },
                    onOpenVideoMode: () => { this.homeVideoMode = true; },
                    onNeedLogin: () => this.openLogin(),
                    onPhoneHelp: () => {
                      this.getUIContext().getPromptAction().showToast({
                        message: '电话帮填：请拨打 12345，说明您想推荐的非遗',
                        duration: 3200
                      });
                    }
                  })
                }
              }
              .width('100%').height('100%')

              Column() {
                MapPage({
                  places: this.places, workshops: this.workshops, checkIns: this.checkIns, events: this.events,
                  focusEventId: this.mapFocusEventId,
                  onOpenEvent: (event: HeritageEvent) => {
                    this.selectedEvent = event;
                    this.openOverlay('ticketdetail');
                  },
                  focusName: this.mapFocusName, focusAddress: this.mapFocusAddress,
                  focusLat: this.mapFocusLat, focusLng: this.mapFocusLng,
                  onOpenCheckIn: () => { this.openOverlay('camera'); },
                  onOpenSubmit: () => { this.openOverlay('submit'); },
                  onReportWorkshop: () => { this.openOverlay('workshopreport'); },
                  onOpenAgent: () => this.openAgent(),
                  onSearch: (keyword: string) => this.openSearch(keyword),
                  onLogin: () => this.openLogin(),
                  onOpenRealMap: () => { this.openOverlay('realmap'); }
                })
              }
              .width('100%').height('100%')

              Column() {
                MessagesPage({
                  groups: this.groups,
                  pendingCount: this.pendingFriendCount,
                  onOpenGroup: (group: ChatGroup) => {
                    this.selectedGroup = group;
                    this.openOverlay('chat');
                  },
                  onOpenAgent: () => this.openAgent(),
                  onLogin: () => this.openLogin(),
                  onCreateGroup: (name: string, type: string, reason: string) => {
                    this.createGroup(name, type, reason);
                  },
                  onOpenCreateGroup: () => this.openOverlay('creategroup'),
                  onOpenPeople: () => this.openChatSearch(''),
                  onOpenFriends: () => this.openOverlay('friends'),
                  onOpenFriendRequests: () => this.openOverlay('friendrequests')
                })
              }
              .width('100%').height('100%')

              Column() {
                ProfilePage({
                  onLogin: () => this.openLogin(),
                  onPersonalInfo: () => this.openProfileRoute('personalinfo'),
                  onFriends: () => this.openProfileRoute('friends'),
                  onFriendRequests: () => this.openProfileRoute('friendrequests'),
                  onSettings: () => this.openProfileRoute('settings'),
                  onArchive: () => this.openProfileRoute('archive'),
                  onCertificate: () => {
                    if (this.isLoggedIn) {
                      this.openProfileRoute('certificatelist');
                    } else {
                      this.openProfileRoute('');
                      this.openLogin();
                    }
                  },
                  onCreator: () => this.openProfileRoute('creator'),
                onWorkshopOwner: () => this.openProfileRoute('workshopowner'),
                  onTickets: () => {
                    if (this.isLoggedIn) {
                      this.openProfileRoute('tickets');
                    } else {
                      this.openProfileRoute('');
                      this.openLogin();
                      this.pendingOverlay = 'tickets';
                    }
                  },
                  onCart: () => this.openProfileRoute('cart'),
                  onAmount: () => this.openProfileRoute('amount'),
                  onLogistics: () => this.openProfileRoute('logistics'),
                  onSubmit: () => this.openProfileRoute('submit'),
                  onReportWorkshop: () => this.openProfileRoute('workshopreport'),
                  onLogout: () => this.logout(),
                  onOpenAgent: () => this.openAgent(),
                  onLanguageChange: (language: string) => {
                    this.language = language;
                    this.saveCurrentSettings();
                  },
                  onNotifyChange: (enabled: boolean) => {
                    this.notifyEnabled = enabled;
                    this.saveCurrentSettings();
                  },
                  onCareApply: (care: boolean, tts: boolean) => {
                    this.careMode = care;
                    this.ttsEnabled = tts;
                    this.fontScale = care ? 1.25 : 1.0;
                    this.saveCurrentSettings();
                  }
                })
              }
              .width('100%').height('100%')
            }
            .indicator(false)
            .loop(false)
            .duration(280)
            .curve(Curve.EaseOut)
            .disableSwipe(true)
            .onChange((index: number) => {
              this.activeTab = this.tabOfPage(index);
              this.selectedTab = this.activeTab;
            })
            .layoutWeight(1)
            .width('100%')
          }
        }
        .width('100%').height('100%')
        .backgroundColor(pageBg(this.darkMode))
      }

      if (this.aiEnabled && this.ready &&
        !(this.routeOverlay === '' && (this.activeTab === 1 || this.homeVideoMode)) &&
        (this.routeOverlay === '' ||
          this.routeOverlay === 'detail' || this.routeOverlay === 'search' ||
          this.routeOverlay === 'settings' || this.routeOverlay === 'personalinfo' ||
          this.routeOverlay === 'friends' || this.routeOverlay === 'friendrequests' ||
          this.routeOverlay === 'creategroup' ||
          this.routeOverlay === 'submit' ||
          this.routeOverlay === 'success' || this.routeOverlay === 'videos' ||
          this.routeOverlay === 'event' || this.routeOverlay === 'course' ||
          this.routeOverlay === 'archive' || this.routeOverlay === 'tickets' ||
          this.routeOverlay === 'amount' || this.routeOverlay === 'logistics' ||
          this.routeOverlay === 'cart' || this.routeOverlay === 'toolshare' ||
          this.routeOverlay === 'workshopreport' ||
          this.routeOverlay === 'scopedsearch' ||
          this.routeOverlay === 'chatsearch' ||
          this.routeOverlay === 'realmap')) {
        XiaoYue({
          diameter: 48, showLabel: false,
          onTap: () => this.openAgent()
        })
        .position({ x: '84%', y: '80%' })
      }

      if (this.routeOverlay === '' && this.ready && !this.hideTabBar &&
        !(this.activeTab === 0 && this.homeVideoMode && this.showVideoComments)) {
        AppTabBar({
          active: this.selectedTab,
          messageDot: this.friendDot,
          homeLabel: this.activeTab === 0 && this.homeVideoMode
            ? (this.language === 'en' ? 'Short video' : '短视频')
            : (this.language === 'en' ? 'Home' : '首页'),
          onTab: (index: number) => {
            if (index === 0 && this.activeTab === 0) {
              if (this.homeVideoMode) {
                this.homeVideoMode = false;
              }
              return;
            }
            if (index !== 0) {
              this.homeVideoMode = false;
            }
            this.switchTab(index);
            this.refreshFriendDot();
          },
          onCamera: () => { this.openOverlay('camera'); }
        })
      }

      if (this.routeOverlay === '' && this.ready &&
        this.activeTab === 0 && this.homeVideoMode && this.showVideoComments) {
        Row({ space: 8 }) {
          TextInput({ placeholder: '说点什么…', text: this.commentText })
            .layoutWeight(1)
            .height(42)
            .fontSize(fs(12, this.fontScale))
            .backgroundColor(this.darkMode ? '#24302A' : '#F1E9DB')
            .borderRadius(21)
            .onChange((value: string) => { this.commentText = value; })
            .onSubmit(() => this.sendVideoComment())
          Text('发送')
            .fontSize(fs(11, this.fontScale))
            .fontColor('#FFFDF8')
            .backgroundColor(Palette.cinnabar)
            .padding({ left: 20, right: 20, top: 10, bottom: 10 })
            .borderRadius(18)
            .onClick(() => this.sendVideoComment())
        }
        .width('100%')
        .padding({ left: 12, right: 12, top: 8, bottom: 14 })
        .backgroundColor(cardBg(this.darkMode))
        .border({ width: { top: 1 }, color: '#D8CCBB' })
        .zIndex(200)
      }

      if (this.routeOverlay === 'detail') {
        HeritageDetail({
          item: this.selectedHeritage,
          onBack: () => this.closeOverlayBack(),
          onNeedLogin: () => this.openLogin(),
          onOpenMap: (item: Heritage) => this.openMap(item.title, item.address, item.lat, item.lng),
          onSearch: (keyword: string) => this.openSearch(keyword),
          onAgent: () => this.openAgent()
        })
      } else if (this.routeOverlay === 'ticketdetail') {
        TicketDetailPage({
          event: this.selectedEvent,
          onBack: () => this.closeOverlayBack(),
          onNeedLogin: () => this.openLogin(),
          onBooked: () => { this.openOverlay('tickets'); },
          onOpenTickets: () => { this.openOverlay('tickets'); },
          onAgent: () => this.openAgent()
        })
      } else if (this.routeOverlay === 'product') {
        ProductDetailPage({
          product: this.selectedProduct,
          onBack: () => this.closeOverlayBack(),
          onOpenCart: () => { this.openOverlay('cart'); },
          onAgent: () => this.openAgent(),
          onNeedLogin: () => this.openLogin()
        })
      } else if (this.routeOverlay === 'event') {
        EventDetail({
          event: this.selectedEvent,
          onBack: () => this.closeOverlayBack(),
          onSearch: (keyword: string) => this.openSearch(keyword),
          onAgent: () => this.openAgent(),
          onOpenMap: (name: string, address: string, lat: number, lng: number) => {
            this.openMap(name, address, lat, lng);
          }
        })
      } else if (this.routeOverlay === 'course') {
        CourseDetail({
          course: this.selectedCourse,
          lessons: this.courseLessons,
          onBack: () => this.closeOverlayBack(),
          onSearch: (keyword: string) => this.openSearch(keyword),
          onAgent: () => this.openAgent(),
          onOpenMicro: () => this.openMicroExperience()
        })
      } else if (this.routeOverlay === 'micro') {
        MicroExperiencePage({
          onBack: () => this.closeOverlayBack(),
          onFinish: () => {
            this.getUIContext().getPromptAction().showToast({
              message: '皮影微体验完成，已记入你的玩造记录', duration: 2200
            });
            this.closeOverlayBack();
          }
        })
      } else if (this.routeOverlay === 'archive') {
        LearningArchive({
          onBack: () => this.closeOverlayBack(),
          onSearch: (keyword: string) => this.openSearch(keyword),
          onAgent: () => this.openAgent(),
          onOpenCourse: (item: Course) => this.openCourse(item)
        })
      } else if (this.routeOverlay === 'creator') {
        CreatorCenterPage({
          onBack: () => this.closeOverlayBack(),
          onAgent: () => this.openAgent(),
          onNeedLogin: () => this.openLogin(),
          onOpenCamera: () => { this.openOverlay('camera'); }
        })
      } else if (this.routeOverlay === 'workshopowner') {
        WorkshopOwnerPage({
          workshops: this.workshops,
          courses: this.courses,
          onBack: () => this.closeOverlayBack(),
          onAgent: () => this.openAgent()
        })
      } else if (this.routeOverlay === 'certificatelist') {
        CertificateListPage({
          onBack: () => this.closeOverlayBack(),
          onOpenProgress: () => { this.openOverlay('certificate'); },
          onOpenDetail: (title: string, course: string, date: string) => {
            this.certificateTitle = title;
            this.certificateCourse = course;
            this.certificateDate = date;
            this.openOverlay('certificate');
          },
          onNeedLogin: () => this.openLogin(),
          onAgent: () => this.openAgent()
        })
      } else if (this.routeOverlay === 'certificate') {
        CertificatePage({
          certificateTitle: this.certificateTitle,
          graduateDate: this.certificateDate,
          onBack: () => { this.openOverlay('certificatelist'); },
          onSearch: (keyword: string) => this.openSearch(keyword),
          onAgent: () => this.openAgent(),
          onNeedLogin: () => this.openLogin(),
          onOpenArchive: () => { this.openOverlay('archive'); }
        })
      } else if (this.routeOverlay === 'tickets') {
        TicketsPage({
          onBack: () => this.closeOverlayBack(),
          onSearch: (keyword: string) => this.openSearch(keyword),
          onAgent: () => this.openAgent()
        })
      } else if (this.routeOverlay === 'cart') {
        CartPage({
          onBack: () => this.closeOverlayBack(),
          onSearch: (keyword: string) => this.openSearch(keyword),
          onAgent: () => this.openAgent()
        })
      } else if (this.routeOverlay === 'workshopreport') {
        WorkshopReportPage({
          onBack: () => this.closeOverlayBack(),
          onDone: () => this.closeOverlayBack(),
          onNeedLogin: () => this.openLogin()
        })
      } else if (this.routeOverlay === 'toolshare') {
        ToolSharePage({
          onBack: () => this.closeOverlayBack(),
          onSearch: (keyword: string) => this.openSearch(keyword),
          onAgent: () => this.openAgent(),
          onNeedLogin: () => this.openLogin()
        })
      } else if (this.routeOverlay === 'amount') {
        AmountPage({
          onBack: () => this.closeOverlayBack(),
          onSearch: (keyword: string) => this.openSearch(keyword),
          onAgent: () => this.openAgent()
        })
      } else if (this.routeOverlay === 'logistics') {
        LogisticsPage({
          onBack: () => this.closeOverlayBack(),
          onSearch: (keyword: string) => this.openSearch(keyword),
          onAgent: () => this.openAgent()
        })
      } else if (this.routeOverlay === 'realmap') {
        RealMapPage({
          onBack: () => this.closeOverlayBack(),
          onSearch: (keyword: string) => this.openSearch(keyword),
          onAgent: () => this.openAgent()
        })
      } else if (this.routeOverlay === 'search') {
        SearchResultPage({
          keyword: this.searchKeyword,
          onBack: () => this.closeOverlayBack(),
          onOpenMap: (name: string, address: string, lat: number, lng: number) => {
            this.openMap(name, address, lat, lng);
          },
          onSubmit: () => { this.openOverlay('submit'); },
          onLogin: () => this.openLogin(),
          onOpenHeritage: (item: Heritage) => this.openHeritage(item),
          onOpenEvent: (item: HeritageEvent) => {
            this.selectedEvent = item;
            this.openOverlay('event');
          },
          onAgent: () => this.openAgent()
        })
      } else if (this.routeOverlay === 'videos') {
        VideoListPage({
          heritage: this.heritage,
          onBack: () => this.closeOverlayBack(),
          onOpenHeritage: (item: Heritage) => this.openHeritage(item),
          onSearch: (keyword: string) => this.openSearch(keyword),
          onLogin: () => this.openLogin(),
          onAgent: () => this.openAgent()
        })
      } else if (this.routeOverlay === 'creategroup') {
        CreateGroupPage({
          onBack: () => this.closeOverlayBack(),
          onCreated: (name: string, type: string, reason: string) => {
            this.createGroup(name, type, reason);
            this.closeOverlayBack();
          },
          onNeedLogin: () => this.openLogin()
        })
      } else if (this.routeOverlay === 'friends') {
        FriendsPage({
          onBack: () => this.closeOverlayBack(),
          onOpenChat: (group: ChatGroup) => {
            this.selectedGroup = group;
            this.openOverlay('chat');
          }
        })
      } else if (this.routeOverlay === 'friendrequests') {
        FriendRequestsPage({
          onBack: () => this.closeOverlayBack()
        })
      } else if (this.routeOverlay === 'personalinfo') {
        PersonalInfoPage({
          onBack: () => this.closeOverlayBack()
        })
      } else if (this.routeOverlay === 'settings') {
        SettingsPage({
          onboarding: false,
          onBack: () => this.closeOverlayBack(),
          onDone: () => this.closeOverlayBack()
        })
      } else if (this.routeOverlay === 'onboarding') {
        SettingsPage({
          onboarding: true,
          onBack: () => this.closeOverlayBack(),
          onDone: () => {
            this.routeOverlay = '';
            this.switchTab(0);
          }
        })
      } else if (this.routeOverlay === 'login') {
        LoginPage({
          onClose: () => this.closeOverlayToTab(),
          onSuccess: (user: UserProfile) => { this.onLoginSuccess(user); }
        })
      } else if (this.routeOverlay === 'submit') {
        SubmitWorkshopPage({
          onBack: () => this.closeOverlayBack(),
          onSubmitted: () => this.submitDone(),
          onNeedLogin: () => { this.pendingOverlay = 'submit'; this.openLogin(); },
          onAgent: () => this.openAgent()
        })
      } else if (this.routeOverlay === 'success') {
        SubmitSuccessPage({
          onDone: () => {
            this.routeOverlay = '';
            this.switchTab(0);
          }
        })
      } else if (this.routeOverlay === 'camera') {
        CameraPage({
          workshops: this.workshops, places: this.places,
          onClose: () => { this.routeOverlay = ''; },
          onNeedLogin: () => this.openLogin(),
          onPublished: (name: string, caption: string, media: string, mediaType: string) => {
            this.publishDone(name, caption, media, mediaType);
          }
        })
      } else if (this.routeOverlay === 'scopedsearch') {
        ScopedSearchPage({
          scope: this.scopedSearchScope,
          heritage: this.heritage,
          followedIds: this.followedIds,
          category: this.scopedSearchCategory,
          events: this.events,
          onBack: () => this.closeOverlayBack(),
          onOpenHeritage: (item: Heritage) => this.openHeritage(item),
          onOpenEvent: (item: HeritageEvent) => {
            this.selectedEvent = item;
            this.openOverlay('event');
          },
          onAgent: () => this.openAgent()
        })
      } else if (this.routeOverlay === 'chatsearch') {
        ChatSearchPage({
          groups: this.groups,
          initialKeyword: this.chatSearchKeyword,
          onBack: () => this.closeOverlayBack(),
          onOpenGroup: (group: ChatGroup) => {
            this.selectedGroup = group;
            this.openOverlay('chat');
          },
          onAgent: () => this.openAgent(),
          onAddFriend: (name: string) => { this.sendFriendRequestTo(name); }
        })
      } else if (this.routeOverlay === 'chat') {
        ChatRoomPage({
          group: this.selectedGroup,
          onBack: () => this.closeOverlayBack(),
          onAgent: () => this.openAgent(),
          onSearch: (keyword: string) => this.openSearch(keyword)
        })
      } else if (this.routeOverlay === 'agent') {
        AgentPanel({
          onClose: () => this.closeAgent(),
          onAction: (result: AgentResult) => { this.handleAgent(result); }
        })
      }

    }
    .width('100%').height('100%')
    .backgroundColor(pageBg(this.darkMode))
  }
}