<template>
  <div class="trade-page company-site" @keydown.esc="menuOpen = false">
    <header class="site-header" :class="{ 'site-header--solid': scrolled || menuOpen || !content }">
      <div class="site-container site-header__row">
        <router-link to="/" @click.native="onNavClick({ path: '/', hash: '' })">
          <trade-brand :custom-logo="assetUrl(content && content.logo)" :company-name="companyName" />
        </router-link>
        <nav v-if="content" id="company-navigation" class="site-nav" :class="{ 'site-nav--open': menuOpen }" aria-label="官网导航">
          <router-link
            v-for="item in navigation"
            :key="item.path + item.hash"
            :to="{ path: item.path, hash: item.hash }"
            :class="{ 'is-current': isCurrent(item) }"
            @click.native="onNavClick(item)"
          >{{ item.label }}</router-link>
        </nav>
        <router-link class="site-login" to="/login">员工登录 <i class="el-icon-top-right" aria-hidden="true"></i></router-link>
        <button
          v-if="content"
          type="button"
          class="menu-toggle"
          aria-controls="company-navigation"
          :aria-expanded="String(menuOpen)"
          :aria-label="menuOpen ? '收起导航' : '打开导航'"
          @click="menuOpen = !menuOpen"
        ><i :class="menuOpen ? 'el-icon-close' : 'el-icon-s-fold'" aria-hidden="true"></i></button>
      </div>
    </header>

    <main v-if="content">
      <template v-if="!isDetails">
        <section
          class="site-hero"
          aria-label="首页介绍"
          @keydown.left="selectSlide(activeHero - 1)"
          @keydown.right="selectSlide(activeHero + 1)"
          @touchstart.passive="startSwipe"
          @touchend.passive="endSwipe"
          @touchcancel="swipeStart = null"
        >
          <transition name="ocean" mode="in-out">
            <img
              v-if="heroImage"
              :key="heroImage"
              :src="heroImage"
              class="site-hero__picture"
              alt=""
              fetchpriority="high"
              @error="failedImage = $event.target.getAttribute('src')"
            >
          </transition>
          <div class="site-container site-hero__inner">
            <div class="site-hero__copy">
              <p v-if="content.tagline" class="site-kicker">{{ content.tagline }}</p>
              <div :key="activeHero" class="site-headline" aria-live="polite">
                <h1 :class="{ 'headline-long': slide.title.length > 12 }">{{ slide.title }}</h1>
                <p v-if="slide.subtitle">{{ slide.subtitle }}</p>
              </div>
              <div class="hero-actions">
                <router-link v-if="services.length" class="site-button" to="/portal/more">
                  探索业务 <i class="el-icon-right" aria-hidden="true"></i>
                </router-link>
                <router-link
                  class="hero-actions__about"
                  :to="{ path: '/', hash: showContact ? '#contact' : '#about' }"
                  @click.native="onNavClick({ path: '/', hash: showContact ? '#contact' : '#about' })"
                >{{ showContact ? '联系我们' : '关于我们' }} <i class="el-icon-bottom" aria-hidden="true"></i></router-link>
              </div>
            </div>
            <div class="hero-bottom">
              <div v-if="slides.length > 1" class="slide-chooser" aria-label="切换首页轮播">
                <button type="button" aria-label="上一张" class="circle-control" @click="selectSlide(activeHero - 1)"><i class="el-icon-back"></i></button>
                <button type="button" aria-label="下一张" class="circle-control" @click="selectSlide(activeHero + 1)"><i class="el-icon-right"></i></button>
                <div class="slide-track">
                  <button
                    v-for="(item, index) in slides"
                    :key="index"
                    type="button"
                    :aria-label="'显示' + item.title"
                    :aria-pressed="index === activeHero ? 'true' : 'false'"
                    @click="selectSlide(index)"
                  ></button>
                </div>
                <span>{{ String(activeHero + 1).padStart(2, '0') }} <span class="slide-total">/ {{ String(slides.length).padStart(2, '0') }}</span></span>
              </div>
              <router-link
                v-if="services.length"
                class="hero-bottom__more"
                :to="{ path: '/', hash: '#services' }"
                @click.native="onNavClick({ path: '/', hash: '#services' })"
              ><span>向下浏览</span><i class="el-icon-bottom"></i></router-link>
            </div>
          </div>
        </section>

        <section v-if="services.length" id="services" class="section-light">
          <div class="site-container service-overview">
            <div class="section-head">
              <h2>业务方向</h2>
              <router-link class="text-link" to="/portal/more">全部业务 <i class="el-icon-right"></i></router-link>
            </div>
            <div class="services-grid">
              <router-link
                v-for="(item, index) in services"
                :key="index"
                class="service-card"
                :to="{ path: '/portal/more', hash: '#service-' + (index + 1) }"
              >
                <img v-if="assetUrl(item.image)" :src="assetUrl(item.image)" alt="" loading="lazy" decoding="async">
                <div class="service-card__body">
                  <div>
                    <h3>{{ item.title }}</h3>
                    <p>{{ item.summary }}</p>
                  </div>
                  <i class="el-icon-top-right" aria-hidden="true"></i>
                </div>
              </router-link>
            </div>
          </div>
        </section>

        <section id="about" class="about" :class="{ 'about--single': !assetUrl(content.about.image) }">
          <img v-if="assetUrl(content.about.image)" :src="assetUrl(content.about.image)" alt="" loading="lazy">
          <div class="about__inner">
            <h2>{{ content.about.title }}</h2>
            <p>{{ content.about.description }}</p>
            <router-link v-if="showContact" class="text-link" :to="{ path: '/', hash: '#contact' }">
              联系我们 <i class="el-icon-right" aria-hidden="true"></i>
            </router-link>
          </div>
        </section>
      </template>

      <template v-else>
        <section class="detail-hero">
          <img v-if="assetUrl(content.about.image)" :src="assetUrl(content.about.image)" alt="">
          <div class="site-container">
            <router-link to="/" class="text-link"><i class="el-icon-back"></i> 返回首页</router-link>
            <h1>{{ services.length ? '业务方向' : '常见问题' }}</h1>
            <p v-if="content.tagline">{{ content.tagline }}</p>
          </div>
        </section>
        <section v-if="services.length" class="section-light">
          <div class="site-container service-details">
            <article
              v-for="(item, index) in services"
              :id="'service-' + (index + 1)"
              :key="index"
              class="service-detail"
              :class="{ 'service-detail--single': !assetUrl(item.image) }"
            >
              <img v-if="assetUrl(item.image)" :src="assetUrl(item.image)" alt="" loading="lazy">
              <div>
                <h2>{{ item.title }}</h2>
                <p class="service-detail__intro">{{ item.summary }}</p>
                <p v-if="item.description" class="service-detail__description">{{ item.description }}</p>
              </div>
            </article>
          </div>
        </section>
        <section v-if="faqs.length" id="faq" class="site-container site-faq">
          <h2>常见问题</h2>
          <div>
            <details v-for="(item, index) in faqs" :key="index">
              <summary>{{ item.question }}<i class="el-icon-plus" aria-hidden="true"></i></summary>
              <p>{{ item.answer }}</p>
            </details>
          </div>
        </section>
      </template>

      <section v-if="showContact" id="contact" class="site-contact">
        <div class="site-container site-contact__row">
          <h2>联系我们</h2>
          <dl>
            <div v-if="contact.phone"><dt>电话</dt><dd><a :href="'tel:' + contact.phone">{{ contact.phone }}</a></dd></div>
            <div v-if="contact.email"><dt>邮箱</dt><dd><a :href="'mailto:' + contact.email">{{ contact.email }}</a></dd></div>
            <div v-if="contact.address"><dt>地址</dt><dd>{{ contact.address }}</dd></div>
            <div v-if="contact.wechat"><dt>微信</dt><dd>{{ contact.wechat }}</dd></div>
          </dl>
          <figure v-if="assetUrl(contact.qrImage)">
            <img :src="assetUrl(contact.qrImage)" alt="公司联系二维码" loading="lazy">
            <figcaption>扫码联系</figcaption>
          </figure>
        </div>
      </section>
    </main>

    <main v-else class="site-container site-state" aria-live="polite">
      <p v-if="loading">正在加载官网内容…</p>
      <template v-else-if="failed">
        <h1>官网暂时无法加载</h1>
        <button type="button" class="site-button" @click="loadContent">重新加载</button>
      </template>
      <h1 v-else>官网内容尚未发布</h1>
    </main>

    <footer class="site-footer">
      <div class="site-container site-footer__row">
        <span>{{ (content && content.footerText) || companyName }}</span>
        <button type="button" class="text-link" @click="backToTop">返回顶部 <i class="el-icon-top"></i></button>
      </div>
    </footer>
  </div>
