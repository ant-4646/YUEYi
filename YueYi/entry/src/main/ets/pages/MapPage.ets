import { webview } from '@kit.ArkWeb';
import { window } from '@kit.ArkUI';
import { CheckInRecord, HeritageEvent, MapPlace, Workshop } from '../model/Models';
import { AppHeader } from '../components/AppHeader';
import { Palette, cardBg, fs, inkColor, lineColor, mapXPct, mapYPct, pageBg, subColor } from '../common/Theme';
import { WorkshopContact } from '../components/WorkshopContact';
import { TapGuard } from '../common/TapGuard';

/**
 * AMap: console -> application management -> create app -> add key, with the
 * platform set to "Web (JS API)". With a key the map switches to AMap tiles;
 * leave it empty to keep the default tiles.
 */
const AMAP_JS_KEY: string = '8165764b65146a752d327fc7596fc1e2';
/** AMap JS API 2.0 security code (console -> security code); empty when unused */
const AMAP_SECURITY_CODE: string = '';

class MapMarker {
  key: string;
  lat: number;
  lng: number;
  label: string;
  constructor(key: string, lat: number, lng: number, label: string) {
    this.key = key;
    this.lat = lat;
    this.lng = lng;
    this.label = label;
  }
}

class MarkerBridge {
  onSelect: (key: string) => void = () => {};
  select(key: string): void {
    this.onSelect(key);
  }
}

@Component
export struct MapPage {
  @Prop @Watch('renderMarkers') places: MapPlace[] = [];
  @Prop @Watch('renderMarkers') events: HeritageEvent[] = [];
  @Prop @Watch('focusChanged') focusEventId: number = 0;
  @Prop @Watch('renderMarkers') workshops: Workshop[] = [];
  @Prop checkIns: CheckInRecord[] = [];
  @Prop @Watch('focusChanged') focusName: string = '';
  @Prop @Watch('focusChanged') focusAddress: string = '';
  @Prop @Watch('focusChanged') focusLat: number = 0;
  @Prop @Watch('focusChanged') focusLng: number = 0;
  @StorageLink('darkMode') darkMode: boolean = false;
  @StorageLink('fontScale') fontScale: number = 1;
  @State activeCategory: string = '全部';
  @State selectedEvent: HeritageEvent | undefined = undefined;
  private markerBridge: MarkerBridge = new MarkerBridge();
  onOpenEvent: (event: HeritageEvent) => void = () => {};
  @State nearbyOnly: boolean = false;
  @State selectedName: string = '';
  @State selectedAddress: string = '';
  @State selectedDesc: string = '';
  @State selectedLat: number = 0;
  @State selectedLng: number = 0;
  @State hasSelected: boolean = false;
  @State selectedWorkshopId: number = 0;
  @State showContact: boolean = false;
  @State mapW: number = 0;
  @State mapH: number = 0;
  @State mapScale: number = 1.0;
  @State mapPanX: number = 0;
  @State mapPanY: number = 0;
  @State pulse: boolean = false;
  @State webReady: boolean = false;
  @State keyboardHeight: number = 0;
  private timer: number = -1;
  private mainWindow: window.Window | null = null;
  private keyboardHandler: (height: number) => void = (height: number) => {
    this.keyboardHeight = height;
  };
  private webController: webview.WebviewController = new webview.WebviewController();
  private baseScale: number = 1.0;
  private basePanX: number = 0;
  private basePanY: number = 0;
  private focusPending: boolean = false;
  onOpenCheckIn: () => void = () => {};
  onOpenSubmit: () => void = () => {};
  onReportWorkshop: () => void = () => {};
  onOpenAgent: () => void = () => {};
  onSearch: (keyword: string) => void = (keyword: string) => {};
  onLogin: () => void = () => {};
  onOpenRealMap: () => void = () => {};

  aboutToAppear(): void {
    this.markerBridge.onSelect = (key: string) => this.selectMarker(key);
    this.bindKeyboard();
    this.timer = setInterval(() => {
      this.pulse = !this.pulse;
    }, 1200);
    this.applyFocus();
  }

  aboutToDisappear(): void {
    if (this.timer >= 0) {
      clearInterval(this.timer);
      this.timer = -1;
    }
    this.mainWindow?.off('keyboardHeightChange', this.keyboardHandler);
    this.mainWindow = null;
  }

  private async bindKeyboard(): Promise<void> {
    try {
      const win = await window.getLastWindow(getContext(this));
      this.mainWindow = win;
      win.on('keyboardHeightChange', this.keyboardHandler);
    } catch (err) {
      // Keyboard avoidance is best-effort on emulator.
    }
  }

