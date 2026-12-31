import {
  Banner, ChatGroup, ChatMessage, CheckInRecord, CommentItem, Course, CourseLesson,
  Heritage, HeritageEvent, MapPlace, UserProfile, Workshop
} from '../model/Models';

export const SEED_HERITAGE: Heritage[] = [
  {
    id: 1, title: '广彩瓷烧制技艺', category: '传统技艺', region: '广州', isLocal: false,
    cover: 'images/covers/guangcai.png', video: 'video/heritage.mp4', duration: '12:30',
    materialName: '广彩瓷绘制', purchaseUrl: 'https://example.com/material/guangcai',
    intro: '广彩是广州织金彩瓷的简称。匠人先在白瓷胎上勾线，再填染红、绿、黄、蓝等彩料，入炉烧成后金碧辉煌。它把景德镇的瓷胎与广州的彩绘、外销审美结合在一起，是海上丝路留下的艳丽一笔。',
    story: '清代广州十三行商船云集，欧洲商人带来瓷胎与图样，广州画师把岭南花鸟、西洋人物和金色纹样画在同一只盘上。广彩因此成为“订制的外销瓷”，一只盘子要走完画线、填色、描金、烧制等多道工序。',
    storyTitle: '一只盘子的海上旅程',
    address: '广州市荔湾区恩宁路99号', lat: 23.116, lng: 113.238, sort: 1
  },
  {
    id: 2, title: '广绣', category: '传统技艺', region: '广州', isLocal: false,
    cover: 'images/covers/guangxiu.png', video: 'video/heritage.mp4', duration: '10:18',
    materialName: '广绣入门绣绷', purchaseUrl: 'https://example.com/material/guangxiu',
    intro: '广绣以构图饱满、色泽富丽、针法多变著称。丝线劈成极细的绒线，绣出的花瓣有光泽，鸟羽有层次。它与潮绣合称粤绣，是岭南女红中最细腻的一支。',
    story: '旧时广州绣坊里的绣娘，常把一根丝线劈成十几股。她们在绢面上绣荔枝、孔雀、木棉花，也绣商船带来的西洋图样。一针一线之间，既有水乡的温润，也有通商口岸的开放。',
    storyTitle: '一针一线，绣出岭南',
    address: '广州市荔湾区中山七路恩龙里34号', lat: 23.129, lng: 113.246, sort: 2
  },
  {
    id: 3, title: '潮州木雕', category: '传统美术', region: '潮州', isLocal: false,
    cover: 'images/covers/woodcarving.png', video: 'video/heritage.mp4', duration: '09:42',
    materialName: '潮州木雕练习料', purchaseUrl: 'https://example.com/material/woodcarving',
    intro: '潮州木雕以多层镂空、金漆通雕见长。梁枋、门窗、神龛、馔盒上都能落刀，人物、花鸟、蟹篓层层叠叠，光线穿过时形成细密的影子。',
    story: '潮州人建祠堂、修宅院，木雕师傅把整座戏台搬上梁架。一个蟹篓要刻出竹篾的穿插，一个人物要顾到衣纹和神态。金漆一上，木头的日常器物就有了仪式感。',
    storyTitle: '梁架上的戏台',
    address: '潮州市湘桥区太平路', lat: 23.657, lng: 116.622, sort: 3
  },
  {
    id: 4, title: '佛山狮头扎作', category: '传统技艺', region: '佛山', isLocal: false,
    cover: 'images/covers/lionhead.png', video: 'video/heritage.mp4', duration: '11:05',
    materialName: '佛山狮头扎作材料包', purchaseUrl: 'https://example.com/material/lionhead',
    intro: '佛山狮头用竹篾扎骨架，糊纸、上色、装狮被。不同颜色的狮头对应不同性格，刘备狮、关公狮、张飞狮各有讲究，是醒狮表演的灵魂。',
    story: '扎狮头先要选竹、破篾、扎架。老师傅用手一弯，竹篾就有了狮鼻和狮角的弧度。狮头做好后还要“开眼”，一笔落下，狮子才算真正有了神。',
    storyTitle: '竹篾一弯，狮王有了骨',
    address: '佛山市禅城区祖庙路21号', lat: 23.026, lng: 113.112, sort: 4
  },
  {
    id: 5, title: '广东醒狮', category: '传统舞蹈', region: '佛山', isLocal: false,
    cover: 'images/covers/awakeninglion.png', video: 'video/heritage.mp4', duration: '08:56',
    materialName: '', purchaseUrl: '',
    intro: '广东醒狮融武术、舞蹈、鼓乐于一体。狮头、狮尾两人配合，在梅花桩、高台上完成采青、吐瑞等动作，鼓点一起，整条街都热闹起来。',
    story: '醒狮原名瑞狮，清末民初在佛山、广州一带盛行。狮队走街串巷，以“采青”祈福。青是生菜、红包或柚子，采到青，便把好意头送给主家。',
    storyTitle: '鼓点一响，南狮起势',
    address: '佛山市禅城区祖庙路21号', lat: 23.025, lng: 113.110, sort: 5
  },
  {
    id: 6, title: '粤剧', category: '传统戏剧', region: '广州', isLocal: false,
    cover: 'images/covers/yueju.png', video: 'video/heritage.mp4', duration: '13:20',
    materialName: '', purchaseUrl: '',
    intro: '粤剧以粤语演唱，唱腔吸收梆子、二黄、南音、木鱼等元素。红船、戏棚、伶人、锣鼓，构成了岭南水乡最热闹的夜间记忆。',
    story: '旧时粤剧戏班坐红船沿珠江水网演出，船头是舞台，船尾是生活。戏班到埠，锣鼓一响，村民便搬着板凳来看戏。南国红豆，就这样在水上生根。',
    storyTitle: '红船上的南国红豆',
    address: '广州市越秀区东风东路703号', lat: 23.129, lng: 113.300, sort: 6
  },
  {
    id: 7, title: '广东音乐', category: '传统音乐', region: '广州', isLocal: false,
    cover: 'images/covers/music.png', video: 'video/heritage.mp4', duration: '07:45',
    materialName: '', purchaseUrl: '',
    intro: '广东音乐以高胡、扬琴、秦琴等丝竹乐器为主，旋律轻快明亮。《步步高》《雨打芭蕉》《赛龙夺锦》都是一听就认得的岭南声音。',
    story: '茶楼里一桌一椅，几位乐师围坐，高胡一拉，扬琴一打，街坊就停下脚步。广东音乐不长篇大论，它把水乡的雨、节日的锣鼓和市井的喜气，收进三五分钟里。',
    storyTitle: '茶楼里的一阕岭南',
    address: '广州市越秀区文明路', lat: 23.126, lng: 113.281, sort: 7
  },
  {
    id: 8, title: '凉茶', category: '民俗', region: '广州', isLocal: false,
    cover: 'images/covers/liangcha.png', video: 'video/heritage.mp4', duration: '06:30',
    materialName: '广东凉茶包', purchaseUrl: 'https://example.com/material/liangcha',
    intro: '广东凉茶以药食同源的草本熬煮，清热解毒、生津润燥。街头凉茶铺的一碗深色药汤，是岭南人应对湿热气候的生活智慧。',
    story: '旧时凉茶铺门口摆着大铜壶，师傅用长勺舀起深色茶汤。苦口良药，街坊喝完再含一颗陈皮梅。凉茶不只是一碗水，也是邻里之间的照应。',
    storyTitle: '一碗苦茶，一份照应',
    address: '广州市荔湾区上下九步行街', lat: 23.118, lng: 113.244, sort: 8
  },
  {
    id: 9, title: '香云纱', category: '传统技艺', region: '佛山', isLocal: false,
    cover: 'images/covers/xiangyunsha.png', video: 'video/heritage.mp4', duration: '09:10',
    materialName: '香云纱面料', purchaseUrl: 'https://example.com/material/xiangyunsha',
    intro: '香云纱又称莨绸，用薯莨汁反复浸染，再以河泥覆盖、日晒。正面乌黑发亮，反面棕黄，穿在身上沙沙作响，是岭南特有的丝绸。',
    story: '顺德、南海一带的晒莨场，天不亮就要开工。工人把白绸浸入薯莨水，铺在草地上晒，再覆上河泥。阳光、河泥和汗水，一起把一块白绸变成香云纱。',
    storyTitle: '阳光和河泥染出的绸',
    address: '佛山市顺德区伦教街道', lat: 22.877, lng: 113.211, sort: 9
  },
  {
    id: 10, title: '端砚', category: '传统技艺', region: '肇庆', isLocal: false,
    cover: 'images/covers/duanyan.png', video: 'video/heritage.mp4', duration: '10:02',
    materialName: '端砚石料', purchaseUrl: 'https://example.com/material/duanyan',
    intro: '端砚产于肇庆端溪，石质细腻，发墨不损毫。砚工因石构图，利用石眼、冰纹、青花等天然纹理雕刻山水、云龙、花鸟。',
    story: '一方端砚从采石开始。坑洞深，石料难得，砚工要顺着石头的纹理下刀。好砚不喧哗，磨墨时只听见细微的沙沙声，像岭南的雨落在瓦上。',
    storyTitle: '石中墨海',
    address: '肇庆市端州区端州一路', lat: 23.047, lng: 112.485, sort: 10
  },
  {
    id: 11, title: '榄雕', category: '传统美术', region: '广州', isLocal: false,
    cover: 'images/covers/olive.png', video: 'video/heritage.mp4', duration: '08:20',
    materialName: '榄雕练习核', purchaseUrl: 'https://example.com/material/olive',
    intro: '榄雕以乌榄核为材，方寸之间刻出人物、舟船、花鸟。核小、纹细、刀利，是岭南微雕的代表。',
    story: '一只乌榄核只有拇指大小，师傅要在上面刻出《赤壁赋》的夜游。船、人、窗、月，都要在放大镜下完成。方寸乾坤，靠的是呼吸和耐心。',
    storyTitle: '方寸之间的夜游',
    address: '广州市海珠区黄埔古港', lat: 23.083, lng: 113.407, sort: 11
  },
  {
    id: 12, title: '玉雕', category: '传统美术', region: '广州', isLocal: false,
    cover: 'images/covers/jade.png', video: 'video/heritage.mp4', duration: '09:55',
    materialName: '玉雕练习料', purchaseUrl: 'https://example.com/material/jade',
    intro: '广州玉雕以“南派”风格著称，擅长花鸟、人物、玉镯和挂件。玉雕师讲究因材施艺，用俏色把玉料中的颜色变成花瓣、羽毛或水波。',
    story: '一块玉料有裂、有棉、有色。师傅先看，再想，最后才下刀。把瑕疵变成风景，是玉雕最见功力的地方。',
    storyTitle: '把瑕疵变成风景',
    address: '广州市荔湾区华林玉器街', lat: 23.120, lng: 113.247, sort: 12
  },
  {
    id: 13, title: '灰塑', category: '建筑遗产', region: '广州', isLocal: true,
    cover: 'images/covers/huusu.png', video: 'video/heritage.mp4', duration: '11:40',
    materialName: '', purchaseUrl: '',
    intro: '灰塑是岭南建筑屋脊、山墙上的立体装饰，用石灰、稻草、纸筋塑形，再上色。陈家祠的灰塑层层叠叠，人物、花鸟、博古一应俱全。',
    story: '陈家祠的屋脊上，有一座露天的“戏台”。工匠用灰塑做出人物、亭台、花木，经历风雨仍然色彩鲜明。抬头看屋脊，就像看一出停在半空的粤剧。',
    storyTitle: '屋脊上的戏',
    address: '广州市荔湾区中山七路恩龙里34号', lat: 23.129, lng: 113.246, sort: 13
  },
  {
    id: 14, title: '开平碉楼', category: '建筑遗产', region: '江门', isLocal: true,
    cover: 'images/covers/diaolou.png', video: 'video/heritage.mp4', duration: '10:30',
    materialName: '', purchaseUrl: '',
    intro: '开平碉楼与村落是侨乡建筑的代表。碉楼集防卫、居住、防洪于一体，中西合璧的柱廊、拱券、山花，散落在稻田和竹林之间。',
    story: '清末民初，开平人下南洋谋生，寄钱回乡建楼。罗马柱、哥特窗、岭南灰雕出现在同一座楼里。每一座碉楼，都是一封从远方寄回家的信。',
    storyTitle: '一封从远方寄回家的信',
    address: '江门市开平市塘口镇', lat: 22.375, lng: 112.583, sort: 14
  },
  {
    id: 15, title: '潮州古城', category: '建筑遗产', region: '潮州', isLocal: true,
    cover: 'images/covers/chaozhou.png', video: 'video/heritage.mp4', duration: '12:10',
    materialName: '', purchaseUrl: '',
    intro: '潮州古城以牌坊街为中轴，保留大量明清街巷、祠堂、骑楼和古井。木雕、石雕、嵌瓷、潮绣在建筑细节里彼此呼应。',
    story: '穿过牌坊街，抬头是石牌坊，低头是青石板。巷子深处有人泡工夫茶，有人敲木雕。古城不是一座博物馆，它还在过日子。',
    storyTitle: '牌坊下的日子',
    address: '潮州市湘桥区牌坊街', lat: 23.657, lng: 116.622, sort: 15
  },
  {
    id: 16, title: '潮州工夫茶', category: '民俗', region: '潮州', isLocal: false,
    cover: 'images/covers/chaozhou.png', video: 'video/heritage.mp4', duration: '08:35',
    materialName: '潮州工夫茶茶包', purchaseUrl: 'https://example.com/material/gongfucha',
    intro: '潮州工夫茶以乌龙茶为主，讲究小壶、小杯、沸水高冲。关公巡城、韩信点兵，一泡三杯，茶汤浓而不涩，是潮州人待客的日常礼数。',
    story: '潮州人说“茶三酒四”，一泡茶刚好三杯。炉火、茶壶、茶杯摆开，主人先烫杯，再高冲低斟。茶不必多，话可以慢慢说；一泡茶喝完，客人也该起身了。',
    storyTitle: '三只杯子里的人情',
    address: '潮州市湘桥区牌坊街', lat: 23.658, lng: 116.623, sort: 16
  },
  {
    id: 17, title: '潮绣', category: '传统技艺', region: '潮州', isLocal: false,
    cover: 'images/covers/chaozhou.png', video: 'video/heritage.mp4', duration: '10:12',
    materialName: '潮绣入门材料包', purchaseUrl: 'https://example.com/material/chaoxiu',
    intro: '潮绣与广绣合称粤绣，以垫高绣、金银线绣见长。龙凤、麒麟、博古纹样在绣面上凸起，远看有浮雕感，常用于庙堂、戏服和婚嫁用品。',
    story: '潮绣师傅先在绣面上垫一层棉，再用金线盘出龙鳞。针脚要密，线要亮，龙头才有神。一件嫁衣上的龙凤，往往要绣上几个月。',
    storyTitle: '金线盘出的龙凤',
    address: '潮州市湘桥区太平路', lat: 23.656, lng: 116.621, sort: 17
  },
  {
    id: 18, title: '新会陈皮', category: '民俗', region: '江门', isLocal: true,
    cover: 'images/covers/liangcha.png', video: 'video/heritage.mp4', duration: '07:20',
    materialName: '新会陈皮茶包', purchaseUrl: 'https://example.com/material/chenpi',
    intro: '新会陈皮以茶枝柑果皮为原料，经晒干、陈化而成。年份越久，香气越沉，入茶、入膳、入药皆宜，是侨乡人家灶台边的常备之物。',
    story: '每年冬至前后，新会人开柑、剥皮、翻皮、晒皮。果皮在骑楼底下摊开，晒足太阳，再收进铁罐里慢慢陈化。一罐老陈皮，常常是母亲留给女儿的嫁妆。',
    storyTitle: '一罐会变香的果皮',
    address: '江门市新会区会城街道', lat: 22.458, lng: 113.032, sort: 18
  },
  {
    id: 19, title: '莞香制作技艺', category: '传统技艺', region: '东莞', isLocal: false,
    cover: 'images/covers/woodcarving.png', video: 'video/heritage.mp4', duration: '09:18',
    materialName: '莞香香材', purchaseUrl: 'https://example.com/material/guanxiang',
    intro: '莞香又名女儿香，以东莞莞香树结香为材。采香、理香、窨香、制香，香气清甜带凉，是岭南香文化的重要一支。',
    story: '莞香树要长到一定年份才可能结香。香农循着树身的伤口找香，取香后还要阴干、理香。一块好香不急着烧，先放在匣里，让时间把气味收住。',
    storyTitle: '时间收住的香气',
    address: '东莞市大岭山镇', lat: 22.903, lng: 113.842, sort: 19
  },
  {
    id: 20, title: '佛山木版年画', category: '传统美术', region: '佛山', isLocal: true,
    cover: 'images/covers/huusu.png', video: 'video/heritage.mp4', duration: '08:48',
    materialName: '佛山木版年画拓印包', purchaseUrl: 'https://example.com/material/nianhua',
    intro: '佛山木版年画以红、绿、黄、黑等色套印，门神、财神、戏曲故事是常见题材。线条粗犷，色彩浓烈，贴在门上就是一年的好意头。',
    story: '年画铺在腊月最忙。师傅把刻好的木版放平，刷墨、铺纸、拓印，一张门神要套好几版颜色。红脸、金甲、怒目，贴上门，年就算到了。',
    storyTitle: '贴在门上的年',
    address: '佛山市禅城区普君北路', lat: 23.028, lng: 113.118, sort: 20
  }
];

