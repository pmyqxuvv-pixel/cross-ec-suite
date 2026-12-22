<template>
  <div v-loading="loading" class="app-container website-manager">
    <header class="website-manager__header">
      <div>
        <h1>官网内容</h1>
        <div v-if="revision !== null" class="website-manager__status">
          <el-tag size="small" :type="statusType">{{ statusText }}</el-tag>
          <span v-if="publishedAt">上次发布 {{ parseTime(publishedAt) }}</span>
          <span v-if="dirty">有尚未保存的修改</span>
        </div>
      </div>
      <div class="website-manager__actions">
        <router-link class="el-button el-button--default el-button--small" to="/" target="_blank" rel="noopener">
          <i class="el-icon-top-right" aria-hidden="true" /> 查看线上官网
        </router-link>
        <el-button :disabled="loading || !!busy" size="small" icon="el-icon-refresh" @click="reload">重新加载</el-button>
        <el-button
          v-if="canEdit && revision !== null"
          size="small"
          type="primary"
          plain
          :loading="busy === 'save'"
          :disabled="loading || !!busy || !dirty"
          @click="save"
        >保存草稿</el-button>
        <el-button
          v-if="canPublish && revision !== null"
          size="small"
          type="primary"
          :loading="busy === 'publish'"
          :disabled="loading || !!busy || dirty || !hasUnpublishedChanges"
          @click="publish"
        >发布到官网</el-button>
      </div>
    </header>

    <el-alert
      v-if="loadFailed"
      type="error"
      title="无法加载官网内容，请检查权限或服务连接后重新加载。"
      :closable="false"
      show-icon
    />

    <el-form
      v-if="revision !== null"
      ref="contentForm"
      :model="content"
      :disabled="readOnly"
      :validate-on-rule-change="false"
      label-position="top"
      size="small"
    >
      <el-tabs v-model="activeTab">
        <el-tab-pane v-for="section in sections" :key="section.key" :name="section.key" :label="section.label">
          <template v-if="section.itemLabel">
            <div v-if="canEdit" class="website-manager__list-toolbar">
              <el-button
                size="small"
                plain
                type="primary"
                icon="el-icon-plus"
                :disabled="readOnly || content[section.key].length >= section.max"
                @click="addItem(section)"
              >添加{{ section.itemLabel }}</el-button>
            </div>
            <p v-if="content[section.key].length === 0" class="website-manager__empty">暂无{{ section.itemLabel }}</p>
            <el-card
              v-for="(item, index) in content[section.key]"
              :key="index"
              shadow="never"
              class="website-manager__item"
            >
              <div slot="header" class="website-manager__item-header">
                <h2>{{ item.title || item.question || '新' + section.itemLabel }}</h2>
                <div v-if="canEdit" class="website-manager__item-actions">
                  <el-button
                    size="mini"
                    type="text"
                    icon="el-icon-top"
                    :disabled="readOnly || index === 0"
                    @click="moveItem(section.key, index, -1)"
                  >上移</el-button>
                  <el-button
                    size="mini"
                    type="text"
                    icon="el-icon-bottom"
                    :disabled="readOnly || index === content[section.key].length - 1"
                    @click="moveItem(section.key, index, 1)"
                  >下移</el-button>
                  <el-button
                    size="mini"
                    type="text"
                    icon="el-icon-delete"
                    :disabled="readOnly || content[section.key].length <= (section.min || 0)"
                    @click="removeItem(section.key, index)"
                  >删除</el-button>
                </div>
              </div>
              <section-fields
                :fields="section.fields"
                :value="item"
                :prefix="section.key + '.' + index + '.'"
                :disabled="readOnly"
                @change="setField(item, $event)"
              />
            </el-card>
          </template>
          <section-fields
            v-else
            :fields="section.fields"
            :value="section.key === 'site' ? content : content[section.key]"
            :prefix="section.key === 'site' ? '' : section.key + '.'"
            :disabled="readOnly"
            @change="setField(section.key === 'site' ? content : content[section.key], $event)"
          />
        </el-tab-pane>
      </el-tabs>
    </el-form>
  </div>
</template>

<script>
import { getWebsiteDraft, saveWebsiteDraft, publishWebsiteDraft } from '@/api/website/content'
import SectionFields from './SectionFields'

