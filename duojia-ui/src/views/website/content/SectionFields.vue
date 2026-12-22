<template>
  <el-row :gutter="20">
    <el-col v-for="field in fields" :key="field.key" :span="24" :md="field.wide ? 24 : 12">
      <el-form-item :label="field.label" :prop="prefix + field.key" :rules="rulesFor(field)">
        <image-field
          v-if="field.kind === 'image'"
          :value="value[field.key]"
          :input-id="prefix + field.key"
          :disabled="disabled"
          @input="emitChange(field.key, $event)"
        />
        <el-input
          v-else
          :id="prefix + field.key"
          :value="value[field.key]"
          :type="field.kind === 'textarea' ? 'textarea' : 'text'"
          :maxlength="field.max"
          :rows="3"
          :disabled="disabled"
          @input="emitChange(field.key, $event)"
        />
      </el-form-item>
    </el-col>
  </el-row>
</template>

<script>
import ImageField from './ImageField'

export default {
  name: 'WebsiteSectionFields',
  components: { ImageField },
  props: {
    fields: { type: Array, required: true },
    value: { type: Object, required: true },
    prefix: { type: String, default: '' },
    disabled: { type: Boolean, default: false }
  },
  methods: {
    emitChange(key, text) {
      this.$emit('change', { key, text })
    },
    rulesFor(field) {
      const rules = []
      if (field.required) {
        rules.push({ required: true, whitespace: true, message: '请填写' + field.label, trigger: 'blur' })
      }
      if (field.kind === 'email') {
        rules.push({ type: 'email', message: '请输入有效的邮箱地址', trigger: 'blur' })
      }
      return rules
    }
  }
}
</script>
