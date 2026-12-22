<template>
  <auth-background class="lock-container" locked>
    <div class="lock-content">
      <section class="lock-clock">
        <div class="lock-date">{{ currentDate }}</div>
        <time class="lock-time">{{ currentTime }}<span class="lock-time__seconds">{{ seconds }}</span></time>
      </section>

      <section class="lock-card" aria-label="解锁工作台">
        <div class="lock-person">
          <img :src="avatar || defaultAvatar" class="lock-avatar" alt="" @error="onAvatarError">
          <div>
            <h1 class="lock-username">{{ nickName }}</h1>
            <p>输入登录密码回到工作台</p>
          </div>
        </div>
        <form class="unlock-form" @submit.prevent="handleUnlock">
          <div class="input-wrap" :class="{ shake: isShaking }">
            <i class="el-icon-lock" aria-hidden="true"></i>
            <input
              ref="passwordInput"
              v-model="password"
              type="password"
              aria-label="登录密码"
              placeholder="请输入登录密码"
              class="lock-input"
              autocomplete="current-password"
              :aria-invalid="!!errorMsg"
              aria-describedby="lock-error"
            >
            <button type="submit" class="unlock-btn" :disabled="loading" aria-label="解锁">
              <i :class="loading ? 'el-icon-loading' : 'el-icon-right'" aria-hidden="true"></i>
            </button>
          </div>
          <p v-if="errorMsg" id="lock-error" role="alert">{{ errorMsg }}</p>
        </form>
        <button type="button" class="lock-logout" :disabled="loading" @click="goLogin">
          <i class="el-icon-switch-button" aria-hidden="true"></i>退出并重新登录
        </button>
      </section>
    </div>
  </auth-background>
</template>

<script>
import { mapGetters } from 'vuex'
import { unlockScreen } from '@/api/login'
import AuthBackground from '@/components/AuthBackground'
import defaultAvatar from '@/assets/logo/logo.jpg'

export default {
  name: 'LockScreen',
  components: { AuthBackground },
  data() {
    return {
      defaultAvatar,
      password: '',
      loading: false,
      errorMsg: '',
      isShaking: false,
      currentTime: '',
      seconds: '',
      currentDate: '',
      timer: null
    }
  },
  computed: {
    ...mapGetters(['avatar', 'nickName'])
  },
  mounted() {
    this.startClock()
    this.$nextTick(() => {
      this.$refs.passwordInput && this.$refs.passwordInput.focus()
    })
  },
  beforeDestroy() {
    clearInterval(this.timer)
  },
  methods: {
    onAvatarError({ target }) {
      if (target.getAttribute('src') !== this.defaultAvatar) {
        target.src = this.defaultAvatar
      }
    },
    startClock() {
      const update = () => {
        const now = new Date()
        const h = String(now.getHours()).padStart(2, '0')
        const m = String(now.getMinutes()).padStart(2, '0')
        const s = String(now.getSeconds()).padStart(2, '0')
        this.currentTime = `${h}:${m}`
        this.seconds = s
        const days = ['星期日','星期一','星期二','星期三','星期四','星期五','星期六']
        this.currentDate = `${now.getFullYear()}年${now.getMonth()+1}月${now.getDate()}日 ${days[now.getDay()]}`
      }
      update()
      this.timer = setInterval(update, 1000)
    },
    async handleUnlock() {
      if (this.loading) return
      if (!this.password) {
        this.showError('请输入密码')
        return
      }
      this.loading = true
      this.errorMsg = ''
      try {
        await unlockScreen(this.password)
        const lockPath = this.$store.getters.lockPath  // 取锁屏前的路径
        await this.$store.dispatch('lock/unlockScreen')
        this.$router.replace(lockPath)
      } catch (err) {
        this.showError(err.message || '解锁失败，请检查密码后重试')
        this.password = ''
        this.$refs.passwordInput && this.$refs.passwordInput.focus()
      } finally {
        this.loading = false
      }
    },
    showError(msg) {
      this.errorMsg = msg
      this.isShaking = true
      setTimeout(() => { this.isShaking = false }, 600)
    },
    goLogin() {
      this.$store.dispatch('LogOut').then(() => {
        this.$store.dispatch('lock/unlockScreen')
        this.$router.replace('/login')
      })
    }
  }
}
</script>

