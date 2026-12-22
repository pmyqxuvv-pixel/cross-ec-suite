<template>
  <auth-background class="login">
    <div class="login__content">
      <section class="login__panel" aria-labelledby="login-title">
        <header class="login__head">
          <h1 id="login-title">员工登录</h1>
          <p>跨境电商管理平台</p>
        </header>
        <el-form
          ref="loginForm"
          :model="loginForm"
          :rules="loginRules"
          class="login-form"
          @submit.native.prevent="handleLogin"
        >
          <el-form-item prop="username">
            <label for="login-account">账号</label>
            <div class="login-field">
              <i class="el-icon-user" aria-hidden="true"></i>
              <input
                id="login-account"
                v-model="loginForm.username"
                name="username"
                autocomplete="username"
                aria-label="账号"
                placeholder="请输入员工账号"
                @blur="validateField('username')"
              >
            </div>
          </el-form-item>

          <el-form-item prop="password">
            <label for="login-password">密码</label>
            <div class="login-field">
              <i class="el-icon-lock" aria-hidden="true"></i>
              <input
                id="login-password"
                v-model="loginForm.password"
                :type="showPassword ? 'text' : 'password'"
                name="password"
                autocomplete="current-password"
                aria-label="密码"
                placeholder="请输入登录密码"
                @blur="validateField('password')"
              >
              <button
                type="button"
                class="login-form__reveal"
                :aria-label="showPassword ? '隐藏密码' : '显示密码'"
                :aria-pressed="showPassword"
                @click="showPassword = !showPassword"
              >
                <svg-icon :icon-class="showPassword ? 'eye-open' : 'eye'" />
              </button>
            </div>
          </el-form-item>

          <el-form-item v-if="captchaEnabled" prop="code">
            <label for="login-code">验证码</label>
            <div class="login-form__captcha">
              <div class="login-field">
                <svg-icon icon-class="validCode" />
                <input
                  id="login-code"
                  v-model="loginForm.code"
                  aria-label="验证码"
                  autocomplete="off"
                  placeholder="输入计算结果"
                  @blur="validateField('code')"
                >
              </div>
              <button
                type="button"
                class="login-form__captcha-refresh"
                aria-label="刷新验证码"
                title="刷新验证码"
                :disabled="loading || refreshingCode"
                @click="getCode"
              >
                <img v-if="codeUrl" :src="codeUrl" alt="验证码">
                <span v-else>{{ refreshingCode ? '加载中…' : '获取验证码' }}</span>
                <i :class="refreshingCode ? 'el-icon-loading' : 'el-icon-refresh-right'" aria-hidden="true"></i>
              </button>
            </div>
          </el-form-item>
          <div class="login-form__options">
            <el-checkbox v-model="loginForm.rememberMe">记住密码</el-checkbox>
            <router-link v-if="register" to="/register">立即注册</router-link>
          </div>
          <button
            class="login-form__submit"
            :disabled="loading || refreshingCode"
            type="submit"
          >
            {{ loading ? '正在登录' : '登录' }}
            <i :class="loading ? 'el-icon-loading' : 'el-icon-right'" aria-hidden="true"></i>
          </button>
        </el-form>
      </section>
    </div>
  </auth-background>
</template>

<script>
import Cookies from 'js-cookie'
import { getCodeImg } from '@/api/login'
import AuthBackground from '@/components/AuthBackground'
import { encrypt, decrypt } from '@/utils/jsencrypt'