  private focusChanged(): void {
    this.applyFocus();
  }

  private applyFocus(): void {
    if (this.focusName.length > 0) {
      this.selectedName = this.focusName;
      this.selectedAddress = this.focusAddress;
      this.selectedLat = this.focusLat;
      this.selectedLng = this.focusLng;
      const place = this.places.find((item: MapPlace) => item.name === this.focusName);
      this.selectedDesc = place?.description ?? '';
      this.selectedEvent = this.events.find((item: HeritageEvent) => item.id === this.focusEventId) ??
        this.eventAt(this.focusLat, this.focusLng);
      this.hasSelected = true;
      this.mapScale = 1.5;
      this.focusPending = true;
      if (this.mapW > 0 && this.mapH > 0) {
        this.centerOnFocus();
      }
    } else {
      this.hasSelected = false;
      this.focusPending = false;
    }
  }

  private centerOnFocus(): void {
    if (!this.focusPending || this.mapW <= 0 || this.mapH <= 0) {
      return;
    }
    if (!this.webReady) {
      return;
    }
    this.focusWebMap();
    this.focusPending = false;
  }

  private mapSource(): string {
    return AMAP_JS_KEY.length > 0 ? 'map/amap-inline.html' : 'map/osm-inline.html';
  }

  private focusWebMap(): void {
    if (!this.webReady || this.focusLat === 0 || this.focusLng === 0) {
      return;
    }
    this.webController.runJavaScript(
      `window.focusPlace(${this.focusLat},${this.focusLng},${JSON.stringify(this.focusName)},${JSON.stringify(this.focusAddress)})`)
      .catch(() => {});
  }

  private eventAt(lat: number, lng: number): HeritageEvent | undefined {
    if (lat === 0 || lng === 0) {
      return undefined;
    }
    return this.events.find((item: HeritageEvent) =>
      Math.abs(item.lat - lat) < 0.003 && Math.abs(item.lng - lng) < 0.003);
  }

  private renderMarkers(): void {
    if (!this.webReady) {
      return;
    }
    const markers: MapMarker[] = [];
    if (this.activeCategory === '全部') {
      this.places.forEach((place: MapPlace) => {
        markers.push(new MapMarker('place:' + place.id.toString(), place.lat, place.lng, place.name));
      });
    }
    if (this.activeCategory === '工坊') {
      this.workshops.forEach((workshop: Workshop) => {
        markers.push(new MapMarker('workshop:' + workshop.id.toString(), workshop.lat, workshop.lng, workshop.name));
      });
      this.places.filter((place: MapPlace) => place.id < 0).forEach((place: MapPlace) => {
        markers.push(new MapMarker('place:' + place.id.toString(), place.lat, place.lng, place.name));
      });
    }
    if (this.activeCategory === '活动') {
      this.events.forEach((event: HeritageEvent) => {
        markers.push(new MapMarker('event:' + event.id.toString(), event.lat, event.lng, event.title));
      });
    }
    this.webController.runJavaScript(`window.renderPlaces(${JSON.stringify(markers)})`).catch(() => {});
  }

  private selectMarker(key: string): void {
    const parts = key.split(':');
    const id = Number(parts[1]);
    if (parts[0] === 'event') {
      const event = this.events.find((item: HeritageEvent) => item.id === id);
      if (event !== undefined) {
        this.selectedName = event.title;
        this.selectedAddress = event.address;
        this.selectedDesc = '';
        this.selectedEvent = event;
        this.hasSelected = true;
      }
    } else if (parts[0] === 'workshop') {
      const workshop = this.workshops.find((item: Workshop) => item.id === id);
      if (workshop !== undefined) {
        this.selectWorkshop(workshop);
      }
    } else if (parts[0] === 'place') {
      const place = this.places.find((item: MapPlace) => item.id === id);
      if (place !== undefined) {
        this.selectPlace(place);
      }
    }
  }

  private clampPan(): void {
    const maxX = this.mapW * (this.mapScale - 1) / 2;
    const maxY = this.mapH * (this.mapScale - 1) / 2;
    this.mapPanX = Math.max(-maxX, Math.min(maxX, this.mapPanX));
    this.mapPanY = Math.max(-maxY, Math.min(maxY, this.mapPanY));
  }

  private setScale(value: number): void {
    this.mapScale = Math.max(1.0, Math.min(2.0, value));
    this.clampPan();
  }

  private zoomIn(): void {
    this.setScale(this.mapScale + 0.5);
  }

  private zoomOut(): void {
    this.setScale(this.mapScale - 0.5);
    if (this.mapScale <= 1.0) {
      this.mapPanX = 0;
      this.mapPanY = 0;
    }
  }

