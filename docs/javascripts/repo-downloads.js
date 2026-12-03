// Append total GitHub release downloads to Zensical's repository facts row
// under daemonless/fjord (desktop header and mobile drawer).
(function () {
  var ENDPOINT = 'https://img.shields.io/github/downloads/daemonless/fjord/total.json';
  var CACHE_KEY = 'fj-repo-downloads';
  var CACHE_TTL_MS = 10 * 60 * 1000;
  var downloadsValue = null;
  var fetchStarted = false;

  function readCache() {
    try {
      var raw = sessionStorage.getItem(CACHE_KEY);
      if (!raw) return null;
      var parsed = JSON.parse(raw);
      if (parsed && parsed.value && Date.now() - parsed.ts < CACHE_TTL_MS) {
        return parsed.value;
      }
    } catch (e) {}
    return null;
  }

  function writeCache(value) {
    try {
      sessionStorage.setItem(CACHE_KEY, JSON.stringify({ value: value, ts: Date.now() }));
    } catch (e) {}
  }

  function inject(value) {
    if (!value) return;
    document.querySelectorAll('.md-source__facts').forEach(function (facts) {
      if (facts.querySelector('.md-source__fact--downloads')) return;
      var li = document.createElement('li');
      li.className = 'md-source__fact md-source__fact--downloads';
      li.title = 'GitHub release downloads';
      li.textContent = value;
      facts.appendChild(li);
    });
  }

  function watchRepositories() {
    document.querySelectorAll('.md-source__repository').forEach(function (repo) {
      if (repo.dataset.fjDlWatched) return;
      repo.dataset.fjDlWatched = '1';
      new MutationObserver(function () {
        if (downloadsValue) inject(downloadsValue);
      }).observe(repo, { childList: true, subtree: true });
    });
  }

  function load() {
    if (downloadsValue) {
      inject(downloadsValue);
      return;
    }
    var cached = readCache();
    if (cached) {
      downloadsValue = cached;
      inject(downloadsValue);
      return;
    }
    if (fetchStarted) return;
    fetchStarted = true;
    fetch(ENDPOINT)
      .then(function (res) { return res.ok ? res.json() : null; })
      .then(function (data) {
        if (!data || !data.message || data.isError) return;
        downloadsValue = String(data.message);
        writeCache(downloadsValue);
        inject(downloadsValue);
      })
      .catch(function () {});
  }

  function init() {
    watchRepositories();
    load();
  }

  if (window.document$ && window.document$.subscribe) window.document$.subscribe(init);
  else if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', init);
  else init();
})();
