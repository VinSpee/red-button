// The key on this page only plays a part: it types a sentence that was written beforehand, and never asks for a microphone.
const key = document.getElementById('key'), typed = document.getElementById('typed')
const lines = [
  'Running ten minutes late, save me a seat.',
  'Can you pick up milk and eggs on the way home?',
  'Yes, Thursday works. I will bring the ladder.',
  'Tell Mom the shed has a roof now.',
]
let line = 0, waiting

const down = () => {
  if (key.classList.contains('down')) return
  clearTimeout(waiting)
  key.classList.add('down')
  typed.innerHTML = '<span class="bars" role="img" aria-label="Listening"><b></b><b></b><b></b><b></b><b></b></span>'
}
const up = () => {
  if (!key.classList.contains('down')) return
  key.classList.remove('down')
  // as long as the app takes for a short sentence
  waiting = setTimeout(() => { typed.textContent = lines[line = (line + 1) % lines.length] }, 200)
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