  private resetZoom(): void {
    this.mapScale = 1.0;
    this.mapPanX = 0;
    this.mapPanY = 0;
  }

  private scaleText(): string {
    return this.mapScale.toFixed(1) + 'x';
  }

  private filteredPlaces(): MapPlace[] {
    let list: MapPlace[] = this.activeCategory === '附近景点'
      ? this.places
      : this.places.filter((item: MapPlace) => item.category === this.activeCategory);
    if (!this.nearbyOnly) {
      return list;
    }
    const centerLat = 23.129;
    const centerLng = 113.264;
    return list.filter((item: MapPlace) => item.lat !== 0 || item.lng !== 0)
      .sort((a: MapPlace, b: MapPlace) => {
        const da = (a.lat - centerLat) * (a.lat - centerLat) + (a.lng - centerLng) * (a.lng - centerLng);
        const db = (b.lat - centerLat) * (b.lat - centerLat) + (b.lng - centerLng) * (b.lng - centerLng);
        return da - db;
      })
      .slice(0, 6);
  }

  private selectPlace(item: MapPlace): void {
    this.selectedName = item.name;
    this.selectedAddress = item.address;
    this.selectedDesc = item.description;
    this.selectedEvent = this.eventAt(item.lat, item.lng);
    this.selectedLat = item.lat;
    this.selectedLng = item.lng;
    this.selectedWorkshopId = 0;
    this.hasSelected = true;
  }

  private selectWorkshop(item: Workshop): void {
    this.selectedName = item.name;
    this.selectedAddress = item.address;
    this.selectedDesc = item.intro;
    this.selectedEvent = this.eventAt(item.lat, item.lng);
    this.selectedLat = item.lat;
    this.selectedLng = item.lng;
    this.selectedWorkshopId = item.id;
    this.hasSelected = true;
  }

  private selectCheckIn(item: CheckInRecord): void {
    this.selectedName = item.poiName;
    this.selectedAddress = item.address;
    this.selectedDesc = item.caption;
    this.selectedEvent = undefined;
    this.selectedLat = item.lat;
    this.selectedLng = item.lng;
    this.selectedWorkshopId = 0;
    this.hasSelected = true;
  }

  @Builder
  categoryButton(label: string, iconText: string) {
    Column({ space: 2 }) {
      Text(iconText)
        .fontSize(15)
        .fontColor(this.activeCategory === label ? '#FFFDF8' : inkColor(this.darkMode))
      Text(label)
        .fontSize(fs(11, this.fontScale))
        .fontColor(this.activeCategory === label ? '#FFFDF8' : inkColor(this.darkMode))
        .fontWeight(this.activeCategory === label ? FontWeight.Medium : FontWeight.Normal)
    }
    .width('100%')
    .height(54)
    .justifyContent(FlexAlign.Center)
    .backgroundColor(this.activeCategory === label ? Palette.cinnabar : cardBg(this.darkMode))
    .borderRadius(16)
    .border({ width: 1, color: this.activeCategory === label ? Palette.cinnabar : lineColor(this.darkMode) })
    .onClick(() => {
      this.activeCategory = label;
      this.hasSelected = false;
      this.renderMarkers();
      this.webController.runJavaScript('window.clearPlaceFocus()').catch(() => {});
    })
  }

