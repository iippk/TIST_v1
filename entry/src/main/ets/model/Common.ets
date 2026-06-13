export interface FavoriteItem {
  id?: number
  userId: string
  itemType: string
  itemId: number
  itemName: string
  itemImage: string
  createTime: string
}

export interface User {
  id: string
  userName: string
  password: string
  nickName: string
  avatar: string
}

export interface WeatherInfo {
  temp: string
  description: string
  humidity: string
  windDir: string
  windSpeed: string
  icon: string
}

export interface BannerItem {
  id: number
  image: string
  title: string
  linkType: string
  linkId: number
}

export interface Comment {
  id?: number
  userId: string
  itemType: string
  itemId: number
  content: string
  nickName: string
  createTime: string
}

export interface NotificationItem {
  id?: number
  title: string
  content: string
  type: string
  isRead: boolean
  createTime: string
}