</template>

<script>
import TradeBrand from '@/components/TradeBrand'
import '@/assets/styles/trade.scss'
import { getPublicWebsite } from '@/api/website/public'

export default {
  name: 'CompanyWebsite',
  components: { TradeBrand },
  data() {
    return {
      menuOpen: false,
      scrolled: false,
      failedImage: '',
      content: null,
      loading: true,
      failed: false,
      swipeStart: null,
      activeHero: 0
    }
  },
  computed: {
    isDetails() {
      return this.$route.name === 'CompanyWebsiteDetails'
    },
    slides() {
      return (this.content && this.content.hero) || []
    },
    faqs() {
      return (this.content && this.content.faqs) || []
    },
    navigation() {
      const items = [{ label: '首页', path: '/', hash: '' }]
      if (this.services.length) items.push({ label: '业务方向', path: '/portal/more', hash: '' })
      items.push({ label: '关于我们', path: '/', hash: '#about' })
      if (this.faqs.length) items.push({ label: '常见问题', path: '/portal/more', hash: '#faq' })
      if (this.showContact) items.push({ label: '联系我们', path: '/', hash: '#contact' })
      return items
    },
    heroImage() {
      const src = this.assetUrl(this.slide.image)
      return src !== this.failedImage ? src : ''
    },
    companyName() {
      return (this.content && this.content.siteName) || process.env.VUE_APP_TITLE || '山西铎迦科技'
    },
    services() {
      return (this.content && this.content.services) || []
    },
    contact() {
      return (this.content && this.content.contact) || {}
    },
    showContact() {
      const { phone, email, address, wechat, qrImage } = this.contact
      return Boolean(phone || email || address || wechat || this.assetUrl(qrImage))
    },
    slide() {
      return this.slides[this.activeHero] || { title: this.companyName }
    }
  },
  watch: {
    '$route.fullPath'() {
      this.menuOpen = false
      this.updatePage()
    }
  },
  created() {
    this.loadContent()
  },
  mounted() {
    this.updateHeader()
    window.addEventListener('scroll', this.updateHeader, { passive: true })
  },
  beforeDestroy() {
    window.removeEventListener('scroll', this.updateHeader)
    const description = document.head.querySelector('meta[data-website-description]')
    if (description) description.remove()
  },
  methods: {
    backToTop() {
      if (this.$route.hash) this.$router.replace({ path: this.$route.path })
      else window.scrollTo(0, 0)
    },
    updateHeader() {
      this.scrolled = window.scrollY > 40
    },
    isCurrent(item) {
      if (this.$route.path !== item.path) return false
      const knownHash = this.navigation.some(link => link.hash === this.$route.hash)
      return item.hash === (knownHash ? this.$route.hash : '')
    },
    onNavClick(item) {
      this.menuOpen = false
      if (this.$route.path === item.path && this.$route.hash === item.hash) this.scrollToContent()
    },
    scrollToContent() {
      this.$nextTick(() => {
        const anchor = document.getElementById(this.$route.hash.slice(1))
        if (anchor) anchor.scrollIntoView()
        else window.scrollTo(0, 0)
      })
    },
    selectSlide(index) {
      if (this.slides.length < 2) return
      this.activeHero = (index + this.slides.length) % this.slides.length
      this.failedImage = ''
    },
    startSwipe({ touches }) {
      this.swipeStart = touches.length === 1 ? touches[0] : null
    },
    endSwipe({ changedTouches }) {
      if (!this.swipeStart) return
      const dx = changedTouches[0].clientX - this.swipeStart.clientX
      const dy = changedTouches[0].clientY - this.swipeStart.clientY
      this.swipeStart = null
      if (Math.abs(dx) > 50 && Math.abs(dx) > Math.abs(dy) * 1.5) {
        this.selectSlide(this.activeHero + (dx < 0 ? 1 : -1))
      }
    },
    async loadContent() {
      this.loading = true
      this.failed = false
      try {
        this.content = await getPublicWebsite()
        this.activeHero = 0
      } catch (error) {
        this.failed = true
      } finally {
        this.loading = false
        this.updatePage()
      }
    },
    updatePage() {
      if (this.loading || this._isDestroyed) return
      const title = (this.content && this.content.seoTitle) || this.companyName
      document.title = this.isDetails ? '业务方向 | ' + title : title
      let description = document.head.querySelector('meta[data-website-description]')
      if (!description) {
        description = document.createElement('meta')
        description.name = 'description'
        description.dataset.websiteDescription = ''
        document.head.appendChild(description)
      }
      description.content = (this.content && (this.content.seoDescription || this.content.tagline)) || ''
      this.scrollToContent()
    },
    assetUrl(value) {
      if (typeof value !== 'string') return ''
      if (value.startsWith('/profile/upload/')) return process.env.VUE_APP_BASE_API + value
      if (/^https?:\/\//i.test(value) || value.startsWith('/website-media/')) return value
      return ''
    }
  }
}
</script>

<style lang="scss" scoped>
.company-site {
  --paper: #f5f7fa;
  --gutter: clamp(36px, 7.2vw, 138px);
  --section-space: clamp(68px, 6.7vw, 116px);
  --header-height: 88px;
  min-height: 100vh;
  color: #f5f8fd;
  letter-spacing: 0.01em;
  overflow-wrap: anywhere;
  background: var(--ink);

  h1, h2, h3, p, figure, dl, dd { margin: 0; }
  h1, h2, h3 { font-weight: 600; line-height: 1.3; }
  h2 { font-size: clamp(32px, 3.1vw, 52px); }
  p { line-height: 1.85; white-space: pre-line; }
  [id] { scroll-margin-top: calc(var(--header-height) + 12px); }
}

.site-container {
  width: calc(100% - 2 * var(--gutter));
  max-width: 1560px;
  margin-inline: auto;
}

.site-header {
  position: fixed;
  z-index: 10;
  inset: 0 0 auto;
  border-bottom: 1px solid #dcf2fc2b;
  background: linear-gradient(180deg, #0314223b, transparent);
  transition: background-color 200ms;
}

.site-header--solid {
  background-color: #061626f5;
  backdrop-filter: blur(15px);
}

.site-header__row {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 24px;
  min-height: var(--header-height);
}

.site-nav {
  display: flex;
  align-items: stretch;
  align-self: stretch;
  gap: clamp(26px, 3vw, 58px);
  margin-left: auto;
  margin-right: clamp(15px, 3vw, 65px);

  a {
    position: relative;
    display: flex;
    align-items: center;
    font-size: 15px;
    font-weight: 500;
    white-space: nowrap;
    color: #deecf2;
  }

  a:hover, a.is-current { color: #fff; }
  .is-current::after {
    content: '';
    position: absolute;
    bottom: -1px;
    left: 0;
    right: 0;
    height: 2px;
    background: var(--aqua);
  }
}

.site-login,
.site-button,
.text-link,
.hero-actions__about,
.hero-bottom__more {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  gap: 11px;
  font-weight: 500;

  i { font-size: 1.23em; }
}

.site-login {
  padding: 10px 19px;
  border-radius: 7px;
  color: #fff;
  font-size: 14px;
  white-space: nowrap;
  border: 1px solid #ffffff63;
  background: #0b26374d;
  transition: background-color 180ms;
  &:hover { background: #ffffff23; }
}

.menu-toggle { display: none; }

.site-hero,
.detail-hero {
  position: relative;
  isolation: isolate;
  background: radial-gradient(ellipse at 65% 15%, #0e5364 0, #041a30 78%);
}

.site-hero__picture,
.detail-hero > img,
.site-hero::before,
.detail-hero::before {
  position: absolute;
  inset: 0;
  width: 100%;
  height: 100%;
  object-fit: cover;
  z-index: -2;
}

.site-hero {
  --hero-height: clamp(680px, 90vh, 980px);
  overflow: hidden;
}

.site-hero__picture { object-position: 82% 25%; }

.site-hero::before,
.detail-hero::before {
  content: '';
  z-index: -1;
  background:
    linear-gradient(90deg, rgba(3, 17, 30, 0.87), rgba(3, 20, 34, 0.7) 30%, rgba(4, 25, 40, 0.04) 78%),
    linear-gradient(180deg, rgba(0, 14, 26, 0.56), transparent 26%, transparent 62%, rgba(0, 14, 25, 0.62));
}

.site-hero__inner {
  position: relative;
  display: flex;
  align-items: center;
  min-height: var(--hero-height);
  padding-block: calc(var(--header-height) + 65px) 128px;
}

.site-hero__copy {
  width: min(100%, 635px);
}

.site-kicker {
  display: flex;
  align-items: center;
  gap: 14px;
  font-size: 15px;
  font-weight: 500;
  letter-spacing: 0.15em;
  color: #c5eef6;

  &::before {
    content: '';
    width: 34px;
    height: 2px;
    flex-shrink: 0;
    background: var(--aqua);
  }
}

.site-headline {
  h1 {
    max-width: 5.5em;
    font-size: clamp(58px, 6.45vw, 102px);
    margin: 21px 0 25px;
    color: #6de9f1;
    line-height: 1.13;
    letter-spacing: 0.005em;
    text-wrap: balance;
    white-space: pre-line;
    &::first-line { color: #fff; }
  }

  p {
    max-width: 27em;
    font-size: clamp(16px, 1.26vw, 20px);
    color: #d3e4eb;
    text-wrap: balance;
  }
}

.hero-actions {
  display: flex;
  flex-wrap: wrap;
  gap: 32px;
  align-items: center;
  margin-top: 34px;
}

.site-button {
  gap: 22px;
  padding: 15px 24px;
  color: #062535;
  background: var(--aqua);
  border: 0;
  border-radius: 7px;
  font-size: 16px;
  font-weight: 600;
  transition: background-color 160ms;
  &:hover { color: #062535; background: #9af2fb; }
}

.hero-actions__about:hover,
.hero-bottom__more:hover,
.text-link:hover { color: var(--aqua); }

.hero-bottom {
  position: absolute;
  bottom: 40px;
  left: 0;
  right: 0;
  display: flex;
  align-items: center;
  justify-content: space-between;
}

.hero-bottom__more {
  margin-left: auto;
  color: #d8e4ec;
  font-size: 13px;
  letter-spacing: 0.12em;
  i { font-size: 20px; }
}

.slide-chooser, .slide-track {
  display: flex;
  align-items: center;
}

.slide-chooser {
  gap: 12px;
  font-size: 14px;
  font-variant-numeric: tabular-nums;
}

.slide-total { color: #b2c4cd; }

.circle-control {
  display: grid;
  place-items: center;
  padding: 0;
  width: 42px;
  height: 42px;
  background: #0722344d;
  border: 1px solid #ffffff70;
  border-radius: 50%;
  font-size: 19px;

  &:hover { background: #ffffff27; }
}

.slide-track {
  width: clamp(100px, 11vw, 168px);
  margin-inline: 13px 5px;
  gap: 3px;

  button {
    display: flex;
    flex: 1;
    align-items: center;
    height: 36px;
    padding: 0;
    background: none;
    border: 0;

    &::before {
      content: '';
      width: 100%;
      height: 2px;
      background: #bcd3dd59;
    }

    &:hover::before { background: white; }
    &[aria-pressed=true]::before { background: var(--aqua); }
  }
}

.section-light {
  background: var(--paper);
  color: #0c2437;
}

.service-overview,
.service-details,
.site-faq,
.site-contact__row {
  padding-block: var(--section-space);
}

.section-head {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 15px;
  margin-bottom: clamp(26px, 3vw, 48px);

  .text-link { color: #0c5d75; }
  .text-link:hover { color: #008c9f; }
}

.services-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(min(100%, 310px), 1fr));
  gap: clamp(16px, 1.7vw, 30px);
}

.service-card {
  display: flex;
  position: relative;
  isolation: isolate;
  align-items: flex-end;
  min-height: clamp(320px, 27vw, 460px);
  overflow: hidden;
  padding: clamp(23px, 2.2vw, 35px);
  background: #0b3245;
  border-radius: 12px;
  color: #fff;

  > img, &::before {
    position: absolute;
    inset: 0;
    width: 100%;
    height: 100%;
    object-fit: cover;
    z-index: -2;
  }

  &::before {
    content: '';
    z-index: -1;
    background: linear-gradient(180deg, transparent 12%, #02182842 44%, #031320f5);
  }

  &:hover { color: #fff; }
  &:hover .service-card__body i {
    color: var(--ink);
    border-color: var(--aqua);
    background-color: var(--aqua);
  }
}

.service-card__body {
  display: flex;
  flex: 1;
  align-items: center;
  justify-content: space-between;
  gap: 15px;

  h3 { font-size: clamp(21px, 1.75vw, 30px); }
  p { margin-top: 10px; font-size: 14px; color: #d9e4e9; }
  i {
    display: grid;
    place-items: center;
    flex: 0 0 42px;
    height: 42px;
    border: 1px solid #ffffff60;
    border-radius: 50%;
    font-size: 20px;
  }
}

.about {
  display: grid;
  grid-template-columns: 1fr 1fr;
  align-items: stretch;
  overflow: hidden;
  background: #092234;

  > img {
    object-fit: cover;
    height: 100%;
    min-height: 430px;
    max-height: 720px;
    width: 100%;
  }
}

.about__inner {
  align-self: center;
  max-width: 850px;
  padding: var(--section-space) var(--gutter) var(--section-space) clamp(40px, 6vw, 110px);
  h2 { font-size: clamp(31px, 2.7vw, 46px); }
  p { font-size: 17px; margin-top: 23px; color: #b1c8d9; }
  .text-link { margin-top: 26px; }
}

.about--single {
  grid-template-columns: 1fr;
  .about__inner { margin: auto; }
}

.detail-hero {
  padding-block: calc(var(--header-height) + 72px) 75px;

  > img { object-position: center 60%; }
  h1 { margin: 27px 0 14px; font-size: clamp(45px, 5vw, 76px); }
  p { color: #c5e5ee; font-size: 19px; }
  .text-link { color: #d4eef8; }
}

.service-detail {
  display: grid;
  align-items: center;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 7vw;
  padding-block: clamp(38px, 5vw, 80px);

  &:first-child { padding-top: 0; }
  &:last-child { padding-bottom: 0; }
  & + & { border-top: 1px solid #cedce4; }
  &:nth-child(even) > img { order: 1; }
  > img { width: 100%; aspect-ratio: 1.7; object-fit: cover; border-radius: 12px; }
  h2 { font-size: clamp(26px, 2.6vw, 42px); }
  .service-detail__intro { margin: 20px 0 10px; color: #14445e; font-size: 18px; }
  .service-detail__description { font-size: 16px; color: #455e71; }
}

.service-detail--single { grid-template-columns: minmax(0, 840px); }

.site-faq {
  display: grid;
  grid-template-columns: minmax(240px, 0.8fr) minmax(0, 1.4fr);
  gap: 32px;

  details { border-top: 1px solid #ffffff33; }
  details:last-child { border-bottom: 1px solid #ffffff33; }
  summary {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 20px;
    padding-block: 22px;
    font-size: 18px;
    cursor: pointer;
    list-style: none;
  }
  summary::-webkit-details-marker { display: none; }
  summary i { color: var(--aqua); transition: transform 180ms; }
  details[open] i { transform: rotate(45deg); }
  p { margin: 0 0 22px; font-size: 16px; color: #b5cfdf; }
}

.site-contact {
  color: #0c2437;
  background: #dfedf1;
}

.site-contact__row {
  display: flex;
  flex-wrap: wrap;
  align-items: flex-start;
  justify-content: space-between;
  gap: 32px;

  dl > div { display: flex; align-items: baseline; gap: 24px; }
  dl > div + div { margin-top: 15px; }
  dt { color: #567182; white-space: nowrap; }
  dd { font-size: 17px; }
  a:hover { text-decoration: underline; }
  figure { text-align: center; }
  img { display: block; width: 130px; aspect-ratio: 1; object-fit: contain; padding: 4px; background: #fff; }
  figcaption { margin-top: 7px; font-size: 13px; }
}

.site-footer {
  color: #aabfcd;
  font-size: 14px;
  border-top: 1px solid #ffffff21;
}

.site-footer__row {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding-block: 28px;
  gap: 24px;
  button {
    border: 0;
    background: none;
    font-size: inherit;
    padding: 5px 0;
    white-space: nowrap;
  }
}

.site-state {
  display: grid;
  min-height: 90vh;
  align-content: center;
  justify-items: center;
  gap: 24px;
  h1 { font-size: 26px; }
}

@media (prefers-reduced-motion: no-preference) {
  .ocean-enter-active { transition: opacity 440ms; }
  .ocean-enter { opacity: 0; }
  .site-headline { animation: appear 420ms ease-out; }
  .service-card > img { transition: transform 520ms ease; }
  .service-card:hover > img { transform: scale(1.06); }
  .service-card__body i { transition: background-color 180ms, color 180ms; }
}

@keyframes appear {
  from { opacity: 0.15; transform: translateY(8px); }
  to { opacity: 1; transform: translateY(0); }
}

@media (max-width: 1130px) {
  .company-site { --gutter: 5vw; }
  .site-nav { gap: 24px; margin-right: 0; }
  .services-grid { grid-template-columns: repeat(auto-fit, minmax(min(100%, 246px), 1fr)); }
}

@media (max-width: 940px) {
  .company-site { --header-height: 74px; }
  .site-header__row { gap: 16px; }
  .site-header__row > a:first-child { margin-right: auto; }
  .site-nav {
    display: none;
    position: absolute;
    top: 100%;
    left: 0;
    right: 0;
    padding: 6px var(--gutter) 19px;
    background: #061626;
    border-top: 1px solid #dbeefa26;
    box-shadow: 0 20px 38px #0003;

    &.site-nav--open { display: block; }
    a { padding: 14px 0; }
    a.is-current { color: var(--aqua); }
    .is-current::after { display: none; }
  }
  .menu-toggle {
    display: grid;
    flex: 0 0 32px;
    place-items: center;
    padding: 0;
    border: 0;
    background: none;
    font-size: 23px;
  }
  .site-login { padding: 8px 11px; gap: 6px; }
  .site-headline p { max-width: 23em; }
  .about__inner { padding: 55px 32px; }
}

@media (max-width: 700px) {
  .company-site {
    --header-height: 70px;
    --gutter: 6vw;
    --section-space: 52px;
  }
  .site-header__row { gap: 12px; }
  .site-login { padding: 6px 0; border: 0; background: transparent; font-size: 13px; }
  .site-hero {
    --hero-height: clamp(604px, 85svh, 810px);
    --picture-height: clamp(275px, calc(var(--hero-height) - 338px), min(103vw, 445px));
    background: #061a2b;
  }
  .site-hero__picture {
    height: var(--picture-height);
    object-position: 86% center;
    mask-image: linear-gradient(to bottom, black 48%, transparent 96%);
  }
  .site-hero::before {
    background: linear-gradient(180deg, #031323ab, transparent 20%, transparent 33%, #03121e55 64%, #03121eaa);
  }
  .site-hero__inner { align-items: flex-end; padding: calc(var(--picture-height) * 0.83) 0 110px; }
  .site-kicker { font-size: 13px; }
  .site-headline h1 { margin: 16px 0 20px; font-size: clamp(42px, 11.7vw, 60px); }
  .site-headline p { font-size: 15px; }
  .hero-actions { gap: 24px; margin-top: 25px; }
  .site-button { font-size: 15px; padding: 13px 19px; gap: 16px; }
  .hero-bottom { bottom: 28px; }
  .hero-bottom__more { display: none; }
  .circle-control { width: 38px; height: 38px; }
  .slide-chooser, .slide-track { flex: 1; }
  .section-head { margin-bottom: 24px; }
  .section-head h2 { font-size: 28px; }
  .text-link { font-size: 14px; }
  .services-grid, .service-detail, .site-faq, .about { grid-template-columns: minmax(0, 1fr); }
  .service-card { min-height: 245px; }
  .about > img { min-height: auto; max-height: 290px; aspect-ratio: 1.65; }
  .about__inner { padding: var(--section-space) var(--gutter); }
  .about__inner p, .service-detail__description { font-size: 15px; }
  .service-detail { gap: 22px; }
  .service-detail:nth-child(even) > img { order: 0; }
  .service-detail .service-detail__intro { margin: 11px 0 6px; }
  .site-faq summary { font-size: 16px; }
  .site-faq h2 { font-size: 27px; }
}

@media (max-width: 375px) {
  .site-login i { display: none; }
  .site-header__row { gap: 8px; }
  .company-site { --gutter: 4vw; }
}

.site-headline h1.headline-long {
  max-width: 100%;
  font-size: clamp(32px, 4vw, 60px);
  line-height: 1.25;
}
</style>