const sections = [
  {
    key: 'site', label: '公司与搜索', fields: [
      { key: 'siteName', label: '网站名称', required: true, max: 80 },
      { key: 'tagline', label: '品牌标语', max: 160 },
      { key: 'seoTitle', label: '搜索标题', max: 100 },
      { key: 'seoDescription', label: '搜索摘要', max: 320 },
      { key: 'logo', label: '公司标志', kind: 'image', wide: true },
      { key: 'footerText', label: '页脚说明', max: 200, wide: true }
    ]
  },
  {
    key: 'hero', label: '首页轮播', itemLabel: '轮播图', min: 1, max: 8, fields: [
      { key: 'title', label: '轮播标题', required: true, max: 100 },
      { key: 'subtitle', label: '轮播说明', kind: 'textarea', max: 320, wide: true },
      { key: 'image', label: '轮播背景', kind: 'image', wide: true }
    ]
  },
  {
    key: 'about', label: '公司简介', fields: [
      { key: 'title', label: '简介标题', required: true, max: 100 },
      { key: 'description', label: '简介正文', required: true, kind: 'textarea', max: 4000, wide: true },
      { key: 'image', label: '简介图片', kind: 'image', wide: true }
    ]
  },
  {
    key: 'services', label: '业务服务', itemLabel: '服务', max: 16, fields: [
      { key: 'title', label: '服务名称', required: true, max: 100 },
      { key: 'summary', label: '服务摘要', required: true, max: 400, wide: true },
      { key: 'description', label: '服务详情', kind: 'textarea', max: 4000, wide: true },
      { key: 'image', label: '服务图片', kind: 'image', wide: true }
    ]
  },
  {
    key: 'faqs', label: '常见问题', itemLabel: '问题', max: 30, fields: [
      { key: 'question', label: '问题', required: true, max: 180, wide: true },
      { key: 'answer', label: '答案', required: true, kind: 'textarea', max: 2000, wide: true }
    ]
  },
  {
    key: 'contact', label: '联系方式', fields: [
      { key: 'phone', label: '公开电话', max: 80 },
      { key: 'email', label: '公开邮箱', kind: 'email', max: 160 },
      { key: 'address', label: '公开地址', max: 300, wide: true },
      { key: 'wechat', label: '微信号', max: 120 },
      { key: 'qrImage', label: '微信二维码', kind: 'image', wide: true }
    ]
  }
]

function fieldValues(fields, source = {}) {
  const result = {}
  fields.forEach(field => {
    const value = source && source[field.key]
    result[field.key] = typeof value === 'string' ? value : ''
  })
  return result
}

function normalizeContent(source = {}) {
  const content = fieldValues(sections[0].fields, source)
  sections.slice(1).forEach(section => {
    const value = source && source[section.key]
    content[section.key] = section.itemLabel
      ? (Array.isArray(value) ? value : []).map(item => fieldValues(section.fields, item))
      : fieldValues(section.fields, value)
  })
  return content
}

