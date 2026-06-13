export interface Food {
  id: number
  name: string
  category: string
  description: string
  detail: string
  shop: string
  shopName: string
  shopAddress: string
  address: string
  businessHours: string
  avgPrice: string
  rating: number
  images: string[]
  recommend: string[]
  latitude: number
  longitude: number
  isHot: boolean
}

export const foodCategories: string[] = ['全部', '火锅', '卤味', '早点', '主食', '小吃', '甜品', '粥品']