export const SEED_BANNERS: Banner[] = [
  { id: 1, title: '粤遗', subtitle: '广东非遗数字地图', line: '看见岭南，触摸非遗', cover: 'images/banners/b1.png', heritageId: 1 },
  { id: 2, title: '一针一世界', subtitle: '广绣的千丝万缕', line: '针脚之间，是岭南的耐心', cover: 'images/banners/b2.png', heritageId: 2 },
  { id: 3, title: '狮王醒', subtitle: '佛山醒狮与狮头扎作', line: '鼓点一响，南狮起势', cover: 'images/banners/b3.png', heritageId: 3 },
  { id: 4, title: '屋脊上的戏', subtitle: '陈家祠灰塑', line: '抬头，看见一出好戏', cover: 'images/banners/b4.png', heritageId: 13 },
  { id: 5, title: '侨乡旧梦', subtitle: '开平碉楼与村落', line: '一座楼，一段远行', cover: 'images/banners/b5.png', heritageId: 14 }
];

export const SEED_WORKSHOPS: Workshop[] = [
  {
    id: 1, name: '广彩瓷艺工坊', heritageId: 1, cover: 'images/workshops/w1.png',
    address: '广州市荔湾区恩宁路99号永庆坊', intro: '藏在骑楼里的广彩体验空间，可以看画师勾线填彩，也可以亲手画一只小瓷杯。',
    lat: 23.116, lng: 113.238,
    contactName: '广彩工坊老师', phoneMasked: '020****0001', online: '小红书 / 抖音「广彩体验」；公众号「广府非遗」'
  },
  {
    id: 2, name: '广绣传承工坊', heritageId: 2, cover: 'images/workshops/w2.png',
    address: '广州市荔湾区中山七路恩龙里34号', intro: '靠近陈家祠的广绣工作室，展示广绣针法、绣绷和当代绣品。',
    lat: 23.129, lng: 113.246,
    contactName: '广绣工坊老师', phoneMasked: '020****0002', online: '公众号「广绣」；小红书「广绣体验」'
  },
  {
    id: 3, name: '潮州木雕艺术馆', heritageId: 3, cover: 'images/workshops/w3.png',
    address: '潮州市湘桥区太平路牌坊街', intro: '一座老宅里的木雕馆，金漆通雕在灯光下层层透亮。',
    lat: 23.657, lng: 116.622,
    contactName: '木雕馆老师', phoneMasked: '076****0003', online: '公众号 / 小红书「潮州木雕」'
  },
  {
    id: 4, name: '佛山狮头扎作工坊', heritageId: 4, cover: 'images/workshops/w4.png',
    address: '佛山市禅城区祖庙路21号', intro: '从竹篾扎架到狮头上色，老师傅在这里做了一辈子狮头。',
    lat: 23.026, lng: 113.112,
    contactName: '狮头工坊老师', phoneMasked: '075****0004', online: '微博 @佛山狮头；小红书「佛山狮头」'
  },
  {
    id: 5, name: '香云纱晒莨工坊', heritageId: 9, cover: 'images/workshops/w1.png',
    address: '佛山市顺德区伦教街道', intro: '河边草地上的晒莨场，可以看薯莨浸染和河泥覆盖的全过程。',
    lat: 22.877, lng: 113.211,
    contactName: '晒莨场老师', phoneMasked: '075****0005', online: '抖音 / 小红书「香云纱」；公众号「香云纱」'
  },
  {
    id: 6, name: '端砚砚坊', heritageId: 10, cover: 'images/workshops/w2.png',
    address: '肇庆市端州区端州一路', intro: '一方端砚从选石、开璞到雕刻、打磨，在这里可以看完整工序。',
    lat: 23.047, lng: 112.485,
    contactName: '砚坊老师', phoneMasked: '075****0006', online: '抖音 / 视频号「端砚」；公众号「端砚文化」'
  },
  {
    id: 7, name: '潮州工夫茶舍', heritageId: 16, cover: 'images/workshops/w3.png',
    address: '潮州市湘桥区牌坊街', intro: '骑楼下的工夫茶舍，三只杯、一把小壶，可以坐下来慢慢喝一泡。',
    lat: 23.658, lng: 116.623,
    contactName: '茶舍老师', phoneMasked: '076****0007', online: '公众号「工夫茶文化」；抖音「工夫茶」'
  },
  {
    id: 8, name: '佛山年画作坊', heritageId: 20, cover: 'images/workshops/w4.png',
    address: '佛山市禅城区普君北路', intro: '老铺里保留着手工拓印的木版，腊月前可以体验套色年画。',
    lat: 23.028, lng: 113.118,
    contactName: '年画作坊老师', phoneMasked: '075****0008', online: '抖音 / 小红书「佛山木版年画」'
  }
];