export default {
  name: 'WebsiteContent',
  components: { SectionFields },
  data() {
    return {
      sections,
      activeTab: 'site',
      content: normalizeContent(),
      savedContent: '',
      revision: null,
      publishedAt: null,
      hasUnpublishedChanges: false,
      loadFailed: false,
      loading: false,
      busy: ''
    }
  },
  computed: {
    canEdit() {
      return this.$auth.hasPermi('website:content:edit')
    },
    canPublish() {
      return this.$auth.hasPermi('website:content:publish')
    },
    readOnly() {
      return this.loading || !!this.busy || !this.canEdit
    },
    dirty() {
      return this.revision !== null && JSON.stringify(this.content) !== this.savedContent
    },
    statusText() {
      if (!this.publishedAt) return '尚未发布'
      return this.hasUnpublishedChanges ? '草稿待发布' : '已发布'
    },
    statusType() {
      return !this.publishedAt || this.hasUnpublishedChanges ? 'warning' : 'success'
    }
  },
  created() {
    this.load()
  },
  beforeRouteLeave(to, from, next) {
    if (this.busy) {
      next(false)
    } else if (this.dirty) {
      this.$modal.confirm('离开页面会丢失尚未保存的修改，确定离开？').then(() => next(), () => next(false))
    } else {
      next()
    }
  },
  methods: {
    async load() {
      this.loading = true
      this.loadFailed = false
      try {
        const { data } = await getWebsiteDraft()
        this.applyDraft(data)
      } catch (error) {
        this.loadFailed = true
      } finally {
        this.loading = false
      }
    },
    async reload() {
      if (this.loading || this.busy) return
      if (this.dirty) {
        try {
          await this.$modal.confirm('重新加载会丢失尚未保存的修改，确定重新加载？')
        } catch (error) {
          return
        }
      }
      await this.load()
    },
    applyDraft(draft) {
      this.content = normalizeContent(draft.content)
      this.savedContent = JSON.stringify(this.content)
      this.revision = draft.revision
      this.publishedAt = draft.publishedAt
      this.hasUnpublishedChanges = draft.hasUnpublishedChanges
      this.clearValidation()
    },
    clearValidation() {
      this.$nextTick(() => this.$refs.contentForm && this.$refs.contentForm.clearValidate())
    },
    setField(value, { key, text }) {
      value[key] = text
    },
    addItem(section) {
      this.content[section.key].push(fieldValues(section.fields))
    },
    moveItem(section, index, direction) {
      const items = this.content[section]
      const item = items.splice(index, 1)[0]
      items.splice(index + direction, 0, item)
      this.clearValidation()
    },
    removeItem(section, index) {
      this.content[section].splice(index, 1)
      this.clearValidation()
    },
    revealValidation(fields) {
      const key = Object.keys(fields || {})[0]
      if (key) this.activeTab = key.includes('.') ? key.split('.')[0] : 'site'
    },
    async save() {
      if (this.readOnly || !this.dirty) return
      if (!this.content.hero.length) {
        this.activeTab = 'hero'
        this.$modal.msgWarning('请至少添加一张首页轮播图')
        return
      }
      this.busy = 'save'
      try {
        const validation = await new Promise(resolve => this.$refs.contentForm.validate((valid, fields) => resolve({ valid, fields })))
        if (!validation.valid) {
          this.revealValidation(validation.fields)
          return
        }
        const { data } = await saveWebsiteDraft(this.revision, this.content)
        this.applyDraft(data)
        this.$modal.msgSuccess('草稿已保存')
      } catch (error) {
        // The request interceptor reports the reason and the local edits stay in the form.
      } finally {
        this.busy = ''
      }
    },
    async publish() {
      if (!this.canPublish || this.loading || this.busy || this.dirty || !this.hasUnpublishedChanges) return
      try {
        await this.$modal.confirm('发布后，访客将看到已保存的草稿内容。确定发布？')
      } catch (error) {
        return
      }
      this.busy = 'publish'
      try {
        const { data } = await publishWebsiteDraft(this.revision)
        this.applyDraft(data)
        this.$modal.msgSuccess('官网已更新')
      } catch (error) {
        // The request interceptor reports the reason. Reload only when the editor chooses to.
      } finally {
        this.busy = ''
      }
    }
  }
}
</script>

<style scoped>
.website-manager__header {
  display: flex;
  flex-wrap: wrap;
  align-items: flex-start;
  justify-content: space-between;
  gap: 12px 24px;
  margin-bottom: 18px;
}

.website-manager__header h1 {
  margin: 0 0 8px;
  color: #253549;
  font-size: 23px;
  line-height: 1.35;
}

.website-manager__status,
.website-manager__actions,
.website-manager__item-actions {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 8px;
}

.website-manager__status {
  color: #667487;
  font-size: 13px;
}

.website-manager__actions .el-button,
.website-manager__item-actions .el-button {
  margin-left: 0;
}

.website-manager__list-toolbar {
  margin: 4px 0 14px;
}

.website-manager__empty {
  margin: 24px 0;
  color: #667487;
}

.website-manager__item {
  margin: 0 0 14px;
}

.website-manager__item-header {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  justify-content: space-between;
  gap: 8px 16px;
}

.website-manager__item-header h2 {
  flex: 1 1 160px;
  margin: 0;
  overflow-wrap: anywhere;
  font-size: 15px;
  line-height: 1.4;
}
</style>