  @Builder
  selectedCard() {
    Column({ space: 8 }) {
      Row() {
        Column({ space: 3 }) {
          Text(this.selectedName)
            .fontSize(fs(17, this.fontScale))
            .fontWeight(FontWeight.Bold)
            .fontColor(inkColor(this.darkMode))
          Text(this.selectedAddress)
            .fontSize(fs(11, this.fontScale))
            .fontColor(subColor(this.darkMode))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        Text('×')
          .fontSize(20)
          .fontColor(subColor(this.darkMode))
          .padding(6)
          .onClick(() => { this.hasSelected = false; })
      }
      .width('100%')
      if (this.selectedDesc.length > 0) {
        Text(this.selectedDesc)
          .fontSize(fs(11, this.fontScale))
          .fontColor(subColor(this.darkMode))
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')
      }
      if (this.selectedEvent !== undefined) {
        Text(this.selectedEvent.title + ' · ' + this.selectedEvent.startDate)
          .fontSize(fs(12, this.fontScale))
          .fontColor(this.darkMode ? '#DFD2BA' : Palette.green)
          .fontWeight(FontWeight.Medium)
          .width('100%')
        if (this.selectedEvent.booking.length > 0) {
          Text(this.selectedEvent.booking)
            .fontSize(fs(11, this.fontScale))
            .fontColor(subColor(this.darkMode))
            .width('100%')
        }
      }
      Row({ space: 10 }) {
        if (this.selectedWorkshopId > 0) {
          Button('联系工坊')
            .fontSize(fs(12, this.fontScale))
            .fontColor('#FFFDF8')
            .backgroundColor(Palette.green)
            .height(40)
            .layoutWeight(1)
            .onClick(() => TapGuard.handle('联系工坊', () => { this.showContact = true; }))
        }
        Button('拍照打卡')
          .fontSize(fs(12, this.fontScale))
          .fontColor(inkColor(this.darkMode))
          .backgroundColor(this.darkMode ? '#303831' : '#F2EBDF')
          .height(40)
          .layoutWeight(1)
          .onClick(() => this.onOpenCheckIn())
        if (this.selectedEvent !== undefined) {
          Button('查看活动与预约 ›')
            .fontSize(fs(12, this.fontScale))
            .fontColor('#FFFDF8')
            .backgroundColor(Palette.cinnabar)
            .height(40)
            .layoutWeight(2)
            .onClick(() => {
              const event = this.selectedEvent;
              if (event !== undefined) {
                this.onOpenEvent(event);
              }
            })
        }
      }
      .width('100%')
    }
    .width('90%')
    .padding(13)
    .backgroundColor(cardBg(this.darkMode))
    .borderRadius(18)
    .border({ width: 1, color: lineColor(this.darkMode) })
    .shadow({ radius: 18, color: this.darkMode ? '#66000000' : '#22000000', offsetY: 6 })
    .margin({ top: 4, bottom: 8 })
  }

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      Column() {
        Stack({ alignContent: Alignment.TopStart }) {
          Web({ src: $rawfile(this.mapSource()), controller: this.webController })
            .width('100%').height('100%')
            .javaScriptAccess(true)
            .domStorageAccess(true)
            .fileAccess(true)
            .mixedMode(MixedMode.All)
            .javaScriptProxy({
              object: this.markerBridge, name: 'YueYiMap', methodList: ['select'], controller: this.webController
            })
            .onPageEnd(() => {
              this.webReady = true;
              if (AMAP_JS_KEY.length > 0) {
                const security = AMAP_SECURITY_CODE.length > 0
                  ? 'window._AMapSecurityConfig={securityJsCode:' + JSON.stringify(AMAP_SECURITY_CODE) + '};'
                  : '';
                this.webController.runJavaScript(
                  security + 'window.initAmap(' + JSON.stringify(AMAP_JS_KEY) + ');'
                ).catch(() => {});
              }
              this.renderMarkers();
              if (this.focusName.length > 0) {
                this.focusWebMap();
              }
            })


        }
        .layoutWeight(1)
        .width('100%')
        .clip(true)
        .onAreaChange((oldValue: Area, newValue: Area) => {
          this.mapW = Number(newValue.width);
          this.mapH = Number(newValue.height);
          if (this.focusPending) {
            this.centerOnFocus();
          }
        })

        AppHeader({
          showSearch: true,
          showAccount: false,
          tapToOpenSearch: false,
          searchPlaceholder: '搜索地点或工坊',
          searchText: this.focusAddress,
          onSearch: (keyword: string) => this.onSearch(keyword),
          onOpenSearch: () => this.onSearch(''),
          onLogin: () => this.onLogin(),
          onAgent: () => this.onOpenAgent()
        })
        Grid() {
          GridItem() { this.categoryButton('全部', '◎') }
          GridItem() { this.categoryButton('工坊', '作') }
          GridItem() { this.categoryButton('活动', '日') }
          GridItem() {
            Text('＋ 上报')
              .fontSize(fs(12, this.fontScale))
              .fontColor(Palette.cinnabar)
              .fontWeight(FontWeight.Medium)
              .width('100%').height(54)
              .textAlign(TextAlign.Center)
              .borderRadius(16)
              .border({ width: 1, color: '#66B5462F' })
              .onClick(() => this.onReportWorkshop())
          }
        }
        .columnsTemplate('1fr 1fr 1fr 1fr')
        .columnsGap(10)
        .padding({ left: 20, right: 20, top: 8, bottom: 8 })
        .height(70)

        if (this.hasSelected) {
          this.selectedCard()
        }
        Blank().height(96)
      }
      .width('100%').height('100%')

      if (this.showContact && this.selectedWorkshopId > 0) {
        WorkshopContact({
          workshopId: this.selectedWorkshopId,
          workshops: this.workshops,
          onClose: () => { this.showContact = false; }
        })
      }
    }
    .width('100%').height('100%')
    .backgroundColor(pageBg(this.darkMode))
  }
}