export const SEED_PLACES: MapPlace[] = [
  { id: 1, name: '永庆坊', category: '附近景点', address: '广州市荔湾区恩宁路99号', lat: 23.116, lng: 113.238, description: '骑楼、麻石街与非遗工坊交织的旧城更新街区。', heritageId: 1 },
  { id: 2, name: '陈家祠', category: '附近景点', address: '广州市荔湾区中山七路恩龙里34号', lat: 23.129, lng: 113.246, description: '岭南建筑装饰艺术的集大成者，灰塑、木雕、石雕、陶塑满目。', heritageId: 13 },
  { id: 3, name: '广州塔', category: '附近景点', address: '广州市海珠区阅江西路222号', lat: 23.106, lng: 113.324, description: '珠江边的城市地标，夜景与江风都值得一看。', heritageId: 0 },
  { id: 4, name: '沙面', category: '附近景点', address: '广州市荔湾区沙面南街', lat: 23.108, lng: 113.244, description: '珠江白鹅潭畔的欧陆建筑群，适合慢慢走。', heritageId: 0 },
  { id: 5, name: '佛山祖庙', category: '附近景点', address: '佛山市禅城区祖庙路21号', lat: 23.025, lng: 113.110, description: '醒狮、粤剧、木雕与灰塑在同一片屋檐下。', heritageId: 5 },
  { id: 6, name: '南风古灶', category: '游玩', address: '佛山市禅城区石湾镇高庙路6号', lat: 23.004, lng: 113.087, description: '五百年窑火不断的龙窑，可以看陶艺、玩陶泥。', heritageId: 1 },
  { id: 7, name: '潮州牌坊街', category: '游玩', address: '潮州市湘桥区太平路', lat: 23.657, lng: 116.622, description: '牌坊、骑楼、工夫茶和木雕铺子挤在一条街上。', heritageId: 15 },
  { id: 8, name: '开平碉楼文化旅游区', category: '游玩', address: '江门市开平市塘口镇', lat: 22.375, lng: 112.583, description: '稻田里的中西合璧碉楼群，侨乡记忆的坐标。', heritageId: 14 },
  { id: 9, name: '陶陶居', category: '食宿', address: '广州市荔湾区第十甫路20号', lat: 23.117, lng: 113.243, description: '老字号茶楼，一盅两件，听一段粤曲。', heritageId: 0 },
  { id: 10, name: '广州南站', category: '交通', address: '广州市番禺区石壁街道', lat: 22.988, lng: 113.269, description: '高铁枢纽，去潮州、佛山、开平都方便。', heritageId: 0 },
  { id: 11, name: '伦教晒莨场', category: '游玩', address: '佛山市顺德区伦教街道', lat: 22.877, lng: 113.211, description: '香云纱晒莨场，晴天可以看到草地晒绸和河泥染整。', heritageId: 9 },
  { id: 12, name: '端砚博物馆', category: '游玩', address: '肇庆市端州区端州一路', lat: 23.047, lng: 112.485, description: '看端砚石坑、砚谱和历代砚台，适合慢慢逛。', heritageId: 10 },
  { id: 13, name: '潮州工夫茶博物院', category: '游玩', address: '潮州市湘桥区牌坊街', lat: 23.658, lng: 116.623, description: '一座专门讲工夫茶器、茶俗和茶事的院子。', heritageId: 16 },
  { id: 14, name: '新会陈皮村', category: '食宿', address: '江门市新会区会城街道', lat: 22.458, lng: 113.032, description: '陈皮铺、柑园和侨乡骑楼集中，可以喝一壶老陈皮。', heritageId: 18 }
];

