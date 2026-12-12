(() => {
  const $ = (id) => document.getElementById(id);
  const speed = $('speed'), duration = $('duration');
  const speedValue = $('speedValue'), durationValue = $('durationValue');
  const startBtn = $('startBtn'), stopBtn = $('stopBtn');
  const status = document.querySelector('.status');
  let running = false, timer = null, startedAt = 0, endsAt = 0, count = 0, interval = null;

  const timeText = (seconds) => {
    const s = Math.max(0, Math.ceil(seconds));
    return `00:${String(s).padStart(2, '0')}`;
  };
  function addLog(message) {
    const list = $('log');
    const empty = list.querySelector('.empty');
    if (empty) empty.remove();
    const item = document.createElement('li');
    item.textContent = `${new Date().toLocaleTimeString('ar-IQ')} — ${message}`;
    list.prepend(item);
    while (list.children.length > 12) list.lastElementChild.remove();
  }
  function refreshSettings() {
    speedValue.textContent = speed.value;
    durationValue.textContent = duration.value;
    if (!running) $('remaining').textContent = timeText(Number(duration.value));
  }
  function updateStatus(active) {
    status.classList.toggle('running', active);
    $('statusText').textContent = active ? 'يعمل' : 'متوقف';
    $('mainState').textContent = active ? 'المحاكاة قيد التشغيل' : 'جاهز للتشغيل';
    $('stateHint').textContent = active ? 'تُسجّل أحداثاً تجريبية داخل هذه الصفحة' : 'اضغط بدء لبدء المحاكاة داخل هذه الصفحة';
    startBtn.disabled = active;
    stopBtn.disabled = !active;
  }
  function stop(reason = 'تم إيقاف التشغيل') {
    if (!running) return;
    running = false;
    clearInterval(interval);
    clearInterval(timer);
    interval = timer = null;
    updateStatus(false);
    $('currentSpeed').textContent = '—';
    $('remaining').textContent = '00:00';
    addLog(reason);
  }
  function start() {
    if (running) return;
    running = true;
    count = 0;
    const rate = Number(speed.value);
    const seconds = Number(duration.value);
    startedAt = Date.now();
    endsAt = startedAt + seconds * 1000;
    $('count').textContent = '0';
    $('currentSpeed').textContent = `${rate}/ث`;
    updateStatus(true);
    addLog(`بدأت المحاكاة بسرعة ${rate} حدث/ثانية`);
    // محاكاة محلية فقط؛ لا ترسل أي طلبات إلى تطبيقات أخرى.
    interval = setInterval(() => {
      if (!running) return;
      count += rate;
      $('count').textContent = count.toLocaleString('en-US');
    }, 1000);
    timer = setInterval(() => {
      const remaining = Math.max(0, (endsAt - Date.now()) / 1000);
      $('remaining').textContent = timeText(remaining);
      if (remaining <= 0) stop('انتهت مدة المحاكاة');
    }, 200);
  }
  speed.addEventListener('input', () => {
    refreshSettings();
    if (running) {
      $('currentSpeed').textContent = `${speed.value}/ث`;
      addLog(`تم تعديل السرعة إلى ${speed.value} حدث/ثانية`);
    }
  });
  duration.addEventListener('input', refreshSettings);
  startBtn.addEventListener('click', start);
  stopBtn.addEventListener('click', () => stop());
  $('clearBtn').addEventListener('click', () => {
    $('log').innerHTML = '<li class="empty">لا توجد عمليات بعد.</li>';
  });
  document.addEventListener('visibilitychange', () => {
    if (document.hidden && running) stop('توقفت المحاكاة عند مغادرة الصفحة');
  });
  refreshSettings();
  updateStatus(false);
  if ('serviceWorker' in navigator && location.protocol.startsWith('http')) {
    window.addEventListener('load', () => navigator.serviceWorker.register('./sw.js').catch(() => {}));
  }
})();
