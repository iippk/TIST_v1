export interface Article {
  id: number
  title: string
  category: string
  summary: string
  content: string
  coverImage: string
  author: string
  publishDate: string
  readCount: number
}

export const articleCategories: string[] = ['全部', '旅游攻略', '文化介绍', '交通指南', '住宿推荐']