export const SEED_GROUPS: ChatGroup[] = [
  { id: 1, name: '广彩研习组', type: '自建组', cover: 'images/avatars/a1.png', memberCount: 28, lastMessage: '明天下午一起画瓷杯？', lastTime: '10:24' },
  { id: 2, name: '永庆坊非遗群', type: '景区群聊', cover: 'images/avatars/a2.png', memberCount: 136, lastMessage: '今晚有醒狮表演，七点半开始。', lastTime: '09:48' },
  { id: 3, name: '潮州木雕交流', type: '自建组', cover: 'images/avatars/a3.png', memberCount: 19, lastMessage: '金漆的厚度要再试一次。', lastTime: '昨天' }
];

export const SEED_CHAT_MESSAGES: ChatMessage[] = [
  { id: 1, groupId: 1, userName: '陈伯', avatar: 'images/avatars/a1.png', content: '今天在永庆坊看了广彩，画师的手真稳。', createdAt: 1764810000000, isMine: false },
  { id: 2, groupId: 1, userName: '林小姐', avatar: 'images/avatars/a2.png', content: '我小时候家里也有一只广彩盘。', createdAt: 1764810300000, isMine: false },
  { id: 3, groupId: 1, userName: '我', avatar: 'images/avatars/a1.png', content: '明天下午一起画瓷杯？', createdAt: 1764810600000, isMine: true },
  { id: 4, groupId: 2, userName: '景区小粤', avatar: 'images/avatars/a3.png', content: '今晚有醒狮表演，七点半开始。', createdAt: 1764806400000, isMine: false },
  { id: 5, groupId: 2, userName: '阿粤', avatar: 'images/avatars/a3.png', content: '收到，我带爸妈一起去看。', createdAt: 1764806700000, isMine: false },
  { id: 6, groupId: 3, userName: '木雕阿明', avatar: 'images/avatars/a2.png', content: '金漆的厚度要再试一次。', createdAt: 1764720000000, isMine: false }
];

