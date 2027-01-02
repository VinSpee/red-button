// The key on this page only plays a part: it types a sentence that was written beforehand, and never asks for a microphone.
const key = document.getElementById('key'), typed = document.getElementById('typed'), bars = document.getElementById('bars')
const spoken = document.getElementById('spoken'), streaming = document.getElementById('streaming')
const hint = document.getElementById('hint'), usualHint = hint.textContent
const lines = [
  'Running ten minutes late, save me a seat.',
  'Can you pick up milk and eggs on the way home?',
  'Yes, Thursday works. I will bring the ladder.',
  'Tell Mom the shed has a roof now.',
]
// In milliseconds. The pace of the drawn voice is made up.
const VOICE_STARTS = 250, WORD = 380
// HEARS, BEHIND and SETTLE are the app as measured on a Titan 2 Elite (README, "How fast it is").
// The first step comes as soon as the microphone hears, so that the first word shows within 1.5 s.
const HEARS = 160, STEP = 320, BEHIND = 800, SETTLE = 200
let line = 0, pressed, timer

const nextWords = () => lines[(line + 1) % lines.length].split(' ')
const said = (words, ms) => words.slice(0, Math.max(0, Math.floor((ms - VOICE_STARTS) / WORD)))
const unmarked = (words) => words.join(' ').replace(/[.,?!]$/, '')

const step = () => {
  typed.textContent = unmarked(said(nextWords(), performance.now() - pressed - BEHIND))
  timer = setTimeout(step, STEP)
}
const settle = (words, heard) => {
  bars.hidden = true
  if (!heard.length) {
    typed.textContent = spoken.textContent
    hint.textContent = 'Keep it held a little longer: it types what you say while you hold.'
    return
  }
  line = (line + 1) % lines.length
  typed.textContent = spoken.textContent = heard.length === words.length ? lines[line] : unmarked(heard) + '.'
}
const down = () => {
  if (key.classList.contains('down')) return
  clearTimeout(timer)
  key.classList.add('down')
  // writing the same words again could make a screen reader say them again
  if (hint.textContent !== usualHint) hint.textContent = usualHint
  typed.textContent = ''
  bars.hidden = false
  pressed = performance.now()
  if (streaming.getAttribute('aria-checked') === 'true') timer = setTimeout(step, HEARS)
}
const up = () => {
  if (!key.classList.contains('down')) return
  key.classList.remove('down')
  clearTimeout(timer)
  const words = nextWords(), heard = said(words, performance.now() - pressed)
  timer = setTimeout(settle, SETTLE, words, heard)
}

key.addEventListener('pointerdown', (e) => {
  if (e.button) return
  key.setPointerCapture(e.pointerId)
  down()
})
for (const end of ['pointerup', 'pointercancel', 'lostpointercapture', 'blur']) key.addEventListener(end, up)
key.addEventListener('contextmenu', (e) => e.preventDefault())
key.addEventListener('keydown', (e) => { if (e.key === ' ' || e.key === 'Enter') { e.preventDefault(); down() } })
key.addEventListener('keyup', (e) => { if (e.key === ' ' || e.key === 'Enter') up() })

streaming.addEventListener('click', () => {
  streaming.setAttribute('aria-checked', streaming.getAttribute('aria-checked') !== 'true')
})

const copy = document.getElementById('copy')
if (navigator.clipboard) {
  copy.hidden = false
  copy.addEventListener('click', async () => {
    try {
      await navigator.clipboard.writeText(document.getElementById('lines').textContent)
      copy.textContent = 'Copied'
    } catch { copy.textContent = 'Select it by hand' }
    setTimeout(() => { copy.textContent = 'Copy' }, 1800)
  })
}
