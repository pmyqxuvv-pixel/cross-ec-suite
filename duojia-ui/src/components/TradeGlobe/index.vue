<template>
  <div class="trade-globe" aria-hidden="true">
    <canvas ref="surface"></canvas>
    <canvas ref="signals"></canvas>
  </div>
</template>

<script>
import maskUrl from './land.png'
import { drawGlobe, drawSignals, sampleLand } from './globe'

export default {
  name: 'TradeGlobe',
  mounted() {
    this.motion = window.matchMedia('(prefers-reduced-motion: reduce)')
    this.motion.addListener(this.syncAnimation)
    document.addEventListener('visibilitychange', this.syncAnimation)
    if (window.ResizeObserver) {
      this.sizeObserver = new ResizeObserver(this.resize)
      this.sizeObserver.observe(this.$el)
    } else {
      window.addEventListener('resize', this.resize)
    }

    this.landMask = new Image()
    this.landMask.onload = () => {
      this.dots = sampleLand(this.landMask)
      this.resize()
    }
    this.landMask.src = maskUrl
  },
  beforeDestroy() {
    this.landMask.onload = null
    if (this.sizeObserver) this.sizeObserver.disconnect()
    else window.removeEventListener('resize', this.resize)
    this.motion.removeListener(this.syncAnimation)
    document.removeEventListener('visibilitychange', this.syncAnimation)
    cancelAnimationFrame(this.frameId)
  },
  methods: {
    resize() {
      if (!this.dots) return
      const size = Math.min(this.$el.clientWidth, this.$el.clientHeight)
      const pixels = Math.min(1600, Math.ceil(size * Math.min(window.devicePixelRatio || 1, 2)))
      if (pixels === this.pixelSize) return
      this.pixelSize = pixels
      if (pixels) {
        drawGlobe(this.prepareCanvas(this.$refs.surface), this.dots)
        this.signalContext = this.prepareCanvas(this.$refs.signals)
      }
      this.syncAnimation()
    },
    prepareCanvas(canvas) {
      canvas.width = canvas.height = this.pixelSize
      const ctx = canvas.getContext('2d')
      ctx.translate(canvas.width / 2, canvas.height / 2)
      ctx.scale(canvas.width / 800, canvas.height / 800)
      return ctx
    },
    syncAnimation() {
      cancelAnimationFrame(this.frameId)
      if (!this.pixelSize || document.hidden) return
      drawSignals(this.signalContext, 0)
      if (!this.motion.matches) this.frameId = requestAnimationFrame(this.animate)
    },
    animate(time) {
      if (!this.lastPaint || time - this.lastPaint >= 1000 / 30) {
        drawSignals(this.signalContext, time)
        this.lastPaint = time
      }
      this.frameId = requestAnimationFrame(this.animate)
    }
  }
}
</script>

<style scoped>
.trade-globe,
.trade-globe canvas {
  position: absolute;
  inset: 0;
  width: 100%;
  height: 100%;
  pointer-events: none;
}

.trade-globe canvas {
  object-fit: contain;
}
</style>