export const SEED_COMMENTS: CommentItem[] = [
  { id: 1, heritageId: 1, userName: '陈伯', avatar: 'images/avatars/a1.png', content: '小时候家里有一只广彩盘，原来要画这么多层。', createdAt: 1764806400000 },
  { id: 2, heritageId: 1, userName: '林小姐', avatar: 'images/avatars/a2.png', content: '视频里的描金步骤很震撼。', createdAt: 1764810000000 },
  { id: 3, heritageId: 2, userName: '阿粤', avatar: 'images/avatars/a3.png', content: '广绣的荔枝好有光泽，想试试入门绣绷。', createdAt: 1764813600000 },
  { id: 4, heritageId: 3, userName: '木雕阿明', avatar: 'images/avatars/a2.png', content: '潮州木雕的金漆通雕，现场看更有层次。', createdAt: 1764817200000 },
  { id: 5, heritageId: 13, userName: '陈伯', avatar: 'images/avatars/a1.png', content: '陈家祠屋脊上的灰塑，每次抬头都能看到新细节。', createdAt: 1764820800000 }
];

export const SEED_CHECKINS: CheckInRecord[] = [
  {
    id: 1, poiName: '广彩瓷艺工坊', photo: 'images/checkin_demo.png',
    caption: '今天在永庆坊画了一只小瓷杯。', address: '广州市荔湾区恩宁路99号',
    lat: 23.116, lng: 113.238, createdAt: 1764811200000, isMine: false
  },
  {
    id: 2, poiName: '陈家祠', photo: 'images/covers/huusu.png',
    caption: '屋脊上的灰塑，值得抬头看很久。', address: '广州市荔湾区中山七路恩龙里34号',
    lat: 23.129, lng: 113.246, createdAt: 1764814800000, isMine: false
  }
];

