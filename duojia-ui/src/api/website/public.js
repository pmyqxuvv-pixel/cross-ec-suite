import axios from 'axios'

export function getPublicWebsite() {
  return axios.get(`${process.env.VUE_APP_BASE_API}/website/public/content`, { timeout: 10000 })
    .then(({ data }) => {
      if (data.code !== 200) throw new Error(data.msg || '官网加载失败')
      return data.data || null
    })
}
