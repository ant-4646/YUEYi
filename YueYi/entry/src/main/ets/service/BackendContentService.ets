import { http } from '@kit.NetworkKit';
import { MapPlace } from '../model/Models';

export interface RawHeritage {
  id: number;
  title: string;
  category: string;
  region: string;
  cover: string;
  intro: string;
  materialName: string;
  purchaseUrl: string;
  address: string;
}

export interface RawEvent {
  id: number;
  title: string;
  category: string;
  startDate: string;
  endDate: string;
  address: string;
  cover: string;
  intro: string;
}

export interface RawCourse {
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

export class BackendContentService {
  static baseUrl: string = 'http://10.0.2.2:8000/api/v1';

  private static async getJson(path: string): Promise<string> {
    const request = http.createHttp();
    try {
      const response = await request.request(BackendContentService.baseUrl + path, {
        method: http.RequestMethod.GET,
        connectTimeout: 4000,
        readTimeout: 6000
      });
      if (response.responseCode < 200 || response.responseCode >= 300) {
        throw new Error('HTTP ' + response.responseCode.toString());
      }
      return typeof response.result === 'string' ? response.result : JSON.stringify(response.result);
    } finally {
      request.destroy();
    }
  }

  static async fetchHeritage(): Promise<RawHeritage[]> {
    const text = await BackendContentService.getJson('/heritage');
    return JSON.parse(text) as RawHeritage[];
  }

  static async fetchEvents(): Promise<RawEvent[]> {
    const text = await BackendContentService.getJson('/events');
    return JSON.parse(text) as RawEvent[];
  }

  static async fetchPlaces(): Promise<MapPlace[]> {
    const text = await BackendContentService.getJson('/places');
    return JSON.parse(text) as MapPlace[];
  }

  static async fetchCourses(): Promise<RawCourse[]> {
    const text = await BackendContentService.getJson('/courses');
    return JSON.parse(text) as RawCourse[];
  }
}
