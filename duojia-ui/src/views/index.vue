<template>
  <main class="app-container">
    <el-card shadow="never">
      <h1 class="company-name">{{ title }}</h1>
      <p class="system-name">跨境电商后台管理系统</p>
      <nav class="quick-links" aria-label="管理入口">
        <router-link v-hasPermi="['system:dept:list']" to="/system/dept">组织架构</router-link>
        <router-link v-hasPermi="['system:user:list']" to="/system/user">员工账号</router-link>
        <router-link v-hasPermi="['system:notice:list']" to="/system/notice">通知公告</router-link>
        <router-link to="/user/profile">个人中心</router-link>
      </nav>
    </el-card>
  </main>
</template>

<script>
import settings from '@/settings'

export default {
  name: 'Index',
  data() {
    return { title: settings.title }
  }
}
</script>

<style lang="scss" scoped>
.company-name {
  margin: 0 0 8px;
  font-size: 26px;
  font-weight: 600;
}

.system-name {
  margin: 0;
  color: #606266;
}

.quick-links {
  display: flex;
  flex-wrap: wrap;
  gap: 8px 24px;
  margin-top: 24px;

  a {
    padding: 6px 0;
    color: #246bae;

    &:hover,
    &:focus-visible {
      text-decoration: underline;
    }
  }
}
</style>
