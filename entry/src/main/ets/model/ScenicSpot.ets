export interface ScenicSpot {
  id: number
  name: string
  category: string
  area: string
  description: string
  detail: string
  address: string
  openTime: string
  ticketPrice: string
  rating: number
  images: string[]
  videoUrl: string
  latitude: number
  longitude: number
  isHot: boolean
}

export const scenicCategories: string[] = ['全部', '自然风光', '历史文化', '海岛度假', '城市公园', '文化场馆']

export const scenicAreas: string[] = ['全部', '金平区', '濠江区', '南澳县', '龙湖区', '潮阳区', '澄海区']