export const SEED_COURSES: Course[] = [
  {
    id: 1, heritageId: 1, title: '广彩瓷入门课', subtitle: '从白瓷胎到描金完成',
    cover: 'images/covers/guangcai.png', lecturer: '陈师傅', level: '入门',
    lessonCount: 4, totalMinutes: 12,
    intro: '跟着广彩画师从白瓷胎开始，认识勾线、填色、描金和入炉四道工序。课程为公益公开课，不报名、不考试、不发证。'
  },
  {
    id: 2, heritageId: 2, title: '广绣针法入门', subtitle: '劈线、起针与荔枝绣',
    cover: 'images/covers/guangxiu.png', lecturer: '林老师', level: '入门',
    lessonCount: 4, totalMinutes: 10,
    intro: '从一根丝线劈成细绒开始，认识广绣的针法、光泽和荔枝题材。适合第一次接触广绣的人。'
  },
  {
    id: 3, heritageId: 6, title: '粤剧身段入门', subtitle: '水袖、台步与亮相',
    cover: 'images/covers/yueju.png', lecturer: '梁老师', level: '入门',
    lessonCount: 4, totalMinutes: 13,
    intro: '从站姿、台步和水袖开始，理解粤剧身段里的分寸。课程只做公益普及，不设考核。'
  },
  {
    id: 4, heritageId: 9, title: '香云纱染整入门', subtitle: '薯莨、河泥与日晒',
    cover: 'images/covers/xiangyunsha.png', lecturer: '周师傅', level: '入门',
    lessonCount: 4, totalMinutes: 12,
    intro: '从一块白绸开始，认识薯莨浸染、河泥覆盖和日晒三道关键工序。课程为公益公开课，不报名、不考试。'
  },
  {
    id: 5, heritageId: 16, title: '潮州工夫茶入门', subtitle: '小壶、三杯与高冲低斟',
    cover: 'images/covers/chaozhou.png', lecturer: '陈老师', level: '入门',
    lessonCount: 4, totalMinutes: 9,
    intro: '认识工夫茶的器、水、火和礼，学会关公巡城、韩信点兵。课程只做公益普及，不设考核。'
  }
];

