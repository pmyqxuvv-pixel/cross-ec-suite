<template>
  <span class="trade-brand">
    <img
      v-if="customLogo && !failed"
      :src="customLogo"
      class="trade-brand__custom"
      alt=""
      @error="failed = true"
    >
    <img v-else class="trade-brand__mark" :src="logo" alt="Duojia">
    <span class="trade-brand__name" :title="companyName || defaultName">{{ companyName || defaultName }}</span>
  </span>
</template>

<script>
import logo from '@/assets/logo/duojia-light.png'

export default {
  name: 'TradeBrand',
  props: {
    companyName: { type: String, default: '' },
    customLogo: { type: String, default: '' }
  },
  data() {
    return { logo, defaultName: process.env.VUE_APP_TITLE, failed: false }
  },
  watch: {
    customLogo() {
      this.failed = false
    }
  }
}
</script>

<style scoped>
.trade-brand {
  display: inline-flex;
  max-width: 100%;
  align-items: center;
  color: #f5fbff;
  gap: 18px;
  vertical-align: middle;
  line-height: 1.3;
}

.trade-brand__mark {
  width: 97px;
  display: block;
}

.trade-brand__custom {
  display: block;
  max-width: 112px;
  height: 42px;
  object-fit: contain;
}

.trade-brand__name {
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
  max-width: 15em;
  padding-left: 18px;
  border-left: 1px solid #ffffff49;
  font-size: 18px;
  letter-spacing: 0.06em;
  font-weight: 600;
  overflow-wrap: anywhere;
}

@media (max-width: 740px) {
  .trade-brand { gap: 10px; }
  .trade-brand__mark { width: 74px; }
  .trade-brand__custom { max-width: 78px; height: 32px; }
  .trade-brand__name {
    max-width: 10em;
    padding-left: 10px;
    font-size: 14px;
    letter-spacing: 0.02em;
  }
}
</style>
