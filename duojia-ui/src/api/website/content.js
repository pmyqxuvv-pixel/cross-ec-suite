import request from '@/utils/request'

const contentUrl = '/website/manage/content'

export function getWebsiteDraft() {
  return request({ url: contentUrl, method: 'get' })
}

export function saveWebsiteDraft(revision, content) {
  return request({ url: contentUrl, method: 'put', data: { revision, content } })
}

export function publishWebsiteDraft(revision) {
  return request({ url: contentUrl + '/publish', method: 'post', data: { revision } })
}