export const SEED_COURSE_LESSONS: CourseLesson[] = [
  { id: 1, courseId: 1, title: '广彩是什么', video: 'video/heritage.mp4', startSec: 0, endSec: 180, duration: '03:00', sort: 1 },
  { id: 2, courseId: 1, title: '白瓷胎与勾线', video: 'video/heritage.mp4', startSec: 180, endSec: 360, duration: '03:00', sort: 2 },
  { id: 3, courseId: 1, title: '填色与描金', video: 'video/heritage.mp4', startSec: 360, endSec: 540, duration: '03:00', sort: 3 },
  { id: 4, courseId: 1, title: '入炉与成品', video: 'video/heritage.mp4', startSec: 540, endSec: 750, duration: '03:30', sort: 4 },
  { id: 5, courseId: 2, title: '一根丝线劈成绒', video: 'video/heritage.mp4', startSec: 0, endSec: 150, duration: '02:30', sort: 1 },
  { id: 6, courseId: 2, title: '起针与平绣', video: 'video/heritage.mp4', startSec: 150, endSec: 300, duration: '02:30', sort: 2 },
  { id: 7, courseId: 2, title: '荔枝的光泽', video: 'video/heritage.mp4', startSec: 300, endSec: 450, duration: '02:30', sort: 3 },
  { id: 8, courseId: 2, title: '收针与装裱', video: 'video/heritage.mp4', startSec: 450, endSec: 618, duration: '02:48', sort: 4 },
  { id: 9, courseId: 3, title: '粤剧的站与坐', video: 'video/heritage.mp4', startSec: 0, endSec: 200, duration: '03:20', sort: 1 },
  { id: 10, courseId: 3, title: '台步与圆场', video: 'video/heritage.mp4', startSec: 200, endSec: 400, duration: '03:20', sort: 2 },
  { id: 11, courseId: 3, title: '水袖的收放', video: 'video/heritage.mp4', startSec: 400, endSec: 600, duration: '03:20', sort: 3 },
  { id: 12, courseId: 3, title: '亮相与谢幕', video: 'video/heritage.mp4', startSec: 600, endSec: 800, duration: '03:20', sort: 4 },
  { id: 13, courseId: 4, title: '白绸与薯莨', video: 'video/heritage.mp4', startSec: 0, endSec: 180, duration: '03:00', sort: 1 },
  { id: 14, courseId: 4, title: '反复浸染', video: 'video/heritage.mp4', startSec: 180, endSec: 360, duration: '03:00', sort: 2 },
  { id: 15, courseId: 4, title: '河泥覆盖', video: 'video/heritage.mp4', startSec: 360, endSec: 540, duration: '03:00', sort: 3 },
  { id: 16, courseId: 4, title: '日晒与成品', video: 'video/heritage.mp4', startSec: 540, endSec: 720, duration: '03:00', sort: 4 },
  { id: 17, courseId: 5, title: '器与三杯', video: 'video/heritage.mp4', startSec: 0, endSec: 135, duration: '02:15', sort: 1 },
  { id: 18, courseId: 5, title: '高冲低斟', video: 'video/heritage.mp4', startSec: 135, endSec: 270, duration: '02:15', sort: 2 },
  { id: 19, courseId: 5, title: '关公巡城', video: 'video/heritage.mp4', startSec: 270, endSec: 405, duration: '02:15', sort: 3 },
  { id: 20, courseId: 5, title: '韩信点兵', video: 'video/heritage.mp4', startSec: 405, endSec: 540, duration: '02:15', sort: 4 }
];

