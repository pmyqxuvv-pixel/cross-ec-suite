const TAU = Math.PI * 2
const DEGREE = Math.PI / 180
const RADIUS = 316
const VIEW_LONGITUDE = 83
const LATITUDE_SIN = Math.sin(24 * DEGREE)
const LATITUDE_COS = Math.cos(24 * DEGREE)
const TILT_SIN = Math.sin(-9 * DEGREE)
const TILT_COS = Math.cos(-9 * DEGREE)

const ports = {
  shanghai: [121.5, 31.2],
  tokyo: [139.8, 35.7],
  singapore: [103.8, 1.3],
  dubai: [55.3, 25.3],
  rotterdam: [4.5, 51.9],
  mumbai: [72.9, 19.1],
  capeTown: [18.4, -33.9],
  fremantle: [115.7, -32.1]
}

// Orthographic projection, with positive depth on the visible hemisphere.
function project(longitude, latitude) {
  const delta = (longitude - VIEW_LONGITUDE) * DEGREE
  const north = Math.sin(latitude * DEGREE)
  const horizontal = Math.cos(latitude * DEGREE)
  const east = horizontal * Math.sin(delta)
  const forward = horizontal * Math.cos(delta)
  const down = forward * LATITUDE_SIN - north * LATITUDE_COS
  return {
    x: east * TILT_COS - down * TILT_SIN,
    y: east * TILT_SIN + down * TILT_COS,
    z: forward * LATITUDE_COS + north * LATITUDE_SIN
  }
}

function makeRoute(from, to, altitude) {
  const origin = project(...ports[from])
  const destination = project(...ports[to])
  const angle = Math.acos(origin.x * destination.x + origin.y * destination.y + origin.z * destination.z)
  // Interpolate along the great circle, then raise the middle above the surface.
  return Array.from({ length: 121 }, (_, index) => {
    const t = index / 120
    const a = Math.sin((1 - t) * angle)
    const b = Math.sin(t * angle)
    const height = RADIUS * (1 + altitude * Math.sin(Math.PI * t)) / Math.sin(angle)
    return {
      x: (origin.x * a + destination.x * b) * height,
      y: (origin.y * a + destination.y * b) * height
    }
  })
}

const routes = [
  makeRoute('shanghai', 'rotterdam', 0.36),
  makeRoute('dubai', 'shanghai', 0.26),
  makeRoute('shanghai', 'singapore', 0.21),
  makeRoute('singapore', 'capeTown', 0.32),
  makeRoute('singapore', 'fremantle', 0.14),
  makeRoute('rotterdam', 'mumbai', 0.18),
  makeRoute('tokyo', 'singapore', 0.25)
]

function circle(ctx, x, y, radius, color) {
  ctx.beginPath()
  ctx.arc(x, y, radius, 0, TAU)
  ctx.fillStyle = color
  ctx.fill()
}

function halo(ctx, x, y, radius, color) {
  const light = ctx.createRadialGradient(x, y, 0, x, y, radius)
  light.addColorStop(0, color)
  light.addColorStop(1, 'transparent')
  circle(ctx, x, y, radius, light)
}

function outline(ctx, radius, width, color) {
  ctx.beginPath()
  ctx.arc(0, 0, radius, 0, TAU)
  ctx.strokeStyle = color
  ctx.lineWidth = width
  ctx.stroke()
}

function drawOcean(ctx) {
  const atmosphere = ctx.createRadialGradient(0, 0, RADIUS, 0, 0, 398)
  atmosphere.addColorStop(0, 'rgba(14, 164, 249, .37)')
  atmosphere.addColorStop(0.17, 'rgba(8, 95, 224, .16)')
  atmosphere.addColorStop(1, 'rgba(5, 71, 194, 0)')
  circle(ctx, 0, 0, 398, atmosphere)

  const water = ctx.createRadialGradient(-100, -140, 0, -46, -46, 385)
  water.addColorStop(0, '#103e69')
  water.addColorStop(0.57, '#072744')
  water.addColorStop(1, '#031022')
  circle(ctx, 0, 0, RADIUS, water)
  const edge = ctx.createRadialGradient(0, 0, RADIUS * 0.6, 0, 0, RADIUS)
  edge.addColorStop(0, 'rgba(11, 108, 226, 0)')
  edge.addColorStop(0.7, 'rgba(14, 118, 202, .1)')
  edge.addColorStop(0.95, 'rgba(19, 144, 246, .3)')
  edge.addColorStop(1, 'rgba(88, 219, 255, .48)')
  circle(ctx, 0, 0, RADIUS, edge)
  outline(ctx, RADIUS, 1.4, 'rgba(100, 211, 255, .65)')
  outline(ctx, RADIUS + 8, 0.6, 'rgba(85, 183, 241, .3)')
  ctx.setLineDash([1, 6])
  outline(ctx, RADIUS + 15, 2, 'rgba(117, 207, 255, .42)')
  ctx.setLineDash([])
}

