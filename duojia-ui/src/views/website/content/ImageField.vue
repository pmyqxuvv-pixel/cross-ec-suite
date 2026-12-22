<template>
  <div class="website-image-field">
    <div class="website-image-field__controls">
      <el-input
        :id="inputId"
        :value="value"
        :disabled="disabled"
        :maxlength="1024"
        placeholder="输入图片地址或上传图片"
        clearable
        @input="$emit('input', $event)"
      />
      <el-popover v-if="!disabled" v-model="uploadOpen" placement="bottom-end" width="240" trigger="click">
        <image-upload
          :key="uploadVersion"
          :value="''"
          :limit="1"
          :drag="false"
          :file-type="['jpg', 'jpeg', 'png', 'gif']"
          @input="acceptUpload"
        />
        <el-button slot="reference" size="small" icon="el-icon-upload2">上传图片</el-button>
      </el-popover>
    </div>
    <img v-if="preview" :src="preview" alt="" class="website-image-field__preview" loading="lazy">
  </div>
</template>

<script>
export default {
  name: 'WebsiteImageField',
  props: {
    inputId: { type: String, required: true },
    value: { type: String, default: '' },
    disabled: { type: Boolean, default: false }
  },
  data() {
    return { uploadOpen: false, uploadVersion: 0 }
  },
  computed: {
    preview() {
      if (/^https?:\/\//i.test(this.value) || this.value.startsWith('/website-media/')) return this.value
      if (this.value.startsWith('/profile/upload/')) return process.env.VUE_APP_BASE_API + this.value
      return ''
    }
  },
  methods: {
    acceptUpload(value) {
      if (!value) return
      this.$emit('input', value)
      this.uploadOpen = false
      this.uploadVersion++
    }
  }
}
</script>

<style scoped>
.website-image-field__controls {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 8px;
}

.website-image-field__controls .el-input {
  flex: 1 1 180px;
}

.website-image-field__preview {
  display: block;
  max-width: 240px;
  width: 100%;
  height: 96px;
  margin-top: 8px;
  border: 1px solid #e7edf3;
  border-radius: 4px;
  object-fit: contain;
  background: #f6f8fa;
}
</style>