export const SEED_EVENTS: HeritageEvent[] = [
  {
    id: 1, heritageId: 1, title: '冬至非遗市集', category: '民俗',
    cover: 'images/covers/xiangyunsha.png',
    startDate: '2026-12-20', endDate: '2026-12-22', timeType: '一次性',
    recurrenceText: '冬至前后',
    address: '广州市荔湾区永庆坊', lat: 23.116, lng: 113.238,
    organizer: '永庆坊非遗工作站',
    booking: '免费入场，部分手作体验需现场预约',
    description: '冬至前后，永庆坊把广彩、广绣、香云纱和岭南小吃摆进骑楼街巷。白天看手艺，傍晚听粤曲，是今年最后一场非遗市集。'
  },
  {
    id: 2, heritageId: 14, title: '广府庙会', category: '民俗',
    cover: 'images/covers/guangcai.png',
    startDate: '2027-02-20', endDate: '2027-02-26', timeType: '每年固定',
    recurrenceText: '每年农历正月十五前后',
    address: '广州市越秀区北京路步行街', lat: 23.125, lng: 113.27,
    organizer: '广府庙会组委会',
    booking: '免费入场，巡游和体验课需提前预约',
    description: '广府庙会集合醒狮、粤剧、广彩、广绣和岭南小吃。城隍庙前有民俗巡游，北京路沿线设非遗摊档，是广州开年最热闹的非遗场景。'
  },
  {
    id: 3, heritageId: 13, title: '佛山秋色巡游', category: '民俗',
    cover: 'images/covers/awakeninglion.png',
    startDate: '2027-11-01', endDate: '2027-11-03', timeType: '每年固定',
    recurrenceText: '每年秋收后',
    address: '佛山市禅城区祖庙路', lat: 23.028, lng: 113.12,
    organizer: '佛山秋色巡游组委会',
    booking: '免费观看，巡游沿线分时段管控',
    description: '佛山秋色是秋收后的民间巡游，色梗、飘色、醒狮、十番和锣鼓走街过巷。队伍从祖庙出发，沿途展示佛山扎作和民间音乐。'
  },
  {
    id: 4, heritageId: 3, title: '潮州青龙庙会', category: '民俗',
    cover: 'images/covers/woodcarving.png',
    startDate: '2027-03-10', endDate: '2027-03-12', timeType: '每年固定',
    recurrenceText: '每年农历正月下旬',
    address: '潮州市湘桥区青龙古庙', lat: 23.66, lng: 116.62,
    organizer: '潮州青龙古庙理事会',
    booking: '免费参与，建议错峰前往',
    description: '青龙庙会是潮州最具代表性的民俗活动之一，巡游队伍穿行古城，潮州木雕、潮绣、大锣鼓和工夫茶在同一场域集中出现。'
  },
  {
    id: 5, heritageId: 9, title: '香云纱晒莨体验', category: '体验',
    cover: 'images/covers/xiangyunsha.png',
    startDate: '2027-05-15', endDate: '2027-05-16', timeType: '周末两场',
    recurrenceText: '晴天才开晒',
    address: '佛山市顺德区伦教街道', lat: 22.877, lng: 113.211,
    organizer: '伦教香云纱晒莨工坊',
    booking: '体验课需提前预约，遇雨改期',
    description: '跟着晒莨师傅把白绸浸入薯莨水，再铺到草地上晒。晴天可以看完整流程，雨天则改为室内讲解。'
  },
  {
    id: 6, heritageId: 10, title: '端砚砚文化节', category: '展览',
    cover: 'images/covers/duanyan.png',
    startDate: '2027-06-08', endDate: '2027-06-12', timeType: '一次性',
    recurrenceText: '每年文化和自然遗产日前后',
    address: '肇庆市端州区端砚博物馆', lat: 23.047, lng: 112.485,
    organizer: '肇庆端砚协会',
    booking: '免费入场，拓印体验现场排队',
    description: '端砚石坑标本、历代砚台和砚工现场雕刻集中展出，可以亲手拓一张砚谱。'
  },
  {
    id: 7, heritageId: 16, title: '潮州工夫茶会', category: '茶会',
    cover: 'images/covers/chaozhou.png',
    startDate: '2027-04-18', endDate: '2027-04-18', timeType: '下午场',
    recurrenceText: '每月第三个周日',
    address: '潮州市湘桥区牌坊街', lat: 23.658, lng: 116.623,
    organizer: '潮州工夫茶舍',
    booking: '免费参加，需提前登记',
    description: '三只杯、一把小壶，茶艺师带大家泡一泡凤凰单丛，讲潮州人待客的茶礼。'
  },
  {
    id: 8, heritageId: 17, title: '潮绣金线绣体验', category: '体验',
    cover: 'images/covers/chaozhou.png',
    startDate: '2027-07-10', endDate: '2027-07-11', timeType: '周末两天',
    recurrenceText: '暑期专场',
    address: '潮州市湘桥区太平路', lat: 23.656, lng: 116.621,
    organizer: '潮绣传承工坊',
    booking: '材料包需现场购买，体验免费',
    description: '从垫高绣开始，用金线盘一小片龙鳞。作品可以带走，适合第一次接触潮绣的人。'
  }
];

export const SEED_USERS: UserProfile[] = [
  { id: 1, phone: '13800138000', nickname: '陈伯', avatar: 'images/avatars/a1.png' },
  { id: 2, phone: '13900139000', nickname: '林小姐', avatar: 'images/avatars/a2.png' },
  { id: 3, phone: '13700137000', nickname: '阿粤', avatar: 'images/avatars/a3.png' }
];