function drawGrid(ctx) {
  ctx.beginPath()
  for (let lat = -75; lat <= 75; lat += 15) {
    for (let lon = -180; lon <= 180; lon += 2) {
      const point = project(lon, lat)
      if (point.z < 0 || lon === -180) ctx.moveTo(point.x * RADIUS, point.y * RADIUS)
      else ctx.lineTo(point.x * RADIUS, point.y * RADIUS)
    }
  }
  for (let lon = -180; lon < 180; lon += 15) {
    for (let lat = -90; lat <= 90; lat += 2) {
      const point = project(lon, lat)
      if (point.z < 0 || lat === -90) ctx.moveTo(point.x * RADIUS, point.y * RADIUS)
      else ctx.lineTo(point.x * RADIUS, point.y * RADIUS)
    }
  }
  ctx.strokeStyle = 'rgba(75, 157, 222, .26)'
  ctx.lineWidth = 0.65
  ctx.stroke()
}

// The bundled monochrome mask is derived from Natural Earth 1:50m land (public domain).
export function sampleLand(mask) {
  const source = document.createElement('canvas')
  source.width = mask.naturalWidth
  source.height = mask.naturalHeight
  const ctx = source.getContext('2d')
  ctx.drawImage(mask, 0, 0)
  const { width, height, data } = ctx.getImageData(0, 0, source.width, source.height)
  const dots = []
  // Staggered parallels with spacing proportional to latitude keep the surface density even.
  for (let row = 0; row < 225; row++) {
    const lat = 90 - (row + 0.5) * 0.8
    const count = Math.round(450 * Math.cos(lat * DEGREE))
    const y = Math.floor((90 - lat) / 180 * height)
    for (let col = 0; col < count; col++) {
      const fraction = (col + (row % 2) * 0.5) / count
      const index = y * width + Math.floor(fraction * width)
      if (!data[index * 4]) continue
      const point = project(fraction * 360 - 180, lat)
      if (point.z < 0.03) continue
      const noise = Math.sin(index * 137.42) * 0.5 + 0.5
      dots.push({
        x: point.x * RADIUS,
        y: point.y * RADIUS,
        radius: (0.82 + noise * 0.55) * Math.pow(point.z, 0.27),
        opacity: (0.34 + noise * 0.51) * (0.9 - point.y * 0.18) * (0.47 + point.z * 0.53)
      })
    }
  }
  return dots
}

function drawPorts(ctx) {
  Object.entries(ports).forEach(([name, coordinates]) => {
    const port = project(...coordinates)
    const x = port.x * RADIUS
    const y = port.y * RADIUS
    const primary = name === 'shanghai'
    const accent = primary ? '#ffb64b' : '#4be6ff'
    halo(ctx, x, y, primary ? 29 : 19, accent)
    ctx.beginPath()
    ctx.arc(x, y, primary ? 11 : 6.5, 0, TAU)
    ctx.strokeStyle = accent
    ctx.lineWidth = 0.85
    ctx.stroke()
    circle(ctx, x, y, primary ? 4.5 : 2.8, '#f0fbff')
  })
}

export function drawGlobe(ctx, dots) {
  drawOcean(ctx)
  drawGrid(ctx)
  for (const dot of dots) {
    ctx.globalAlpha = dot.opacity
    circle(ctx, dot.x, dot.y, dot.radius, '#62ddff')
  }
  ctx.globalAlpha = 1
  routes.forEach((route, index) => {
    ctx.beginPath()
    for (const point of route) ctx.lineTo(point.x, point.y)
    ctx.lineWidth = index === 0 ? 1.35 : 1
    ctx.strokeStyle = index === 0 ? 'rgba(255, 205, 134, .85)' : 'rgba(101, 211, 255, .73)'
    ctx.stroke()
  })
  drawPorts(ctx)
}

export function drawSignals(ctx, time) {
  ctx.clearRect(-400, -400, 800, 800)
  routes.forEach((route, index) => {
    const phase = (time / (5600 + index * 360) + index * 0.39 + 0.3) % 1
    const progress = phase * (route.length - 1)
    const head = Math.floor(progress)
    const tail = Math.max(0, head - 14)
    const current = route[head]
    const next = route[head + 1]
    const x = current.x + (next.x - current.x) * (progress - head)
    const y = current.y + (next.y - current.y) * (progress - head)
    const accent = index % 3 === 0 ? '#ffba5a' : '#67f8ff'
    const trail = ctx.createLinearGradient(route[tail].x, route[tail].y, x, y)
    trail.addColorStop(0, 'transparent')
    trail.addColorStop(1, accent)
    ctx.beginPath()
    for (let i = tail; i <= head; i++) ctx.lineTo(route[i].x, route[i].y)
    ctx.lineTo(x, y)
    ctx.strokeStyle = trail
    ctx.lineWidth = 1.8
    ctx.stroke()
    halo(ctx, x, y, 9, accent)
    circle(ctx, x, y, 2, '#ffffff')
  })
}
