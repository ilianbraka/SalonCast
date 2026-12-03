(() => {
  // Runs in a private WebKit content world, including in embedded players.
  const seen = new Set();
  const formats = { mp4: 'video/mp4', m4v: 'video/mp4', m3u8: 'application/x-mpegURL', webm: 'video/webm' };
  const supported = new Set([...Object.values(formats).map(s => s.toLowerCase()), 'application/vnd.apple.mpegurl']);
  function report(value, mime = '', label = '') {
    if (!value || seen.size >= 100) return;
    let url;
    try { url = new URL(value, document.baseURI); } catch { return; }
    if (url.protocol !== 'https:' || url.username || url.password) return;
    const type = mime.split(';')[0].trim().toLowerCase();
    const ext = url.pathname.split('.').pop().toLowerCase();
    const format = supported.has(type) ? type : (Object.hasOwn(formats, ext) ? formats[ext] : '');
    if (!format || seen.has(url.href)) return;
    seen.add(url.href);
    window.webkit.messageHandlers.media.postMessage({url: url.href, type: format, label});
  }
  function inspect(el) {
    if (el.matches('video, source')) {
      const label = el.getAttribute('label') || (el.videoHeight ? el.videoHeight + 'p' : '');
      report(el.currentSrc || el.getAttribute('src'), el.type || '', label);
    }
    el.querySelectorAll('video,video source').forEach(child => {
      report(child.currentSrc || child.getAttribute('src'), child.type || '', child.getAttribute('label') || '');
    });
  }
  inspect(document.documentElement);
  // Enabled only by the native menu. Reloading restores hidden elements.
  globalThis.pickOverlay = () => {
    if (globalThis.overlayPickerActive) return;
    globalThis.overlayPickerActive = true;
    document.addEventListener('click', event => {
      globalThis.overlayPickerActive = false;
      event.preventDefault();
      event.stopImmediatePropagation();
      let candidate;
      for (let el = event.target; el instanceof Element && el !== document.body; el = el.parentElement) {
        if (el.matches('dialog,[role="dialog"]') || ['fixed','sticky'].includes(getComputedStyle(el).position)) {
          candidate = el;
          break;
        }
      }
      if (candidate) {
        if (candidate instanceof HTMLDialogElement && candidate.open) candidate.close();
        candidate.style.setProperty('display', 'none', 'important');
      }
      window.webkit.messageHandlers.overlay.postMessage(Boolean(candidate));
    }, {capture:true, once:true});
  };
  document.addEventListener('loadedmetadata', e => inspect(e.target), true);
  new MutationObserver(records => {
    for (const r of records) {
      if (r.type === 'attributes') inspect(r.target);
      else for (const n of r.addedNodes) if (n.nodeType === 1) inspect(n);
    }
  }).observe(document.documentElement, {subtree:true, childList:true, attributes:true, attributeFilter:['src']});
  if (typeof PerformanceObserver !== 'undefined') {
    const resource = entry => {
      if (/\.m3u8(?:[?#]|$)/i.test(entry.name)) report(entry.name);
    };
    performance.getEntriesByType('resource').forEach(resource);
    new PerformanceObserver(list => list.getEntries().forEach(resource)).observe({entryTypes:['resource']});
  }
})();