export default {
  name: 'Login',
  components: { AuthBackground },
  data() {
    return {
      showPassword: false,
      codeUrl: '',
      loginForm: {
        username: '',
        password: '',
        rememberMe: false,
        code: '',
        uuid: ''
      },
      loginRules: {
        username: [{ required: true, trigger: 'blur', message: '请输入您的账号' }],
        password: [{ required: true, trigger: 'blur', message: '请输入您的密码' }],
        code: [{ required: true, trigger: 'change', message: '请输入验证码' }]
      },
      loading: false,
      refreshingCode: false,
      captchaEnabled: true,
      register: false,
      redirect: undefined
    }
  },
  watch: {
    $route: {
      handler(route) {
        this.redirect = route.query && route.query.redirect
      },
      immediate: true
    }
  },
  created() {
    this.getCookie()
    this.getCode()
  },
  methods: {
    validateField(field) {
      this.$refs.loginForm.validateField(field)
    },
    getCode() {
      if (this.refreshingCode) return
      this.refreshingCode = true
      getCodeImg().then(res => {
        this.captchaEnabled = res.captchaEnabled === undefined ? true : res.captchaEnabled
        if (this.captchaEnabled) {
          this.codeUrl = 'data:image/jpeg;base64,' + res.img
          this.loginForm.uuid = res.uuid
          this.loginForm.code = ''
          this.$nextTick(() => {
            const form = this.$refs.loginForm
            if (form) form.clearValidate('code')
          })
        }
      }).catch(() => {
        // The request interceptor reports the error. Keep the refresh button available for retry.
      }).finally(() => {
        this.refreshingCode = false
      })
    },
    getCookie() {
      const password = Cookies.get('password')
      this.loginForm.username = Cookies.get('username') || ''
      this.loginForm.password = password ? decrypt(password) || '' : ''
      this.loginForm.rememberMe = Cookies.get('rememberMe') === 'true'
    },
    handleLogin() {
      if (this.loading || this.refreshingCode) return
      this.$refs.loginForm.validate(valid => {
        if (!valid || this.loading) return

        this.loading = true
        if (this.loginForm.rememberMe) {
          Cookies.set('username', this.loginForm.username, { expires: 30 })
          Cookies.set('password', encrypt(this.loginForm.password), { expires: 30 })
          Cookies.set('rememberMe', 'true', { expires: 30 })
        } else {
          Cookies.remove('username')
          Cookies.remove('password')
          Cookies.remove('rememberMe')
        }
        this.$store.dispatch('Login', this.loginForm).then(() => {
          this.$router.push({ path: this.redirect || '/index' }).catch(() => {})
        }).catch(() => {
          this.loading = false
          if (this.captchaEnabled) this.getCode()
        })
      })
    }
  }
}
</script>

<style scoped lang="scss">
.login__content {
  flex: 1;
  display: flex;
  align-items: center;
  justify-content: flex-end;
  width: min(79%, 1520px);
  margin: 0 auto;
  padding-block: 26px;
}

.login__panel {
  width: clamp(420px, 32vw, 500px);
  padding: clamp(32px, 3.25vw, 52px);
  border-radius: 24px;
  border: 1px solid #91c9ea38;
  background: linear-gradient(145deg, rgba(16, 39, 59, 0.94), rgba(7, 22, 37, 0.95));
  box-shadow: inset 0 1px 0 #afddfb11, 0 36px 96px #01070e4f;
  backdrop-filter: blur(22px);
}

.login__head {
  margin-bottom: 29px;
}

.login__head h1 {
  margin: 0;
  color: #f1f8ff;
  font-weight: 600;
  font-size: 32px;
  letter-spacing: 0.035em;
  line-height: 1.35;
}

.login__head p {
  margin: 7px 0 0;
  color: #91aabd;
  font-size: 14px;
  letter-spacing: 0.06em;
}