<style scoped>
.lock-content {
  flex: 1;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: clamp(50px, 13vh, 162px);
  padding: 28px 20px max(80px, 12vh);
}

.lock-clock {
  text-align: center;
  text-shadow: 0 4px 30px #05182877;
}

.lock-date {
  font-size: clamp(15px, 1.3vw, 20px);
  letter-spacing: 0.09em;
  color: #c1d7e6;
  margin-bottom: 7px;
}

.lock-time {
  position: relative;
  display: inline-block;
  font-size: clamp(90px, 10.6vw, 175px);
  font-weight: 300;
  font-variant-numeric: tabular-nums;
  line-height: 1.08;
  letter-spacing: -0.057em;
  padding-right: 0.045em;
}

.lock-time__seconds {
  position: absolute;
  left: calc(100% + 11px);
  top: 0.66em;
  font-size: 0.24em;
  color: var(--aqua);
  font-weight: 400;
  letter-spacing: 0.01em;
}

.lock-card {
  width: min(100%, 408px);
  padding: 29px 30px 21px;
  border: 1px solid #98cde947;
  background: linear-gradient(125deg, #122b42ef, #061829eb);
  box-shadow: 0 18px 65px #02112185;
  backdrop-filter: blur(22px);
  border-radius: 22px;
}

.lock-person {
  display: flex;
  align-items: center;
  justify-content: flex-start;
  gap: 17px;
  margin-bottom: 24px;
}

.lock-avatar {
  width: 58px;
  height: 58px;
  flex: 0 0 auto;
  border-radius: 50%;
  border: 2px solid #95d6ef5e;
  object-fit: cover;
  background: #fff;
}

.lock-username {
  margin: 0;
  font-size: 20px;
  font-weight: 600;
  letter-spacing: 0.02em;
  overflow-wrap: anywhere;
}

.lock-person p {
  margin: 3px 0 0;
  font-size: 13px;
  color: #9ebacc;
}

.input-wrap {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 6px 6px 6px 15px;
  border-radius: 12px;
  border: 1px solid #41617b;
  background: #041524;
}

.input-wrap:focus-within {
  border-color: #61e2f5b3;
  box-shadow: 0 0 0 3px #59e3ff0b;
}

.input-wrap > i {
  font-size: 19px;
  color: #93aebe;
}

.lock-input {
  min-width: 0;
  flex: 1;
  padding: 0;
  border: 0;
  background: transparent;
  font-size: 16px;
  color: white;
  outline: none;
}

.lock-input::placeholder { color: #859fb4; font-size: 14px; }

.unlock-btn {
  display: grid;
  place-items: center;
  border: 0;
  border-radius: 8px;
  width: 40px;
  height: 40px;
  background: var(--aqua);
  font-size: 20px;
  color: #062233;
}

.unlock-btn:hover { background: #a6f3fc; }

.lock-logout {
  display: flex;
  align-items: center;
  gap: 7px;
  margin: 17px auto 0;
  border: 0;
  background: none;
  color: #a6bdcf;
  font-size: 13px;
  padding: 5px 10px;
}

.lock-logout i { font-size: 15px; }
.lock-logout:hover { color: #fff; }
#lock-error { margin: 9px 0 0; color: #ff9f91; font-size: 13px; }

@media (prefers-reduced-motion: no-preference) {
  .shake { animation: shake 340ms ease-in-out; }
}

@keyframes shake {
  0%, 100% { transform: translateX(0); }
  25%, 75% { transform: translateX(-5px); }
  50% { transform: translateX(5px); }
}

@media (max-width: 540px) {
  .lock-time { font-size: 21vw; }
  .lock-card { padding: 25px 22px 16px; }
  .lock-content { gap: clamp(58px, 13vh, 118px); }
  .lock-time__seconds { left: calc(100% + 6px); }
}
</style>
