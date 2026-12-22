<template>
  <main class="trade-page auth-scene" :class="{ 'auth-scene--lock': locked }">
    <div class="auth-space" aria-hidden="true">
      <div class="auth-space__grid"></div>
      <div class="auth-space__earth"><trade-globe /></div>
    </div>
    <header class="auth-header">
      <trade-brand v-if="locked" />
      <router-link v-else to="/"><trade-brand /></router-link>
      <span v-if="locked" class="auth-header__lock"><i class="el-icon-lock" aria-hidden="true"></i>屏幕已锁定</span>
      <router-link v-else class="auth-header__link" to="/">
        公司官网 <i class="el-icon-top-right" aria-hidden="true"></i>
      </router-link>
    </header>

    <slot />

    <footer v-if="!locked" class="auth-footer">
      <div class="world-time" aria-label="主要市场当地时间">
        <div v-for="city in cities" :key="city.name" class="world-time__city">
          <span>{{ city.name }}</span>
          <time>{{ city.formatter.format(now) }}</time>
        </div>
      </div>
      <span class="auth-footer__copy">© {{ now.getFullYear() }} {{ companyName }}</span>
    </footer>
  </main>
</template>

<script>
import TradeGlobe from '@/components/TradeGlobe'
import TradeBrand from '@/components/TradeBrand'
import '@/assets/styles/trade.scss'

const cities = [
  ['北京', 'Asia/Shanghai'],
  ['伦敦', 'Europe/London'],
  ['纽约', 'America/New_York']
].map(([name, timeZone]) => ({
  name,
  formatter: new Intl.DateTimeFormat('en-GB', { timeZone, hour: '2-digit', minute: '2-digit' })
}))

export default {
  name: 'AuthBackground',
  components: { TradeGlobe, TradeBrand },
  props: {
    locked: { type: Boolean, default: false }
  },
  data() {
    return { cities, companyName: process.env.VUE_APP_TITLE, now: new Date() }
  },
  mounted() {
    if (!this.locked) this.timer = setInterval(() => { this.now = new Date() }, 10000)
  },
  beforeDestroy() {
    clearInterval(this.timer)
  }
}
</script>

<style scoped>
.auth-scene {
  --inset: clamp(24px, 5.4vw, 112px);
  position: relative;
  isolation: isolate;
  display: flex;
  flex-direction: column;
  min-height: 100vh;
  min-height: 100svh;
  background: #040d19;
  overflow: hidden;
}

.auth-space {
  position: absolute;
  inset: 0;
  z-index: -1;
  pointer-events: none;
  background:
    radial-gradient(ellipse 55% 78% at 28% 50%, #0a2e49 0%, rgba(6, 36, 58, 0.61) 47%, transparent 76%),
    radial-gradient(ellipse 45% 85% at 94% 93%, #082033 0%, transparent 74%),
    linear-gradient(122deg, #071826, #020b16 75%);
}

.auth-space__grid {
  position: absolute;
  inset: 0;
  background-image: radial-gradient(#83cae14d 0.8px, transparent 1px);
  background-size: 28px 28px;
  mask-image: radial-gradient(ellipse 73% 65% at 42% 52%, transparent 15%, #000 60%, transparent 98%);
  opacity: 0.64;
}

.auth-space__earth {
  position: absolute;
  width: min(61vw, 98vh, 1080px);
  aspect-ratio: 1;
  left: 28%;
  top: 49%;
  transform: translate(-50%, -50%);
}

.auth-header,
.auth-footer {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding-inline: var(--inset);
}

.auth-header {
  min-height: clamp(84px, 12vh, 132px);
  gap: 20px;
}

.auth-header__link,
.auth-header__lock {
  display: inline-flex;
  align-items: center;
  gap: 9px;
  font-size: 14px;
  color: #c2d5e2;
  white-space: nowrap;
}

.auth-header__link:hover {
  color: var(--aqua);
}

.auth-header__link i,
.auth-header__lock i {
  font-size: 17px;
}

.auth-footer {
  min-height: clamp(78px, 11vh, 124px);
  color: #829aad;
  font-size: 13px;
}

.world-time,
.world-time__city {
  display: flex;
  align-items: center;
}

.world-time__city {
  gap: 12px;
  color: #97b3c7;
}

.world-time__city + .world-time__city {
  margin-left: 24px;
  padding-left: 24px;
  border-left: 1px solid #9cc2dc33;
}

.world-time time {
  font-size: 15px;
  font-weight: 500;
  color: #c5e5f5;
  font-variant-numeric: tabular-nums;
  line-height: 1.2;
}

.auth-scene--lock .auth-space {
  background: radial-gradient(ellipse at 50% 72%, #133956, #061829 60%, #040e1b);
}

.auth-scene--lock .auth-space__earth {
  width: clamp(1200px, 140vw, 2800px);
  top: 47%;
  left: 50%;
  transform: translate(-50%, -11%);
}

.auth-scene--lock .auth-space::after {
  content: '';
  position: absolute;
  inset: 0;
  background: radial-gradient(ellipse 42% 53% at 50% 78%, #04112099, transparent 80%);
}

@media (max-width: 930px) {
  .auth-scene:not(.auth-scene--lock) .auth-space__earth {
    left: 50%;
    top: 32%;
    width: 920px;
    opacity: 0.55;
  }

  .auth-footer { justify-content: center; }
  .auth-footer__copy { display: none; }
}

@media (max-width: 600px) {
  .auth-scene { --inset: 21px; }
  .auth-header { min-height: 82px; }
  .auth-header__link,
  .auth-header__lock { font-size: 12px; gap: 5px; }
  .auth-header__link i,
  .auth-header__lock i { font-size: 14px; }
  .world-time__city { gap: 6px; font-size: 12px; }
  .world-time__city + .world-time__city { padding-left: 12px; margin-left: 12px; }
  .world-time time { font-size: 13px; }
  .auth-scene--lock .auth-space__earth { width: 1030px; top: 42%; }
}

@media (max-width: 360px) {
  .auth-scene { --inset: 14px; }
  .auth-header { gap: 12px; }
}

@media (max-height: 750px) {
  .auth-header { min-height: 64px; }
  .auth-footer { min-height: 58px; }
}
</style>