.login-form {
  ::v-deep .el-form-item {
    margin-bottom: 21px;
  }

  ::v-deep .el-form-item__content {
    line-height: 1.4;
  }

  ::v-deep .el-form-item__error {
    color: #ff9e90;
    padding-top: 3px;
    line-height: 16px;
  }

  ::v-deep .el-checkbox__label,
  ::v-deep .el-checkbox__input.is-checked + .el-checkbox__label {
    color: #b5c7d6;
    font-size: 13px;
    font-weight: 400;
  }

  ::v-deep .el-checkbox__inner {
    background: transparent;
    border-radius: 4px;
    border-color: #567086;
    width: 15px;
    height: 15px;
  }

  ::v-deep .el-checkbox__input.is-checked .el-checkbox__inner {
    background: var(--aqua);
    border-color: var(--aqua);

    &::after { border-color: #061625; }
  }

  ::v-deep .el-checkbox__input.is-focus .el-checkbox__inner {
    outline: 2px solid var(--aqua);
    outline-offset: 3px;
  }
}

.login-form label[for] {
  display: block;
  margin: 0 0 9px;
  width: fit-content;
  color: #d0dfeb;
  font-size: 14px;
  font-weight: 500;
}

.login-field {
  display: flex;
  align-items: center;
  gap: 11px;
  min-width: 0;
  height: 50px;
  padding: 0 15px;
  background-color: #061623b3;
  border: 1px solid #2a4459;
  border-radius: 10px;
  color: #86a4b9;
  transition: border-color 180ms, box-shadow 180ms;

  &:focus-within {
    color: var(--aqua);
    border-color: #55d7ec;
    box-shadow: 0 0 0 3px #56dbee11;
  }

  > i,
  > .svg-icon {
    flex-shrink: 0;
    font-size: 18px;
  }

  input {
    flex: 1;
    display: block;
    width: 100%;
    min-width: 0;
    padding: 0;
    border: 0;
    color: #f1f9ff;
    background: none;
    font-size: 15px;
    outline: none;
    caret-color: var(--aqua);

    &::placeholder { color: #7691a6; font-size: 14px; }
    &:-webkit-autofill {
      -webkit-text-fill-color: #f1f9ff;
      box-shadow: inset 0 0 0 100px #091c2c;
    }
  }
}

.is-error .login-field { border-color: #e67d72; }

.login-form__reveal {
  display: grid;
  place-items: center;
  border: 0;
  width: 35px;
  height: 36px;
  margin-right: -9px;
  background: none;
  font-size: 17px;
}

.login-form__reveal:hover { color: #fff; }

.login-form__captcha {
  display: grid;
  grid-template-columns: minmax(0, 1fr) 135px;
  gap: 12px;
}

.login-form__captcha-refresh {
  display: flex;
  align-items: center;
  justify-content: space-between;
  background: #dce8ed;
  color: #172b3f;
  border: 0;
  border-radius: 10px;
  overflow: hidden;
  padding: 0;
  font-size: 13px;

  img {
    display: block;
    width: 104px;
    height: 50px;
    object-fit: fill;
    filter: grayscale(0.8) contrast(1.12);
    mix-blend-mode: multiply;
  }

  span { flex: 1; }
  i { padding: 0 9px 0 6px; font-size: 16px; }
}

.login-form__options {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin: 2px 0 24px;
  font-size: 14px;
}

.login-form__submit {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  gap: 10px;
  border: 0;
  border-radius: 10px;
  background: #63e3f4;
  color: #052337;
  min-height: 50px;
  width: 100%;
  font-weight: 600;
  font-size: 16px;
  transition: background-color 160ms;

  i { font-size: 19px; }

  &:hover:not(:disabled) { background: #95f1f9; }
  &:disabled { opacity: 0.66; }
}

@media (max-width: 1160px) {
  .login__content { width: 89%; }
  .login__panel { width: 400px; }
}

@media (max-width: 930px) {
  .login__content { justify-content: center; }
}

@media (min-width: 541px) and (max-height: 845px) {
  .login__content { padding-block: 10px; }
  .login__panel { padding-block: 28px; }
  .login__head { margin-bottom: 21px; }
  .login-form__options { margin-bottom: 17px; }
}

@media (max-width: 540px) {
  .login__content { width: 100%; padding: 34px 20px 20px; }
  .login__panel { width: 100%; max-width: 410px; padding: 28px 24px; border-radius: 20px; }
  .login__head { margin-bottom: 22px; }
  .login__head h1 { font-size: 28px; }
  .login-field { padding: 0 12px; gap: 8px; }
  .login-field input { font-size: 16px; }
  .login-form__captcha { grid-template-columns: minmax(0, 1fr) 111px; gap: 9px; }
  .login-form__captcha-refresh img { width: 85px; height: 46px; }
  .login-form__captcha-refresh i { padding: 0 5px 0 3px; }
}

@media (max-width: 360px) {
  .login__panel { padding: 25px 18px; }
  .login-form__captcha .login-field > .svg-icon { display: none; }
}

@media (max-width: 540px) and (max-height: 720px) {
  .login__content { padding-block: 12px; }
  .login__panel { padding-block: 19px; }
  .login__head { margin-bottom: 13px; }
  .login__head h1 { font-size: 25px; }
  .login__head p { margin-top: 3px; }
  .login-form label[for] { margin-bottom: 6px; }
  .login-field, .login-form__captcha-refresh img { height: 44px; }
  .login-form__options { margin-bottom: 13px; }
  .login-form__submit { min-height: 44px; }
}
</style>
